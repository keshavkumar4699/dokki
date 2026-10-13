/// Certificate pinning for Drive traffic (Phase 9): the client trusts the
/// four GTS roots and nothing else. A local TLS server with any other
/// certificate is refused at the handshake; a control client that trusts
/// that certificate reaches it, so the refusal is the pin, not the server.
library;

import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:test/test.dart';
import 'package:vault_drive/vault_drive.dart';

/// A throw-away self-signed certificate for `localhost` (test fixture,
/// never shipped; `test/fixtures/test_server.{crt,key}`).
final _fixtures = Directory('test/fixtures');

void main() {
  late HttpServer server;

  setUpAll(() async {
    final serverContext = SecurityContext()
      ..useCertificateChain('${_fixtures.path}/test_server.crt')
      ..usePrivateKey('${_fixtures.path}/test_server.key');
    server =
        await HttpServer.bindSecure(
            InternetAddress.loopbackIPv4,
            0,
            serverContext,
          )
          ..listen((request) {
            request.response
              ..write('hello')
              ..close();
          });
  });

  tearDownAll(() => server.close(force: true));

  Uri url() => Uri.parse('https://localhost:${server.port}/');

  test('the pinned context loads the four GTS roots', () {
    expect(gtsPinnedContext(), isA<SecurityContext>());
    expect(gtsPinningActive(DateTime.utc(2026)), isTrue);
    expect(gtsPinningActive(DateTime.utc(2036, 6, 22)), isFalse);
  });

  test('a server outside the GTS roots is refused at the handshake', () async {
    final client = pinnedGoogleClient(now: DateTime.utc(2026));
    addTearDown(client.close);
    await expectLater(
      client.get(url()),
      throwsA(anyOf(isA<HandshakeException>(), isA<http.ClientException>())),
    );
  });

  test('control: the same server answers a client that trusts it', () async {
    // ignore: avoid_redundant_argument_values — the point of the call
    final trusting = SecurityContext(withTrustedRoots: false)
      ..setTrustedCertificates('${_fixtures.path}/test_server.crt');
    final client = IOClient(HttpClient(context: trusting));
    addTearDown(client.close);
    final response = await client.get(url());
    expect(response.statusCode, 200);
    expect(response.body, 'hello');
  });

  test('past the pin expiry the client is still constructible', () {
    // The same fallback the XML pin-set has: never lock users out of their
    // own sync over a root that Google retired. What changes is the trust
    // store (system roots), which a local self-signed server cannot show;
    // the date rule itself is asserted above.
    final client = pinnedGoogleClient(now: DateTime.utc(2037));
    addTearDown(client.close);
    expect(gtsPinningActive(DateTime.utc(2037)), isFalse);
  });
}

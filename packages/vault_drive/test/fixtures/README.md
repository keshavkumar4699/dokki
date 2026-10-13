# Test-only TLS material

`test_server.crt` / `test_server.key` are a self-signed certificate for
`localhost` used by `pinned_client_test.dart` to stand up a local HTTPS
server that the pinned Drive client must refuse. They protect nothing,
are trusted by nothing outside that test, and are never shipped.

Regenerate with:

```
openssl req -x509 -newkey rsa:2048 -sha256 -nodes -keyout test_server.key \
  -out test_server.crt -days 36500 -subj "/CN=localhost/O=dokki test only" \
  -addext "subjectAltName=DNS:localhost,IP:127.0.0.1"
```

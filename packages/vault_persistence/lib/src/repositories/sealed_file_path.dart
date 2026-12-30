/// Where the blob store keeps a file that another phone sealed.
///
/// Its row is written before (an asset still in the cloud) or beside (a
/// fetched log segment) the file, so the path has to come from the id
/// alone: the same `<dir>/<fan-out>/<id>` the store uses (§7.1).
library;

import 'package:vault_domain/vault_domain.dart';

String sealedFileRelPath(String dir, BlobId id) {
  final fanOut = id.length >= 2 ? id.substring(0, 2).toLowerCase() : '00';
  return '$dir/$fanOut/$id';
}

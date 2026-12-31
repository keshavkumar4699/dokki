/// Identifier aliases.
///
/// All IDs are UUID text (UUIDv7 for entities, UUIDv4 for blobs). They are
/// distinct *names* in the type system purely for readability; nominal
/// wrappers would add friction across the Drift boundary without safety
/// benefit, since every ID is an opaque string the domain never parses.
library;

typedef EntryId = String;
typedef AssetId = String;
typedef VersionId = String;
typedef BlobId = String;
typedef DeviceId = String;
typedef ExportId = String;
typedef FolderId = String;
typedef ConflictId = String;
typedef SyncOpId = int;

/// The first eight characters of a device id: all that an HLC's text and a
/// log segment's name carry of it (§9.2, §9.4).
String shortDeviceId(DeviceId id) => id.length <= 8 ? id : id.substring(0, 8);

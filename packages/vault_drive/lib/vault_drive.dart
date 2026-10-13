/// Public export surface of `vault_drive`: the Google Drive
/// `CloudProvider` and its auth. The ONLY package that knows Google
/// exists (§9.1).
library;

export 'src/auth.dart';
export 'src/drive_provider.dart';
export 'src/pinned_client.dart'
    show gtsPinnedContext, gtsPinningActive, gtsPinsExpire, pinnedGoogleClient;

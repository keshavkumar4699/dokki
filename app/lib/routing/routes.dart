/// Route paths. Kept apart from the router so features can link without
/// importing GoRouter configuration.
library;

abstract final class Routes {
  static const onboarding = '/welcome';

  /// The Home tab: what was opened and added lately.
  static const vault = '/';

  /// The People tab: everyone in the vault.
  static const people = '/people';

  /// The Files tab: every item, searchable and filtered by kind.
  static const files = '/files';

  /// The three tabs, in the bar's order.
  static const tabs = [vault, people, files];

  /// Asked once, right after signing up: the user's own photo and papers.
  static const start = '/start';

  /// The user's own form kit, place by place.
  static const kit = '/kit';

  static const settings = '/settings';

  /// Search over titles and people.
  static const search = '/search';

  static String entry(String id) => '/entry/$id';

  /// A person's folder.
  static String folder(String id) => '/folder/$id';

  /// That person's form kit.
  static String kitOf(String id) => '/folder/$id/kit';

  static const entryPattern = '/entry/:id';
  static const folderPattern = '/folder/:id';
  static const kitOfPattern = '/folder/:id/kit';
}

/// The route extra for an entry the user has just saved: its screen says
/// so ([message]) and offers the next step. [folderId] is the person it
/// was added for, if any.
final class JustSaved {
  const JustSaved(this.message, {this.folderId});

  final String message;
  final String? folderId;
}

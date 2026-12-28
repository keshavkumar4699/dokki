/// Route paths. Kept apart from the router so features can link without
/// importing GoRouter configuration.
library;

abstract final class Routes {
  static const onboarding = '/welcome';

  /// The Home tab: the form kit, and what was opened and added lately.
  static const vault = '/';

  /// The Files tab: every item, narrowed by kind.
  static const files = '/files';

  /// The People tab: everyone in the vault.
  static const people = '/people';

  /// The last tab: the user themselves, the backup and the settings.
  static const settings = '/settings';

  /// The tabs, in the bar's order.
  static const tabs = [vault, files, people, settings];

  /// Asked once, right after signing up: the user's own photo and papers.
  static const start = '/start';

  /// The user's own form kit, place by place.
  static const kit = '/kit';

  static String entry(String id) => '/entry/$id';

  /// A person's folder.
  static String folder(String id) => '/folder/$id';

  /// That person's form kit.
  static String kitOf(String id) => '/folder/$id/kit';

  /// A copy of [items], to be marked before it leaves; [start] is what the
  /// user came for (`CopyTool`).
  static String copy(List<String> items, {String? start}) => Uri(
    path: copyPattern,
    queryParameters: {'of': items.join(','), 'start': ?start},
  ).toString();

  static const copyPattern = '/copy';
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

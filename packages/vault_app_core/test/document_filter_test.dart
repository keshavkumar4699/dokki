import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

void main() {
  test('every kind of picture has looks of its own, the usual one first', () {
    expect(
      {
        for (final type in EntryType.values)
          type: DocumentFilter.forType(type).first,
      },
      {
        EntryType.photo: DocumentFilter.auto,
        EntryType.id: DocumentFilter.magicCard,
        EntryType.signature: DocumentFilter.cleanInk,
        EntryType.thumbprint: DocumentFilter.sharpen,
        EntryType.document: DocumentFilter.magicColor,
      },
    );
    for (final type in EntryType.values) {
      final looks = DocumentFilter.forType(type);
      expect(looks.toSet(), hasLength(looks.length), reason: type.name);
      expect(looks.length, greaterThanOrEqualTo(5), reason: type.name);
    }
  });

  test('every look is offered somewhere, and none twice under one name', () {
    final offered = EntryType.values.expand(DocumentFilter.forType).toSet();
    expect(offered, DocumentFilter.values.toSet());
    final recipes = {
      for (final look in DocumentFilter.values)
        look: look.ops.map((op) => '${op.toJson()}').join(),
    };
    expect(recipes.values.toSet(), hasLength(recipes.length));
  });

  test('only Sharpen changes the frame, and only a thumb is offered it', () {
    expect(
      [
        for (final look in DocumentFilter.values)
          if (look.ops.any((op) => op.reframes)) look,
      ],
      [DocumentFilter.sharpen],
    );
    for (final type in EntryType.values) {
      expect(
        DocumentFilter.forType(type).contains(DocumentFilter.sharpen),
        type == EntryType.thumbprint,
        reason: type.name,
      );
    }
  });

  test('a look can be rebuilt after eviction: every op is arithmetic', () {
    for (final look in DocumentFilter.values) {
      expect(EditRecipe(look.ops).isDeterministic, isTrue, reason: look.name);
    }
  });
}

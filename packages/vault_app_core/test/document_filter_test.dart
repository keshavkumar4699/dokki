import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

void main() {
  test('a thumbprint is offered Sharpen first', () {
    final filters = DocumentFilter.forType(EntryType.thumbprint);
    expect(filters.first, DocumentFilter.sharpen);
    expect(filters, isNot(contains(DocumentFilter.magicColor)));
    expect(DocumentFilter.sharpen.ops, [const FilterOp('thumb')]);
  });

  test('other types never see Sharpen', () {
    for (final type in EntryType.values) {
      if (type == EntryType.thumbprint) continue;
      expect(
        DocumentFilter.forType(type),
        isNot(contains(DocumentFilter.sharpen)),
      );
    }
  });
}

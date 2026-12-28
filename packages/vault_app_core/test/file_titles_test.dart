import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';

void main() {
  void says(Map<String, String?> names) => names.forEach((name, title) {
    expect(titleFromFileName(name), title, reason: name);
  });

  test('a name with words becomes a title', () {
    says({
      '10th_marksheet.pdf': '10th marksheet',
      'income-certificate.jpg': 'Income certificate',
      'Caste Certificate (2).pdf': 'Caste Certificate',
      'fee receipt 2025.pdf': 'Fee receipt 2025',
      'e-Aadhaar.pdf': 'Aadhaar',
      'e-PAN card.pdf': 'E-PAN card',
      'Asha.Kumari.resume.docx.pdf': 'Asha Kumari resume',
      'आधार कार्ड.pdf': 'आधार कार्ड',
      'rent%20agreement.pdf': 'Rent agreement',
      'primary/Download/pan card.pdf': 'Pan card',
    });
  });

  test('a name that says nothing becomes none', () {
    says({
      'IMG_20261228_101530.jpg': null,
      'PXL_20261228_101530123.MP.jpg': null,
      'Screenshot_20261228-101530.png': null,
      'WhatsApp Image 2026-12-28 at 10.15.30.jpeg': null,
      'DOC-20261228-WA0003.pdf': null,
      'CamScanner 28-12-2026 10.15.pdf': null,
      'image_picker_8A2F91C0.jpg': null,
      'scan0001.pdf': null,
      'Document 1.pdf': null,
      '1000034512': null,
      '33': null,
      '': null,
      '.pdf': null,
    });
    expect(titleFromFileName(null), isNull);
  });

  test("a card's number never becomes a title", () {
    says({
      'EAadhaar_0123456789012320261228101530.pdf': 'Aadhaar',
      'aadhaar 1234 5678 9012.pdf': 'Aadhaar',
      'aadhaar-1234-5678-9012.pdf': 'Aadhaar',
      'PAN ABCDE1234F.jpg': 'PAN',
      'licence MH1220110012345.pdf': 'Licence',
      'ABCDE1234F.pdf': null,
      '123456789012.pdf': null,
      'RAVI1990.pdf': null,
    });
  });

  test('a long one is cut to what the field takes', () {
    final title = titleFromFileName('${'certificate ' * 12}.pdf')!;
    expect(title.length, lessThanOrEqualTo(60));
    expect(title, startsWith('Certificate certificate'));
    expect(title, isNot(endsWith(' ')));
  });
}

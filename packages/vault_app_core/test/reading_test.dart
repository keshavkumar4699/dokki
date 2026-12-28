/// From the lines a reader saw to what is worth offering (2026-12-28).
/// Every number here is made up or published for tests: 9999 4105 7058 is
/// the Aadhaar number UIDAI gives to developers.
library;

import 'package:test/test.dart';
import 'package:vault_app_core/src/reading/lookalikes.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

/// A line of [text] with its top left corner at ([x], [y]), each sign one
/// hundredth of the paper wide. [unsure] are signs the reader hesitated
/// about: how sure it was, and what else it could have been.
PaperLine at(
  double x,
  double y,
  String text, {
  double sure = 0.99,
  double high = 0.02,
  double falls = 0,
  Map<int, (double, String, double)> unsure = const {},
}) {
  final right = (x + text.length / 100).clamp(0.0, 1.0);
  final drop = (right - x) * falls;
  return PaperLine(
    text: text,
    sure: [for (var i = 0; i < text.length; i++) unsure[i]?.$1 ?? sure],
    rivals: [for (var i = 0; i < text.length; i++) unsure[i]?.$2 ?? '~'].join(),
    rivalSure: [for (var i = 0; i < text.length; i++) unsure[i]?.$3 ?? 0],
    at: [for (var i = 0; i < text.length; i++) (i + 0.5) / text.length],
    place: Quad(
      PointN(x, y),
      PointN(right, y + drop),
      PointN(right, y + drop + high),
      PointN(x, y + high),
    ),
  );
}

/// Lines one under the other.
PaperText paper(List<String> lines) => PaperText([
  for (final (i, line) in lines.indexed) at(0.1, 0.05 + i * 0.03, line),
]);

/// `kind label value`, for one glance at all of them.
List<String> offered(PaperText paper) => [
  for (final d in paper.details) '${d.kind.name} [${d.label}] ${d.value}',
];

void main() {
  group('lines', () {
    test('what the reader could not make out at the ends is left out', () {
      final line = at(
        0.1,
        0.1,
        'aH/ Date of Birth',
        unsure: {0: (0.4, 'x', 0.3), 1: (0.5, 'x', 0.3)},
      );
      expect(PaperText([line]).lines.single.text, 'Date of Birth');
      expect(PaperText([at(0, 0, '3TRT 2THf', sure: 0.7)]).isEmpty, isTrue);
      expect(PaperText([at(0, 0, '- - -')]).isEmpty, isTrue);
    });

    test('all of it reads row by row, also when held at an angle', () {
      // Two columns; the right one is a line's height lower for the tilt.
      const falls = 0.04;
      double y(double x, double y) => y + x * falls;
      final text = PaperText([
        at(0.5, y(0.5, 0.1), '1234567', falls: falls),
        at(0.1, y(0.1, 0.1), 'Roll No', falls: falls),
        at(0.5, y(0.5, 0.13), 'ASHA RAO', falls: falls),
        at(0.1, y(0.1, 0.13), 'Name', falls: falls),
      ]);
      expect(text.all, 'Roll No  1234567\nName  ASHA RAO');
      expect(offered(text), [
        'number [Roll No] 1234567',
        'name [Name] ASHA RAO',
      ]);
    });

    test('a paper lying on its side is read along its own lines', () {
      PaperLine side(PaperLine line) {
        // A quarter turn clockwise: right becomes down.
        PointN turn(PointN p) => PointN(1 - p.y, p.x);
        final q = line.place;
        return PaperLine(
          text: line.text,
          sure: line.sure,
          rivals: line.rivals,
          rivalSure: line.rivalSure,
          at: line.at,
          place: Quad(
            turn(q.topLeft),
            turn(q.topRight),
            turn(q.bottomRight),
            turn(q.bottomLeft),
          ),
        );
      }

      final lying = PaperText([
        side(at(0.1, 0.1, 'Roll No')),
        side(at(0.5, 0.1, '1234567')),
      ]);
      expect(offered(lying), ['number [Roll No] 1234567']);
    });

    test('says how much was read, never what', () {
      final text = paper(['Roll No 1234567']);
      expect(
        '$text ${text.lines.first.line} ${text.details}',
        isNot(contains('1234567')),
      );
    });
  });

  group('numbers', () {
    test('an Aadhaar number has to check', () {
      expect(offered(paper(['9999 4105 7058'])), ['aadhaar [] 999941057058']);
      expect(paper(['9999 4105 7058']).details.single.shown, '9999 4105 7058');
      // Two digits changed places, one misread, one missing.
      for (final wrong in [
        '9999 4105 7085',
        '9999 4105 7059',
        '9999 4105 705',
      ]) {
        expect(paper([wrong]).details, isEmpty, reason: wrong);
      }
    });

    test('its check digit makes up for signs that were hard to read', () {
      final line = at(
        0.1,
        0.1,
        '9999 41O5 7058',
        unsure: {5: (0.5, '9', 0.4), 7: (0.6, '0', 0.3)},
      );
      expect(offered(PaperText([line])), ['aadhaar [] 999941057058']);
    });

    test('one in ten long numbers checks too: the label decides', () {
      expect(offered(paper(['Ration Card No.: 999941057058'])), [
        'number [Ration Card No] 999941057058',
      ]);
      expect(offered(paper(['Aadhaar No.: 999941057058'])), [
        'aadhaar [] 999941057058',
      ]);
      expect(paper(['999941057058']).details, isEmpty);
    });

    test('a virtual ID is not taken for an Aadhaar number', () {
      expect(offered(paper(['VID : 9999 8888 7777 6668'])), [
        'virtualId [] 9999888877776668',
      ]);
      expect(paper(['9999 4105 7058 1234']).details, isEmpty);
    });

    test('codes are read by their pattern: a letter where one belongs', () {
      expect(offered(paper(['AAAPA1234A'])), ['pan [] AAAPA1234A']);
      // An O between digits, a 0 between letters.
      expect(offered(paper(['AAAPA12O4A'])), ['pan [] AAAPA1204A']);
      expect(offered(paper(['IFSC ABCDO123456'])), ['ifsc [] ABCD0123456']);
      expect(offered(paper(['ELECTION COMMISSION OF INDIA', 'ABC1234567'])), [
        'voterId [] ABC1234567',
      ]);
      expect(offered(paper(['DL-04 20110012345'])), [
        'drivingLicence [] DL0420110012345',
      ]);
      expect(
        paper(['DL-04 20110012345']).details.single.shown,
        'DL04 20110012345',
      );
      expect(offered(paper(['Passport No. A1234567'])), [
        'passport [] A1234567',
      ]);
      // No PAN has a Q for its fourth letter.
      expect(paper(['AAAQA1234A']).details, isEmpty);
    });

    test('a 0 that is almost an O is certain where only a digit can be', () {
      final pan = at(0.1, 0.1, 'AAAPA1204A', unsure: {7: (0.55, 'O', 0.43)});
      expect(offered(PaperText([pan])), ['pan [] AAAPA1204A']);
      final other = at(0.1, 0.1, 'AAAPA1204A', unsure: {7: (0.55, '6', 0.43)});
      expect(PaperText([other]).details, isEmpty);
    });

    test('any other number is offered under what the paper calls it', () {
      final marksheet = PaperText([
        at(0.1, 0.10, 'Roll No.'),
        at(0.3, 0.10, '1234567'),
        at(0.55, 0.10, 'Certificate No.S/2024/123456'),
        at(0.1, 0.14, 'Registration No.'),
        at(0.1, 0.17, '98765432101'),
        at(0.1, 0.24, 'ENGLISH'),
        at(0.3, 0.24, '00184'),
      ]);
      expect(offered(marksheet), [
        'number [Roll No] 1234567',
        'number [Certificate No] S/2024/123456',
        'number [Registration No] 98765432101',
      ]);
    });

    test('the letters of its series belong to a number', () {
      expect(offered(paper(['Serial No. SB 0042715'])), [
        'number [Serial No] SB0042715',
      ]);
      expect(
        offered(
          PaperText([
            at(0.1, 0.1, 'Certificate No'),
            at(0.4, 0.1, 'MH 7654321'),
            // An account that is a savings account.
            at(0.1, 0.2, 'A/c No. SB 1234567890'),
            at(0.1, 0.3, 'Ref No'),
            at(0.4, 0.3, 'PIN 411005'),
          ]),
        ),
        [
          'number [Certificate No] MH7654321',
          'number [Account No. SB] 1234567890',
        ],
      );
    });

    test('A/c is an account', () {
      expect(
        offered(
          PaperText([
            at(0.1, 0.1, 'A/c No.: 1234567890'),
            at(0.1, 0.2, 'Khata/A/C Number'),
            at(0.5, 0.2, '2234567890'),
          ]),
        ),
        [
          'number [Account No] 1234567890',
          'number [Account Number] 2234567890',
        ],
      );
    });

    test('a misread label is put right, a doubtful digit is not', () {
      expect(offered(paper(['Cetificate N0. 123456'])), [
        'number [Certificate No] 123456',
      ]);
      final line = at(
        0.1,
        0.1,
        'Roll No 1234567',
        unsure: {10: (0.7, '8', 0.3)},
      );
      expect(PaperText([line]).details, isEmpty);
    });

    test('an address, a phone and a price are none', () {
      expect(
        offered(
          paper([
            'H NO 7 MG ROAD PUNE 411001',
            'Mobile No. 9876543210',
            'P.O. Box No. 19471',
            'Rs. 180000',
          ]),
        ),
        isEmpty,
      );
    });
  });

  group('addresses', () {
    List<String> addresses(PaperText paper) => [
      for (final d in paper.details)
        if (d.kind == DetailKind.address) d.value,
    ];

    test('from their label to the PIN code', () {
      expect(
        addresses(
          paper([
            'Address: C/O Ravi Rao, H No 7,',
            'MG Road, Near Old Fort,',
            'Pune, Maharashtra - 411001',
            '1947 help@example.in',
          ]),
        ).single,
        'C/O Ravi Rao, H No 7, MG Road, Near Old Fort, '
        'Pune, Maharashtra - 411001',
      );
      expect(
        addresses(paper(['Permanent Address', '12 Hill View, Shimla 171 001'])),
        ['12 Hill View, Shimla 171 001'],
      );
    });

    test('with every piece of a line that was read in pieces', () {
      final parts = [
        at(0.10, 0.10, 'Address:'),
        at(0.10, 0.13, 'S/0 Ravi Rao,'),
        at(0.24, 0.131, 'H No 7,'),
        at(0.10, 0.16, 'MG Road,'),
        at(0.19, 0.159, 'Pune 411001'),
        // The same again in Hindi, in a column of its own.
        at(0.60, 0.13, 'nonsense'),
        at(0.60, 0.16, 'nonsense'),
      ];
      final read = PaperText(parts);
      expect(addresses(read), ['S/O Ravi Rao, H No 7, MG Road, Pune 411001']);
      expect(read.details.single.parts, hasLength(4));
    });

    test('an I that was read as an l', () {
      expect(
        addresses(
          paper([
            'Address: MEENAKSHl PlLLAl, FLAT 5',
            'lyer Lane, Hill View, Kochi 682001',
          ]),
        ),
        ['MEENAKSHI PILLAI, FLAT 5 Iyer Lane, Hill View, Kochi 682001'],
      );
    });

    test('none without its end, nor what is no address of theirs', () {
      expect(addresses(paper(['Address: H No 7, MG Road, Pune'])), isEmpty);
      expect(addresses(paper(['Address:'])), isEmpty);
      expect(
        addresses(paper(['Branch Address: MG Road, Pune 411001'])),
        isEmpty,
      );
      expect(
        addresses(paper(['Address: H No 7,', '', 'x', '', 'Pune 411001'])),
        isEmpty,
      );
    });

    test('none with a digit that is in doubt', () {
      expect(
        addresses(
          PaperText([
            at(
              0.1,
              0.1,
              'Address: MG Road, Pune 411001',
              unsure: {28: (0.6, '7', 0.3)},
            ),
          ]),
        ),
        isEmpty,
      );
    });
  });

  group('the eight digits to hide', () {
    List<String> digits(PaperText paper) => [
      for (final part in paper.aadhaarDigits) part.text,
    ];

    test('of every Aadhaar number there is', () {
      expect(
        digits(
          paper(['9999 4105 7058', 'Aadhaar No. 999941057058', 'Roll 1234567']),
        ),
        ['9999 4105', '99994105'],
      );
    });

    test('also where the reader was not sure of a digit', () {
      final read = PaperText([
        at(0.1, 0.1, 'UNIQUE IDENTIFICATION AUTHORITY OF INDIA'),
        at(0.3, 0.2, '9999 4185 7058', unsure: {7: (0.5, '0', 0.4)}),
      ]);
      expect(read.details.where((d) => d.kind == DetailKind.aadhaar), isEmpty);
      expect(digits(read), ['9999 4185']);
    });

    test('also of a number printed far apart, as one place', () {
      final read = PaperText([
        at(0.30, 0.2, '9999', high: 0.05),
        at(0.38, 0.201, '4105', high: 0.05),
        at(0.46, 0.2, '7058', high: 0.05),
      ]);
      expect(read.details.single.value, '999941057058');
      expect(digits(read), ['9999 4105']);
      final place = read.aadhaarDigits.single.place;
      expect(place.topLeft.x, closeTo(0.30, 1e-9));
      expect(place.topRight.x, greaterThanOrEqualTo(0.42));
      expect(place.topRight.x, lessThan(0.46));
    });

    test('none of another long number', () {
      expect(digits(paper(['Account No. 123456789012'])), isEmpty);
      expect(digits(paper(['VID : 9999 8888 7777 6668'])), isEmpty);
    });
  });

  test('what one would cover by itself: a label, a number, eight digits', () {
    List<String> pieces(PaperText paper) => [
      for (final piece in paper.pieces) piece.text,
    ];
    expect(
      pieces(
        paper([
          'Government of India',
          'DOB: 14/08/1990 MALE',
          '9999 4105 7058',
          'Roll No 1234567',
        ]),
      ),
      [
        'Government of India',
        'DOB:', '14/08/1990', 'MALE',
        '9999 4105', '7058', //
        'Roll No', '1234567',
      ],
    );
    expect(pieces(PaperText.empty), isEmpty);
  });

  group('dates', () {
    test('each by what it is', () {
      expect(
        offered(
          paper([
            'DOB: 01/08/1995',
            'Issue Date: 27-08-2016',
            'Valid Till 12-07-2037',
            'Date of Examination 5 May 2024',
          ]),
        ),
        [
          'birthDate [DOB] 01/08/1995',
          'issueDate [Issue Date] 27-08-2016',
          'expiryDate [Valid Till] 12-07-2037',
          'date [Date of Examination] 5 May 2024',
        ],
      );
    });

    test('over a value or beside it, in a table of two columns', () {
      final passport = PaperText([
        at(0.1, 0.10, 'Nationality'),
        at(0.5, 0.10, 'Date of Birth'),
        at(0.1, 0.13, 'INDIAN'),
        at(0.5, 0.13, '10/01/1987'),
      ]);
      expect(offered(passport), ['birthDate [Date of Birth] 10/01/1987']);
    });

    test('a slash that got lost is put back, letters are digits', () {
      expect(offered(paper(['Date of Birth 0201/1995'])), [
        'birthDate [Date of Birth] 02/01/1995',
      ]);
      expect(offered(paper(['D0B:O1/08/I995'])), [
        'birthDate [D0B] 01/08/1995',
      ]);
    });

    test('no day that never was, and none without a name', () {
      for (final line in [
        'DOB 31/02/1995',
        'DOB 12/13/1995',
        'DOB 03/01/1905',
        'on 03/01/1995',
      ]) {
        expect(paper([line]).details, isEmpty, reason: line);
      }
    });
  });

  group('names and marks', () {
    test('names stand after, beside or under their label', () {
      final paper = PaperText([
        at(0.1, 0.10, "Father's Name: RAVI RAO"),
        at(0.1, 0.14, "Mother's Name"),
        at(0.4, 0.14, 'SUNITA RAO'),
        at(0.1, 0.20, 'H/Name'),
        at(0.1, 0.23, 'ASHA RAO'),
      ]);
      expect(offered(paper), [
        'name [Name] ASHA RAO',
        "fatherName [Father's Name] RAVI RAO",
        "motherName [Mother's Name] SUNITA RAO",
      ]);
    });

    test('a form that asks for a name gives none', () {
      expect(
        offered(paper(['NAME OF PASSENGER', 'Name of the Bank'])),
        isEmpty,
      );
      expect(offered(paper(['Name', 'Date of Birth'])), isEmpty);
    });

    test('marks as a form asks for them, not a till receipt', () {
      expect(
        offered(
          paper([
            'Grand Total 432/500',
            'Percentage: 86.4 %',
            'CGPA 8.62',
            'Subtotal 3.99',
          ]),
        ),
        [
          'marks [Grand Total] 432/500',
          'marks [Percentage] 86.4',
          'marks [CGPA] 8.62',
        ],
      );
    });
  });

  group('which paper it is', () {
    PaperKind? kind(List<String> lines) => paper(lines).kind;

    test('said by its title, some letters misread', () {
      expect(kind(['INCOME TAX DEPARTMENT', 'GOVT. OF INDIA']), PaperKind.pan);
      expect(kind(['ELECTI0N COMMISSI0N OF INOIA']), PaperKind.voterId);
      expect(
        kind(['Union of India', 'DRIVING LICENCE']),
        PaperKind.drivingLicence,
      );
      expect(kind(['BIRTH CERTIFICATE']), PaperKind.birthCertificate);
      expect(
        kind(['DOMICILE CERTIFICATE', 'Certificate No. 1']),
        PaperKind.domicile,
      );
      expect(
        kind(['STATE BANK', 'SAVINGS BANK PASS BOOK']),
        PaperKind.bankPassbook,
      );
      expect(kind(['CURRICULUM VITAE']), PaperKind.resume);
    });

    test('an Aadhaar card by its number: its front does not name it', () {
      expect(
        kind([
          'Government of India',
          'Asha Rao',
          'DOB: 01/08/1995',
          '9999 4105 7058',
        ]),
        PaperKind.aadhaar,
      );
    });

    test('and there the name stands over the date of birth', () {
      expect(
        offered(
          paper([
            'Government of India',
            'Asha Rao',
            'DOB: 01/08/1995',
            '9999 4105 7058',
          ]),
        ),
        contains('name [] Asha Rao'),
      );
    });

    test('tenth and twelfth, whatever the board calls itself', () {
      expect(
        kind([
          'MAHARASHTRA STATE BOARD OF SECONDARY',
          'AND HIGHER SECONDARY EDUCATION',
          'SECONDARY SCHOOL CERTIFICATE EXAMINATION',
          'STATEMENT OF MARKS',
        ]),
        PaperKind.marks10,
      );
      expect(
        kind([
          'BOARD OF HIGH SCHOOL AND INTERMEDIATE EDUCATION',
          'INTERMEDIATE EXAMINATION 2016',
          'MARKS SHEET',
        ]),
        PaperKind.marks12,
      );
      expect(
        kind(['SENIOR SECONDARY SCHOOL EXAMINATION', 'MARKS STATEMENT']),
        PaperKind.marks12,
      );
    });

    test('a paper that only mentions others is none of them', () {
      expect(
        kind([
          'APPLICATION FORM',
          'Enclosures:',
          'Caste Certificate',
          'Income Certificate',
          'Domicile Certificate',
        ]),
        isNull,
      );
      expect(
        kind([
          'STAFF SELECTION COMMISSION',
          'ADMIT CARD',
          'Reporting Time 8:15',
          for (var i = 0; i < 14; i++) 'Read these instructions with care',
          'Bring one original: Driving Licence, Passport,',
          'PAN card (Income Tax Department) or Voter ID',
        ]),
        PaperKind.admitCard,
      );
      expect(kind(['Dear Asha,', 'thank you for your letter.']), isNull);
      expect(kind(const []), isNull);
    });
  });

  group('places', () {
    test('a part of a line is where its signs are', () {
      final line = at(0.2, 0.1, '9999 4105 7058');
      final hidden = line.part(0, 9);
      expect(hidden.topLeft, line.place.topLeft);
      // Fourteen signs over 0.14: the ninth ends at 0.29.
      expect(hidden.topRight.x, closeTo(0.29, 1e-9));
      expect(hidden.bottomRight.y, closeTo(0.12, 1e-9));
      final rest = line.part(10, 14);
      expect(rest.topLeft.x, closeTo(0.30, 1e-9));
      expect(rest.topRight.x, closeTo(0.34, 1e-9));
    });

    test('a detail knows its place on the paper', () {
      final part = paper(['Roll No 1234567']).details.single.parts.single;
      expect(part.place.topLeft.x, closeTo(0.18, 1e-9));
      expect(part.text, '1234567');
    });
  });

  test('phrases are found from the beginning of a word on', () {
    expect(
      Wording(['CERTIFICATE', 'CERTIFICATE No']).says('CASTECERTIFICATE'),
      isFalse,
    );
    expect(Wording(['CASTE CERTIFlCATE']).says('CASTECERTIFICATE'), isTrue);
    expect(
      Wording([
        'UNIQUE IDENTIFICATION',
        'AUTHORITY',
      ]).says('UNIQUEIDENTIFICATIONAUTHORITY'),
      isTrue,
    );
    expect(Wording(const []).says('PASSBOOK'), isFalse);
  });
}

/// Which paper it is, going by what is printed on it (2026-12-28).
///
/// Only ever a suggestion for its name: said when the paper says so
/// plainly, and left out when two kinds are about as likely.
library;

import 'dart:math' as math;

import 'lookalikes.dart';
import 'paper_details.dart';
import 'paper_layout.dart';

enum PaperKind {
  aadhaar,
  pan,
  voterId,
  drivingLicence,
  passport,
  studentId,
  rationCard,
  marks10,
  marks12,
  degree,
  casteCertificate,
  incomeCertificate,
  domicile,
  birthCertificate,
  experience,
  bankPassbook,
  admitCard,
  declaration,
  resume,
}

/// From here on a paper is said to be of a kind, if no other comes within
/// [_lead] of it. A title of its own is worth as much.
const _plain = 4;
const _lead = 2;

/// Words that speak for a kind, without spaces and in capitals, and how
/// loudly.
const _signs = <(PaperKind, String, int)>[
  (PaperKind.aadhaar, 'UNIQUEIDENTIFICATIONAUTHORITY', 4),
  (PaperKind.aadhaar, 'AADHAAR', 2),
  (PaperKind.aadhaar, 'UIDAI', 2),
  (PaperKind.aadhaar, 'GOVERNMENTOFINDIA', 1),
  (PaperKind.pan, 'INCOMETAXDEPARTMENT', 4),
  (PaperKind.pan, 'PERMANENTACCOUNTNUMBERCARD', 4),
  (PaperKind.pan, 'PERMANENTACCOUNTNUMBER', 2),
  (PaperKind.voterId, 'ELECTIONCOMMISSIONOFINDIA', 4),
  (PaperKind.voterId, 'ELECTORPHOTOIDENTITYCARD', 4),
  (PaperKind.voterId, 'ELECTORSPHOTOIDENTITYCARD', 4),
  (PaperKind.voterId, 'ELECTORSNAME', 2),
  (PaperKind.drivingLicence, 'DRIVINGLICENCE', 4),
  (PaperKind.drivingLicence, 'DRIVINGLICENSE', 4),
  (PaperKind.drivingLicence, 'LICENCETODRIVE', 4),
  (PaperKind.drivingLicence, 'TRANSPORTDEPARTMENT', 1),
  (PaperKind.passport, 'REPUBLICOFINDIA', 2),
  (PaperKind.passport, 'PASSPORTNO', 2),
  (PaperKind.passport, 'COUNTRYCODE', 1),
  (PaperKind.passport, 'PLACEOFISSUE', 1),
  (PaperKind.studentId, 'STUDENTIDENTITYCARD', 4),
  (PaperKind.studentId, 'STUDENTIDCARD', 4),
  (PaperKind.studentId, 'IDENTITYCARD', 2),
  (PaperKind.studentId, 'STUDENT', 1),
  (PaperKind.studentId, 'COLLEGE', 1),
  (PaperKind.studentId, 'SCHOOL', 1),
  (PaperKind.studentId, 'INSTITUTE', 1),
  (PaperKind.studentId, 'UNIVERSITY', 1),
  (PaperKind.rationCard, 'RATIONCARD', 4),
  (PaperKind.rationCard, 'FOODANDCIVILSUPPLIES', 2),
  (PaperKind.rationCard, 'NATIONALFOODSECURITY', 2),
  (PaperKind.rationCard, 'HEADOFFAMILY', 1),
  (PaperKind.degree, 'DEGREEOF', 3),
  (PaperKind.degree, 'BACHELOROF', 2),
  (PaperKind.degree, 'MASTEROF', 2),
  (PaperKind.degree, 'DOCTOROF', 2),
  (PaperKind.degree, 'CONFERRED', 2),
  (PaperKind.degree, 'CONVOCATION', 2),
  (PaperKind.degree, 'PROVISIONALCERTIFICATE', 3),
  (PaperKind.degree, 'UNIVERSITY', 1),
  (PaperKind.casteCertificate, 'CASTECERTIFICATE', 4),
  (PaperKind.casteCertificate, 'COMMUNITYCERTIFICATE', 4),
  (PaperKind.casteCertificate, 'OTHERBACKWARDCLASS', 4),
  (PaperKind.casteCertificate, 'SCHEDULEDCASTE', 3),
  (PaperKind.casteCertificate, 'SCHEDULEDTRIBE', 3),
  (PaperKind.casteCertificate, 'CREAMYLAYER', 2),
  (PaperKind.incomeCertificate, 'INCOMECERTIFICATE', 4),
  (PaperKind.incomeCertificate, 'INCOMEANDASSETCERTIFICATE', 4),
  (PaperKind.incomeCertificate, 'INCOMEASSETCERTIFICATE', 4),
  (PaperKind.incomeCertificate, 'ANNUALINCOME', 2),
  (PaperKind.domicile, 'DOMICILECERTIFICATE', 4),
  (PaperKind.domicile, 'RESIDENCECERTIFICATE', 4),
  (PaperKind.domicile, 'RESIDENTCERTIFICATE', 4),
  (PaperKind.domicile, 'RESIDENTIALCERTIFICATE', 4),
  (PaperKind.domicile, 'NATIVITYCERTIFICATE', 4),
  (PaperKind.domicile, 'DOMICILE', 2),
  (PaperKind.domicile, 'BONAFIDERESIDENT', 2),
  (PaperKind.birthCertificate, 'BIRTHCERTIFICATE', 4),
  (PaperKind.birthCertificate, 'CERTIFICATEOFBIRTH', 4),
  (PaperKind.birthCertificate, 'REGISTRATIONOFBIRTH', 2),
  (PaperKind.birthCertificate, 'BIRTHSANDDEATHS', 2),
  (PaperKind.birthCertificate, 'PLACEOFBIRTH', 1),
  (PaperKind.experience, 'EXPERIENCECERTIFICATE', 4),
  (PaperKind.experience, 'EXPERIENCELETTER', 4),
  (PaperKind.experience, 'SERVICECERTIFICATE', 4),
  (PaperKind.experience, 'RELIEVINGLETTER', 4),
  (PaperKind.experience, 'WORKEDWITHUS', 3),
  (PaperKind.experience, 'HASWORKED', 3),
  (PaperKind.experience, 'TOWHOMITMAYCONCERN', 1),
  (PaperKind.bankPassbook, 'PASSBOOK', 4),
  (PaperKind.bankPassbook, 'SAVINGSBANK', 2),
  (PaperKind.bankPassbook, 'IFSC', 2),
  (PaperKind.bankPassbook, 'MICR', 1),
  (PaperKind.bankPassbook, 'ACCOUNTNO', 1),
  (PaperKind.admitCard, 'ADMITCARD', 4),
  (PaperKind.admitCard, 'HALLTICKET', 4),
  (PaperKind.admitCard, 'CALLLETTER', 4),
  (PaperKind.admitCard, 'ADMISSIONCERTIFICATE', 3),
  (PaperKind.admitCard, 'REPORTINGTIME', 2),
  (PaperKind.admitCard, 'EXAMINATIONCENTRE', 2),
  (PaperKind.admitCard, 'EXAMCENTRE', 2),
  (PaperKind.admitCard, 'CENTREOFEXAMINATION', 2),
  (PaperKind.declaration, 'SELFDECLARATION', 4),
  (PaperKind.declaration, 'AFFIDAVIT', 4),
  (PaperKind.declaration, 'UNDERTAKING', 3),
  (PaperKind.declaration, 'DECLARATIONFORM', 4),
  (PaperKind.declaration, 'HEREBYDECLARE', 2),
  (PaperKind.declaration, 'SOLEMNLYAFFIRM', 2),
  (PaperKind.resume, 'CURRICULUMVITAE', 5),
  (PaperKind.resume, 'CAREEROBJECTIVE', 5),
  (PaperKind.resume, 'WORKEXPERIENCE', 3),
  (PaperKind.resume, 'EDUCATIONALQUALIFICATION', 2),
  (PaperKind.resume, 'PERSONALDETAILS', 2),
  (PaperKind.resume, 'HOBBIES', 2),
];

/// The two school examinations are told apart by words that contain each
/// other ("Senior Secondary School" and "Secondary School"), so the
/// twelfth's are looked for first and taken out.
final _twelfth = RegExp(
  'SENIORSECONDARY|SENIORSCHOOLCERT|HIGHERSECONDARY|INTERMEDIATE|'
  'PREUNIVERSITY|INDIANSCHOOLCERTIFICATE|PLUSTWO',
);
final _tenth = RegExp(
  'SECONDARYSCHOOL|SECONDARYEXAM|SECONDARYCERTIFICATE|HIGHSCHOOLEXAM|'
  'HIGHSCHOOLCERT|MATRICULATION|MADHYAMIK|CERTIFICATEOFSECONDARY',
);
final _twelfthWord = RegExp(r'\b(HSC|H\.S\.C|XII|12TH|\+2)\b');
final _tenthWord = RegExp(r'\b(SSC|S\.S\.C|SSLC|CLASS X|10TH)\b');

/// A board is for both, and says so in its name.
final _board = RegExp('(BOARD|COUNCIL)[A-Z]{0,60}?EDUCATION');

final _marks = RegExp(
  'MARKSHEET|MARKSSHEET|STATEMENTOFMARKS|MARKSSTATEMENT|GRADESHEET|'
  'STATEMENTOFSUBJECT|MARKSOBTAINED|MARKSCUM|PASSCERTIFICATE',
);

PaperKind? recognisePaper(PaperLayout layout) {
  final rows = layout.rows;
  if (rows.isEmpty) {
    return null;
  }
  Iterable<String> linesOf(Iterable<List<LayoutCell>> rows) =>
      rows.expand((row) => row.map((cell) => cell.text));
  // Instructions at the foot of a long paper name all kinds of others
  // ("bring your PAN card or driving licence"): there, words count half.
  final head = rows.length > 15 ? (rows.length * 0.6).ceil() : rows.length;
  final top = Wording(linesOf(rows.take(head)));
  final foot = Wording(linesOf(rows.skip(head)));

  final scores = <PaperKind, int>{};
  void speak(PaperKind kind, int weight) =>
      scores[kind] = (scores[kind] ?? 0) + weight;
  final heard = <(PaperKind, String)>[];
  for (final (kind, words, weight) in _signs) {
    // "Degree of" inside a longer phrase already heard is no second sign.
    if (heard.any((h) => h.$1 == kind && h.$2.contains(words))) {
      continue;
    }
    if (top.says(words)) {
      speak(kind, weight);
      heard.add((kind, words));
    } else if (weight > 1 && foot.says(words)) {
      speak(kind, weight ~/ 2);
    }
  }

  final spaced = linesOf(rows.take(head)).join(' ').toUpperCase();
  final school = bareWords(spaced).replaceAll(_board, ' ');
  final marks = _marks.hasMatch(school) ? 2 : 0;
  if (_twelfth.hasMatch(school)) {
    speak(PaperKind.marks12, 3 + marks);
  } else if (_twelfthWord.hasMatch(spaced)) {
    speak(PaperKind.marks12, 2 + marks);
  }
  if (_tenth.hasMatch(school.replaceAll(_twelfth, ' '))) {
    speak(PaperKind.marks10, 3 + marks);
  } else if (_tenthWord.hasMatch(spaced)) {
    speak(PaperKind.marks10, 2 + marks);
  }

  // A number of its own kind, with a pattern or a check digit to it.
  for (final detail in findDetails(layout, null)) {
    switch (detail.kind) {
      case DetailKind.aadhaar:
        speak(PaperKind.aadhaar, 3);
      case DetailKind.virtualId:
        speak(PaperKind.aadhaar, 2);
      case DetailKind.pan:
        speak(PaperKind.pan, 2);
      case DetailKind.voterId:
        speak(PaperKind.voterId, 2);
      case DetailKind.drivingLicence:
        speak(PaperKind.drivingLicence, 2);
      case DetailKind.birthDate:
        speak(PaperKind.aadhaar, 1);
      case _:
    }
  }
  if (rows.any((row) => row.any((cell) => cell.text.startsWith('P<IND')))) {
    speak(PaperKind.passport, 4);
  }

  final best = scores.values.fold(0, math.max);
  final near = scores.entries.where((e) => e.value > best - _lead).toList();
  return best >= _plain && near.length == 1 ? near.single.key : null;
}

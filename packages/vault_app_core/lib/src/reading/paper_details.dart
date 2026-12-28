/// The numbers, dates and names on a paper that a form asks for
/// (2026-12-28), each with what the paper calls it.
///
/// A number copied wrong is worse than none. So a sign the reader is not
/// sure of keeps the whole number from being offered, unless a check digit
/// says it is right; and a letter is only read as a digit, or the other
/// way round, where the number's own pattern leaves no other choice.
library;

import 'dart:math' as math;

import 'package:vault_domain/vault_domain.dart';

import 'lookalikes.dart';
import 'paper_kind.dart';
import 'paper_layout.dart';
import 'paper_text.dart';

/// In the order they are offered.
enum DetailKind {
  aadhaar,
  virtualId,
  pan,
  voterId,
  drivingLicence,
  passport,
  number,
  ifsc,
  marks,
  birthDate,
  issueDate,
  expiryDate,
  date,
  address,
  name,
  fatherName,
  motherName,
}

final class PaperDetail {
  const PaperDetail({
    required this.kind,
    required this.value,
    required this.shown,
    required this.label,
    required this.parts,
  });

  final DetailKind kind;

  /// As a form takes it: `999941057058`.
  final String value;

  /// As a person reads it: `9999 4105 7058`.
  final String shown;

  /// What the paper calls it (`Roll No`), for a kind that has no name of
  /// its own.
  final String label;

  /// Where it is written: a piece of one line, or of several for an
  /// address.
  final List<TextLine> parts;

  /// Says what sort of thing it is, never what it says.
  @override
  String toString() => 'PaperDetail(${kind.name})';
}

/// Below this for its least sure sign, a value is not offered. On clearly
/// photographed papers none of 542 values was lost to it; on badly
/// photographed ones it holds back most of the wrong ones.
const _sure = 0.8;

/// The same for a number whose check digit fits.
const _checked = 0.4;

List<PaperDetail> findDetails(PaperLayout layout, PaperKind? kind) {
  final found = _Finder(layout, kind).run();
  final seen = <(DetailKind, String)>{};
  return [
    for (final of in DetailKind.values)
      for (final detail in found)
        if (detail.kind == of && seen.add((detail.kind, detail.value))) detail,
  ];
}

final class _Finder {
  _Finder(this.layout, this.paper);

  final PaperLayout layout;
  final PaperKind? paper;
  final List<PaperDetail> _found = [];

  /// What of each line is spoken for.
  final Map<PaperLine, List<(int, int)>> _taken = {};

  List<PaperDetail> run() {
    for (final cell in layout.cells) {
      _numbersOfAKind(cell);
      _dates(cell);
      _marks(cell);
      _numbers(cell);
    }
    layout.cells
      ..forEach(_address)
      ..forEach(_names);
    return _found;
  }

  bool _free(PaperLine line, int from, int to) =>
      !(_taken[line] ?? const []).any((t) => from < t.$2 && to > t.$1);

  void _add(
    LayoutCell cell,
    DetailKind kind,
    int from,
    int to, {
    required String value,
    String? shown,
    String label = '',
  }) {
    _put(kind, value, shown ?? cell.text.substring(from, to), label, [
      TextLine(cell.line, from, to),
    ]);
  }

  void _put(
    DetailKind kind,
    String value,
    String shown,
    String label,
    List<TextLine> parts,
  ) {
    _found.add(
      PaperDetail(
        kind: kind,
        value: value,
        shown: shown,
        label: label,
        parts: parts,
      ),
    );
    for (final TextLine(:line, :from, :to) in parts) {
      (_taken[line] ??= []).add((from, to));
    }
  }

  // ── Numbers with a pattern of their own ───────────────────────────────

  void _numbersOfAKind(LayoutCell cell) {
    final signs = _Signs(cell.line);
    for (var i = 0; i < signs.length; i++) {
      if (!_free(cell.line, signs.at[i], signs.at[i] + 1)) {
        continue;
      }
      _Fit? hit;
      if (signs.startsDigits(i)) {
        hit = signs.fit(i, '9999999999999999', repairs: 3);
        if (hit != null && !signs.digitAfter(hit) && verhoeff(hit.value)) {
          final label = _before(cell, hit.from);
          if (hit.least >= _checked && bareWords(label).endsWith('VID')) {
            _add(
              cell,
              DetailKind.virtualId,
              hit.from,
              hit.to,
              value: hit.value,
              shown: _inFours(hit.value),
            );
            continue;
          }
        }
        hit = signs.fit(i, '999999999999', repairs: 3);
        if (hit != null &&
            !signs.digitAfter(hit) &&
            hit.least >= _checked &&
            hit.value.compareTo('2') > 0 &&
            verhoeff(hit.value) &&
            _isAadhaar(cell, hit)) {
          _add(
            cell,
            DetailKind.aadhaar,
            hit.from,
            hit.to,
            value: hit.value,
            shown: _inFours(hit.value),
          );
          continue;
        }
      }
      if (!signs.startsWord(i)) {
        continue;
      }
      if (_whole(signs, i, 'AAAAA9999A') case final hit?
          when 'PCHFATBLJG'.contains(hit.value[3])) {
        _add(cell, DetailKind.pan, hit.from, hit.to, value: hit.value);
      } else if (_whole(signs, i, 'AA-99-99999999999') case final hit?
          when _yearFits(hit.value.substring(4, 8))) {
        _add(
          cell,
          DetailKind.drivingLicence,
          hit.from,
          hit.to,
          value: hit.value,
          shown: '${hit.value.substring(0, 4)} ${hit.value.substring(4)}',
        );
      } else if (_whole(signs, i, 'AAA9999999') case final hit?
          when _called(cell, hit.from, const [
            'ELECT',
            'EPIC',
            'VOTER',
            'ID',
          ])) {
        _add(cell, DetailKind.voterId, hit.from, hit.to, value: hit.value);
      } else if (_whole(signs, i, 'AAAA0******') case final hit?
          when hit.value.substring(5).contains(RegExp('[0-9]{3}')) &&
              _called(cell, hit.from, const ['IFS', 'IFSC', 'CODE'])) {
        _add(cell, DetailKind.ifsc, hit.from, hit.to, value: hit.value);
      } else if (_whole(signs, i, 'A9999999') case final hit?
          when _isPassport(cell, hit.from)) {
        _add(cell, DetailKind.passport, hit.from, hit.to, value: hit.value);
      }
    }
  }

  /// [pattern] at [i], a word or words of their own, and sure enough.
  _Fit? _whole(_Signs signs, int i, String pattern) {
    final hit = signs.fit(i, pattern, repairs: 2);
    return hit != null && signs.endsWord(hit) && hit.least >= _sure
        ? hit
        : null;
  }

  /// Twelve digits that check: one in ten numbers of that length does, so
  /// it takes more to call it an Aadhaar number.
  bool _isAadhaar(LayoutCell cell, _Fit hit) {
    final label = _labelOf(cell, hit.from, _callsANumber);
    if (label != null) {
      return RegExp('AADHA|ADHAR|UID').hasMatch(bareWords(label));
    }
    return paper == PaperKind.aadhaar ||
        _inThrees.hasMatch(cell.text.substring(hit.from, hit.to));
  }

  /// Three groups of four, one of the gaps lost at most.
  static final _inThrees = RegExp(r'^(\S{4} \S{4} ?\S{4}|\S{8} \S{4})$');

  bool _isPassport(LayoutCell cell, int from) =>
      paper == PaperKind.passport ||
      (_labelOf(cell, from, _callsANumber) != null &&
          _called(cell, from, const ['PASSPORT']));

  /// Nothing else is printed as its name.
  bool _called(LayoutCell cell, int from, List<String> names) {
    final label = _labelOf(cell, from, _callsANumber);
    return label == null || names.any(bareWords(label).contains);
  }

  static bool _yearFits(String year) =>
      year.compareTo('1950') >= 0 && year.compareTo('2100') < 0;

  static String _inFours(String digits) => [
    for (var i = 0; i < digits.length; i += 4) digits.substring(i, i + 4),
  ].join(' ');

  // ── Dates ─────────────────────────────────────────────────────────────

  static const _d = '[0-9OoQIl|ZzSsB]';
  static final _date = RegExp(
    '(?<![0-9A-Za-z])($_d{1,2})( ?[-/.] ?)?($_d{1,2})( ?[-/.] ?)?($_d{4})'
    '(?![0-9A-Za-z])',
  );
  static final _yearFirst = RegExp(
    '(?<![0-9A-Za-z])([0-9]{4})-([0-9]{2})-([0-9]{2})(?![0-9A-Za-z])',
  );
  static final _named = RegExp(
    '(?<![0-9A-Za-z])($_d{1,2})(?:st|nd|rd|th)?[ ,./-]{0,2}'
    '(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*'
    '[ ,./-]{0,3}($_d{4})(?![0-9A-Za-z])',
    caseSensitive: false,
  );

  void _dates(LayoutCell cell) {
    final text = cell.text;
    for (final match in _date.allMatches(text)) {
      final (first, second) = (match[2], match[4]);
      final day = _digits(match[1]!);
      final month = _digits(match[3]!);
      final year = _digits(match[5]!);
      // A slash that got lost leaves both of its numbers whole; without
      // any at all only a date of birth is still taken for a date.
      final lost = first == null || second == null;
      if (lost && (day.length < 2 || month.length < 2)) {
        continue;
      }
      if (first == null &&
          second == null &&
          !_birth(_labelOf(cell, match.start, _callsADate))) {
        continue;
      }
      final mark = (first ?? second ?? '/').trim();
      _addDate(cell, match, day, month, year, '$day$mark$month$mark$year');
    }
    for (final match in _yearFirst.allMatches(text)) {
      _addDate(cell, match, match[3]!, match[2]!, match[1]!, match[0]!);
    }
    for (final match in _named.allMatches(text)) {
      final month = _months.indexOf(match[2]!.toLowerCase()) + 1;
      final (day, year) = (_digits(match[1]!), _digits(match[3]!));
      _addDate(cell, match, day, '$month', year, match[0]!);
    }
  }

  static const _months = [
    'jan', 'feb', 'mar', 'apr', 'may', 'jun', //
    'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
  ];

  void _addDate(
    LayoutCell cell,
    RegExpMatch match,
    String day,
    String month,
    String year,
    String value,
  ) {
    final label = _labelOf(cell, match.start, _callsADate);
    if (label == null ||
        !_free(cell.line, match.start, match.end) ||
        !_isDate(int.parse(day), int.parse(month), int.parse(year)) ||
        !_sureOfDate(cell.line, match.start, match.end)) {
      return;
    }
    final bare = bareWords(label);
    _add(
      cell,
      _birth(label)
          ? DetailKind.birthDate
          : bare.contains('ISSUE')
          ? DetailKind.issueDate
          : says(bare, 'EXPIRY') || bare.contains('VALID')
          ? DetailKind.expiryDate
          : DetailKind.date,
      match.start,
      match.end,
      value: value,
      shown: value,
      label: label,
    );
  }

  static bool _isDate(int day, int month, int year) {
    if (year < 1915 || year > 2099 || month < 1 || month > 12 || day < 1) {
      return false;
    }
    // The last day of a month is the day before the next one's first.
    return day <= DateTime.utc(year, month + 1, 0).day;
  }

  /// Digits have to be sure; the marks between them less so.
  static bool _sureOfDate(PaperLine line, int from, int to) {
    for (var i = from; i < to; i++) {
      final sign = line.text[i];
      if (sign != ' ' &&
          line.sureAs(i, digitFor) <
              (digitFor(sign) == null ? _checked : _sure)) {
        return false;
      }
    }
    return true;
  }

  static String _digits(String text) =>
      [for (var i = 0; i < text.length; i++) digitFor(text[i]) ?? ''].join();

  static bool _birth(String? label) {
    if (label == null) {
      return false;
    }
    final bare = bareWords(label);
    return says(bare, 'DATEOFBIRTH') ||
        bare.contains('BIRTH') ||
        bare.contains('DOB');
  }

  static bool _callsADate(String label) {
    final bare = bareWords(label);
    return _birth(label) ||
        says(bare, 'EXPIRY') ||
        says(bare, 'VALIDITY') ||
        const [
          'DATE', 'DATED', 'ISSUE', 'EXPIR', 'VALID', 'UPTO', 'TILL', 'JOIN', //
        ].any(bare.contains) ||
        bare == 'DT';
  }

  // ── Marks ─────────────────────────────────────────────────────────────

  static final _result = RegExp(
    r'(?<![0-9.])([0-9]{1,3}(?:\.[0-9]{1,3})?) ?%|'
    '(?<![0-9./])([0-9]{2,4} ?/ ?[0-9]{2,4})(?![0-9/])|'
    r'(?<![0-9.])([0-9]{1,2}\.[0-9]{1,2})(?![0-9.])',
  );

  void _marks(LayoutCell cell) {
    for (final match in _result.allMatches(cell.text)) {
      final label = _labelOf(cell, match.start, (label) {
        final bare = bareWords(label);
        return const ['PERCENT', 'CGPA', 'SGPA'].any(bare.contains) ||
            // A till's receipt has totals too, but none out of so many.
            (match[3] == null &&
                const [
                  'TOTAL', 'AGGREGATE', 'MARKSOBTAINED', //
                ].any(bare.contains));
      });
      if (label == null ||
          !_free(cell.line, match.start, match.end) ||
          cell.line.leastSureOf(match.start, match.end) < _sure) {
        continue;
      }
      _add(
        cell,
        DetailKind.marks,
        match.start,
        match.end,
        value: (match[1] ?? match[2] ?? match[3]!).replaceAll(' ', ''),
        shown: match[0],
        label: label,
      );
    }
  }

  // ── Any other number ──────────────────────────────────────────────────

  static final _groups = RegExp(
    '(?<![0-9A-Za-z/.-])[0-9]{2,}(?: [0-9]{2,})+(?![0-9A-Za-z/.-])',
  );

  /// Not the "No." the space after which got lost.
  static final _word = RegExp(
    r'(?<![A-Za-z0-9])(?!(?:No|NO|Nos|NOS)\.)[A-Za-z0-9]+(?:[-/.][A-Za-z0-9]+)*',
  );

  void _numbers(LayoutCell cell) {
    for (final pattern in [_groups, _word]) {
      for (final match in pattern.allMatches(cell.text)) {
        final number = _zeros(match[0]!).replaceAll(' ', '');
        final digits = number.codeUnits.where(isDigit).length;
        if (digits < (pattern == _groups ? 8 : 5) ||
            number.length > 25 ||
            !_free(cell.line, match.start, match.end) ||
            !_sureOfNumber(cell.line, match.start, match.end)) {
          continue;
        }
        final series = _seriesOf(cell, match.start);
        final label = series?.$2 ?? _labelOf(cell, match.start, _callsANumber);
        if (label == null || _notWorthIt.hasMatch(bareWords(label))) {
          continue;
        }
        final from = series?.$1 ?? match.start;
        _add(
          cell,
          DetailKind.number,
          from,
          match.end,
          value: [
            cell.text.substring(from, match.start).trimRight(),
            number,
          ].join(),
          label: label,
        );
      }
    }
  }

  /// The letters of a series right before the number at [from], as in
  /// "Serial No. SB 0042715": where they begin, and what the paper calls the
  /// number with them.
  (int, String)? _seriesOf(LayoutCell cell, int from) {
    final letters = _series.firstMatch(cell.text.substring(0, from));
    if (letters == null ||
        _noSeries.contains(letters[1]) ||
        _numberWords.contains(letters[1]) ||
        !isDigit(cell.text.codeUnitAt(from)) ||
        !_free(cell.line, letters.start, from) ||
        cell.line.leastSureOf(letters.start, from - 1) < _sure) {
      return null;
    }
    final label = _labelOf(cell, letters.start, _callsANumber);
    // A bank's own: "A/c No. SB 1234567" is a savings account.
    return label == null || bareWords(label).startsWith('AC')
        ? null
        : (letters.start, label);
  }

  static final _series = RegExp(r'(?<![A-Za-z0-9])([A-Z]{1,3}) $');
  static const _noSeries = {
    'PIN', 'TEL', 'MOB', 'PH', 'FAX', 'RS', 'INR', 'DT', 'OF', 'AND', 'THE', //
    'FOR', 'TO', 'IS', 'IN', 'ON', 'BY',
  };

  /// An O among digits, as in 91O6751: nobody numbers like that.
  static String _zeros(String text) => text.replaceAllMapped(
    RegExp('[0-9O]*(?:[0-9]{3}O|O[0-9]{3})[0-9O]*'),
    (m) => m[0]!.replaceAll('O', '0'),
  );

  /// An O or a 0 is as sure as both of them together, beside a digit.
  static bool _sureOfNumber(PaperLine line, int from, int to) {
    bool digit(int i) =>
        i >= from && i < to && isDigit(line.text.codeUnitAt(i));
    for (var i = from; i < to; i++) {
      final sure = 'O0'.contains(line.text[i]) && (digit(i - 1) || digit(i + 1))
          ? line.sureAs(i, digitFor)
          : line.sure[i];
      if (line.text[i] != ' ' && sure < _sure) {
        return false;
      }
    }
    return true;
  }

  static final _notWorthIt = RegExp(
    'MOBILE|PHONE|CONTACT|TELE|FAX|HELPLINE|TOLL|BOX|PINCODE|PASSWORD',
  );

  static const _numberWords = {
    'NO', 'NOS', 'NUMBER', 'NUM', 'NR', 'CODE', 'ID', 'ROLL', 'REG', 'REGN', //
    'REGD', 'SR', 'SL', 'AC', 'CIF', 'MICR', 'SEAT', 'INDEX', 'FILE', 'REF',
    'UAN', 'APAAR', 'TICKET', 'PRN', 'IFSC', 'IFS', 'VID', 'UID', 'PAN',
  };
  static const _numberStarts = [
    'REGIST', 'ENROL', 'CERTIF', 'SERIAL', 'APPLICA', 'ACCOUNT', 'REFER', //
    'AADHA', 'PASSPORT', 'ROLL',
  ];

  static bool _callsANumber(String label) => label
      .split(RegExp('[ .:/()-]+'))
      .map(bareWords)
      .any(
        (word) =>
            _numberWords.contains(word) || _numberStarts.any(word.startsWith),
      );

  // ── The address ───────────────────────────────────────────────────────

  /// Nobody's but the holder's: not "Branch address", "Centre address".
  static final _addressLabel = RegExp(
    r'^(?:[^/]*/)?\s*(?:(?:permanent|present|current|residential|postal)\s+)?'
    r'address\s*[:.-]*\s*',
    caseSensitive: false,
  );

  /// What an address ends with: the six digits of its PIN code.
  static final _pinCode = RegExp('(?<![0-9])[1-9][0-9]{2} ?[0-9]{3}(?![0-9])');

  static const _addressLines = 8;

  void _address(LayoutCell cell) {
    final label = _addressLabel.firstMatch(cell.text);
    if (label == null) {
      return;
    }
    final parts = <TextLine>[];
    if (label.end < cell.text.length) {
      parts.add(TextLine(cell.line, label.end, cell.text.length));
    }
    for (final row in layout.block(cell).take(_addressLines)) {
      if (parts.isNotEmpty && _pinCode.hasMatch(parts.last.text)) {
        break;
      }
      parts.addAll([
        for (final piece in row)
          if (!identical(piece, cell))
            TextLine(piece.line, 0, piece.text.length),
      ]);
    }
    if (parts.isNotEmpty &&
        _pinCode.hasMatch(parts.last.text) &&
        parts.every(_sureOfWords)) {
      final value = _words(parts.map((part) => part.text.trim()).join(' '));
      _put(DetailKind.address, value, value, '', parts);
    }
  }

  /// Names and addresses with what is easily misread in them put right:
  /// "S/0", and an I for which no word begins with an l.
  static String _words(String text) => text
      .replaceAllMapped(RegExp(r'\b([SDWC])/0(?![0-9])'), (m) => '${m[1]}/O')
      .replaceAll(RegExp(r'\bl(?=[b-df-hj-np-tv-z])'), 'I')
      .replaceAllMapped(
        RegExp(r'\b[A-Zl]*(?:[A-Z]{2}l|l[A-Z]{2})[A-Zl]*\b'),
        (m) => m[0]!.replaceAll('l', 'I'),
      );

  /// Every digit is sure, and so are the letters on the whole.
  static bool _sureOfWords(TextLine part) {
    final TextLine(:line, :from, :to) = part;
    for (var i = from; i < to; i++) {
      final sign = line.text[i];
      if (sign != ' ' &&
          line.sure[i] < (isDigit(sign.codeUnitAt(0)) ? _sure : _checked)) {
        return false;
      }
    }
    return line.sureOf(from, to) >= 0.9;
  }

  // ── Names ─────────────────────────────────────────────────────────────

  static const _nameLabels = {
    'NAME': DetailKind.name,
    'FULLNAME': DetailKind.name,
    'CANDIDATENAME': DetailKind.name,
    'CANDIDATESNAME': DetailKind.name,
    'NAMEOFCANDIDATE': DetailKind.name,
    'NAMEOFTHECANDIDATE': DetailKind.name,
    'STUDENTNAME': DetailKind.name,
    'STUDENTSNAME': DetailKind.name,
    'NAMEOFSTUDENT': DetailKind.name,
    'NAMEOFTHESTUDENT': DetailKind.name,
    'APPLICANTNAME': DetailKind.name,
    'APPLICANTSNAME': DetailKind.name,
    'NAMEOFAPPLICANT': DetailKind.name,
    'NAMEOFTHEAPPLICANT': DetailKind.name,
    'ELECTORSNAME': DetailKind.name,
    'SURNAME': DetailKind.name,
    'GIVENNAME': DetailKind.name,
    'GIVENNAMES': DetailKind.name,
    'FATHERNAME': DetailKind.fatherName,
    'FATHERSNAME': DetailKind.fatherName,
    'NAMEOFFATHER': DetailKind.fatherName,
    'MOTHERNAME': DetailKind.motherName,
    'MOTHERSNAME': DetailKind.motherName,
    'NAMEOFMOTHER': DetailKind.motherName,
  };

  void _names(LayoutCell cell) {
    // On an Aadhaar card the name has no label; it stands over the date of
    // birth.
    if (paper == PaperKind.aadhaar &&
        _found.any(
          (d) =>
              d.kind == DetailKind.birthDate &&
              identical(d.parts.first.line, cell.line),
        )) {
      if (layout.above(cell) case final name?) {
        _addName(name, 0, DetailKind.name, '');
      }
    }
    final (label, kind, end) = _nameLabel(cell.text);
    if (kind == null) {
      return;
    }
    if (_addName(cell, end, kind, label)) {
      return;
    }
    // Written beside its label or under it, not after it.
    if (cell.text.substring(end).contains(RegExp('[A-Za-z0-9]'))) {
      return;
    }
    for (final near in [layout.rightOf(cell), layout.below(cell)]) {
      if (near != null && _addName(near, 0, kind, label)) {
        return;
      }
    }
  }

  /// The label [text] begins with, what it is for, and where it ends. What
  /// stands before a slash may be the same label in another script.
  static (String, DetailKind?, int) _nameLabel(String text) {
    final slash = text.indexOf('/');
    for (final start in [0, if (slash >= 0) slash + 1]) {
      var found = ('', null as DetailKind?, 0);
      for (final end in [
        for (var i = start + 3; i <= text.length; i++)
          if (i == text.length || ' :.-('.contains(text[i])) i,
      ].take(5)) {
        final kind = _nameLabels[bareWords(text.substring(start, end))];
        if (kind != null) {
          final close = text.startsWith('(s)', end) ? end + 3 : end;
          found = (_clean(text.substring(start, close)), kind, close);
        }
      }
      if (found.$2 != null) {
        return found;
      }
    }
    return ('', null, 0);
  }

  /// Not "Name of the bank", and without a stray small letter before it.
  static final _name = RegExp(
    r"^[ :.-]*(?:[a-z] )?((?!(?:of|in|as|and)\b)[A-Za-z][A-Za-z.' ]+[A-Za-z.])"
    r'\s*$',
    caseSensitive: false,
  );

  bool _addName(LayoutCell cell, int from, DetailKind kind, String label) {
    final match = _name.firstMatch(cell.text.substring(from));
    if (match == null) {
      return false;
    }
    final value = match[1]!;
    final start = from + match[0]!.indexOf(value);
    final end = start + value.length;
    final name = _words(value);
    if (value.length > 40 ||
        !_free(cell.line, start, end) ||
        _nameLabel(value).$2 != null ||
        _callsADate(value) ||
        _callsANumber(value) ||
        cell.line.leastSureOf(start, end) < 0.5 ||
        cell.line.sureOf(start, end) < 0.9) {
      return false;
    }
    _add(cell, kind, start, end, value: name, shown: name, label: label);
    return true;
  }

  // ── What the paper calls a value ──────────────────────────────────────

  /// The label of the value at [from]: what is written before it, or, at
  /// the beginning of a line, to its left or above it.
  String? _labelOf(
    LayoutCell cell,
    int from,
    bool Function(String label) fits,
  ) {
    final before = _before(cell, from);
    if (before.isNotEmpty) {
      // The end of it says so: "H NO 7 MG ROAD PUNE" calls no number.
      final words = before.split(' ');
      final end = words.skip(math.max(0, words.length - 3)).join(' ');
      return fits(end) ? _asPrinted(before) : null;
    }
    for (final near in [layout.leftOf(cell), layout.above(cell)]) {
      if (near != null) {
        final label = _clean(near.text);
        if (label.isNotEmpty && label.length <= 40 && fits(label)) {
          return _asPrinted(label);
        }
      }
    }
    return null;
  }

  /// [label] as it must have been printed: "Cetiticte No" is one of the
  /// labels papers have, with two letters misread.
  static String _asPrinted(String label) {
    final bare = bareWords(label);
    for (final known in _labels) {
      final right = bareWords(known);
      if (bare != right &&
          (bare.length - right.length).abs() <= 1 &&
          changes(bare, right) <= right.length ~/ 6) {
        return known;
      }
    }
    return label;
  }

  static const _labels = [
    'Roll No', 'Roll Number', 'Certificate No', 'Registration No', //
    'Registration Number', 'Enrolment No', 'Enrollment No', 'Account No',
    'Account Number', 'Application No', 'Serial No', 'Ration Card No',
    'MICR Code', 'Customer ID', 'Date of Examination',
  ];

  static const _small = {
    'of', 'the', 'no', 'number', 'and', 'in', 'id', 'code', 'for', 'to', //
  };

  /// The last words before [from] that belong together: "bearing Roll No."
  /// is "Roll No".
  static String _before(LayoutCell cell, int from) {
    final words = _clean(cell.text.substring(0, from)).split(' ');
    var first = words.length;
    while (first > 0 && words.length - first < 5) {
      final word = words[first - 1];
      final small = word.isNotEmpty && word[0] == word[0].toLowerCase();
      if (word.endsWith(',') ||
          word.endsWith(';') ||
          word.contains(RegExp('[0-9]{2}')) ||
          (small &&
              word.contains(RegExp('^[a-z]')) &&
              !_small.contains(word.replaceAll(RegExp('[^a-z]'), '')))) {
        break;
      }
      first--;
    }
    return words.sublist(first).join(' ').trim();
  }

  /// "CIFNo.", the space having got lost.
  static final _gluedNo = RegExp(r'([A-Za-z]{2})(No)\b');

  /// How a passbook writes "Account".
  static final _account = RegExp(r'\bA ?/ ?[cC]\b');

  /// Without what stands before a slash if that is no English, and without
  /// the colon.
  static String _clean(String label) {
    var text = label.replaceAll(_account, 'Account');
    final slash = text.indexOf('/');
    if (slash > 0 && slash < text.length - 3) {
      final (first, second) = (
        text.substring(0, slash),
        text.substring(slash + 1),
      );
      if (!_callsADate(first) &&
          !_callsANumber(first) &&
          (_callsADate(second) || _callsANumber(second))) {
        text = second;
      }
    }
    return text
        .replaceAllMapped(_gluedNo, (m) => '${m[1]} ${m[2]}')
        .replaceAll(RegExp(r'^[\s:.,#/*-]+|[\s:.,#/*-]+$'), '')
        .replaceAll(RegExp(r'\s+'), ' ');
  }
}

/// Where the first eight digits of the Aadhaar numbers on a paper are: what
/// a masked copy leaves out. These are more places than [findDetails] has
/// numbers for: a digit that is hard to read is no reason not to cover it.
List<TextLine> findAadhaarDigits(PaperLayout layout, PaperKind? kind) {
  final known = {
    for (final detail in findDetails(layout, kind))
      if (detail.kind == DetailKind.aadhaar) detail.value,
  };
  if (known.isEmpty && kind != PaperKind.aadhaar) {
    return const [];
  }
  final found = <TextLine>[];
  for (final cell in layout.cells) {
    final signs = _Signs(cell.line);
    var hit = false;
    for (var i = 0; i + 12 <= signs.length; i++) {
      final twelve = signs.startsDigits(i)
          ? signs.fit(i, '999999999999', repairs: 4)
          : null;
      if (twelve != null &&
          !signs.digitAfter(twelve) &&
          (known.contains(twelve.value) ||
              _Finder._inThrees.hasMatch(
                cell.text.substring(twelve.from, twelve.to),
              ))) {
        found.add(TextLine(cell.line, twelve.from, signs.at[i + 7] + 1));
        hit = true;
        i += 11;
      }
    }
    // One digit too many or too few was read.
    if (!hit) {
      for (final match in _nearlyInThrees.allMatches(cell.text)) {
        found.add(
          TextLine(cell.line, match.start, match.start + match[1]!.length),
        );
      }
    }
  }
  return found;
}

final _nearlyInThrees = RegExp(
  '(?<![0-9A-Za-z] ?)([0-9OoQIlSB]{3,5} [0-9OoQIlSB]{3,5}) [0-9OoQIlSB]{3,5}'
  '(?! ?[0-9A-Za-z])',
);

/// A piece of a line that has a number's pattern.
typedef _Fit = ({String value, int from, int to, int end, double least});

/// The signs of a line without its spaces, each knowing where it stood.
final class _Signs {
  _Signs(this.line)
    : at = [
        for (var i = 0; i < line.text.length; i++)
          if (line.text[i] != ' ') i,
      ];

  final PaperLine line;
  final List<int> at;

  int get length => at.length;

  String _sign(int i) => line.text[at[i]];

  bool _alike(int i) =>
      isDigit(line.text.codeUnitAt(at[i])) ||
      isLetter(line.text.codeUnitAt(at[i]));

  /// No digit stands right before [i].
  bool startsDigits(int i) =>
      digitFor(_sign(i)) != null &&
      (i == 0 || !isDigit(line.text.codeUnitAt(at[i - 1])));

  bool startsWord(int i) => i == 0 || at[i] > at[i - 1] + 1 || !_alike(i - 1);

  bool endsWord(_Fit hit) =>
      hit.end >= length ||
      at[hit.end] > at[hit.end - 1] + 1 ||
      !_alike(hit.end);

  bool digitAfter(_Fit hit) =>
      hit.end < length && isDigit(line.text.codeUnitAt(at[hit.end]));

  /// The signs from [i] on if they have [pattern]: `A` a letter, `9` a
  /// digit, `0` that digit, `*` either, `-` a dash, slash or dot that may
  /// be missing. At most [repairs] of them are read as the sign they look
  /// like.
  _Fit? fit(int i, String pattern, {required int repairs}) {
    final value = StringBuffer();
    var next = i;
    var put = 0;
    var least = 1.0;
    for (final kind in pattern.split('')) {
      if (kind == '-') {
        if (next < length && '-/.'.contains(_sign(next))) {
          next++;
        }
        continue;
      }
      if (next >= length) {
        return null;
      }
      final as = switch (kind) {
        'A' => letterFor,
        '*' => _either,
        '0' => _zero,
        _ => digitFor,
      };
      final read = as(_sign(next));
      if (read == null ||
          (read != _sign(next).toUpperCase() && ++put > repairs)) {
        return null;
      }
      least = math.min(least, line.sureAs(at[next], as));
      value.write(read);
      next++;
    }
    return (
      value: value.toString(),
      from: at[i],
      to: at[next - 1] + 1,
      end: next,
      least: least,
    );
  }

  static String? _zero(String sign) => digitFor(sign) == '0' ? '0' : null;

  static String? _either(String sign) {
    final code = sign.codeUnitAt(0);
    return isDigit(code) || isLetter(code) ? sign.toUpperCase() : null;
  }
}

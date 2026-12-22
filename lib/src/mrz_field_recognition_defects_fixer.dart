import 'package:mrz_parser/src/mrz_field_parser.dart';
import 'package:mrz_parser/src/mrz_string_extensions.dart';

class MrzFieldRecognitionDefectsFixer {
  MrzFieldRecognitionDefectsFixer._();

  static String fixDocumentType(String input) =>
      input.replaceSimilarDigitsWithLetters();

  static String fixCheckDigit(String input) =>
      input.replaceSimilarLettersWithDigits();

  static String fixDate(String input) =>
      input.replaceSimilarLettersWithDigits();

  static String fixSex(String input) => input.replaceAll('P', 'F');

  static String fixCountryCode(String input) =>
      input.replaceSimilarDigitsWithLetters();

  static String fixNames(String input) =>
      input.replaceSimilarDigitsWithLetters();

  static String fixNationality(String input) =>
      input.replaceSimilarDigitsWithLetters();

  /// Reads [input], a document number, by the numbering rules of the state
  /// that issued it. A number of a state without a rule here is returned as it
  /// was read.
  ///
  /// The Netherlands does not use the letter O in the numbers of its passports
  /// and identity cards, so an O read in one is a 0. Since 1 December 2019 it
  /// does not use the digit 0 in them either:
  /// https://www.rvig.nl/node/356
  /// These documents are valid for ten years at most, so one that expires on
  /// or after 1 December 2029 has no 0. An O read in such a number is some
  /// other character, and the number is returned as it was read for the check
  /// digit to refuse. [expiryDate] is the date as it stands in the MRZ, YYMMDD.
  ///
  /// A document counts as a Dutch passport or identity card when the
  /// Netherlands issued it to one of its own nationals. That leaves out the
  /// residence permit, which it issues to others and whose number may have an
  /// O.
  ///
  /// Like the other fixes in this class, this goes by what the field can hold
  /// and not by its check digit, which is still there to reject the result. It
  /// has one cost: a U read as an O comes out as a 0, and a check digit cannot
  /// tell a U from a 0.
  static String fixDocumentNumber(
    String input, {
    required String issuingState,
    required String nationality,
    required String expiryDate,
  }) =>
      issuingState == _netherlands &&
              nationality == _netherlands &&
              _expiresBefore(expiryDate, _firstDutchExpiryWithoutZero)
          ? input.replaceAll('O', '0')
          : input;

  /// Whether [expiryDate], YYMMDD, lies before [limit]. A date that is not six
  /// digits does not: the parser refuses it later.
  static bool _expiresBefore(String expiryDate, DateTime limit) =>
      _sixDigits.hasMatch(expiryDate) &&
      MrzFieldParser.parseExpiryDate(expiryDate).isBefore(limit);

  static const _netherlands = 'NLD';
  static final _firstDutchExpiryWithoutZero = DateTime(2029, 12);
  static final _sixDigits = RegExp(r'^[0-9]{6}$');
}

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
  /// and identity cards, so an O read in one is a 0:
  /// https://www.rijksoverheid.nl/onderwerpen/paspoort-en-identiteitskaart/vraag-en-antwoord/bevat-mijn-paspoortnummer-het-cijfer-0-of-de-letter-o
  /// A document counts as one of those when the Netherlands issued it to one
  /// of its own nationals. That leaves out the residence permit, which it
  /// issues to others and whose number may have an O.
  ///
  /// Like the other fixes in this class, this goes by what the field can hold
  /// and not by its check digit, which is still there to reject the result. It
  /// has one cost: a U read as an O comes out as a 0, and a check digit cannot
  /// tell a U from a 0.
  static String fixDocumentNumber(
    String input, {
    required String issuingState,
    required String nationality,
  }) =>
      issuingState == _netherlands && nationality == _netherlands
          ? input.replaceAll('O', '0')
          : input;

  static const _netherlands = 'NLD';
}

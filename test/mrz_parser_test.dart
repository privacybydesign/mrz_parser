import 'package:mrz_parser/mrz_parser.dart';
import 'package:mrz_parser/src/travel_document_mrz_parser.dart';
import 'package:test/test.dart';

void main() {
  void expectResultPassport({
    List<String?>? input,
    PassportMrzResult? expectedOutput,
  }) =>
      expect(PassportMrzParser().parse(input), expectedOutput);

  void expectResultTravelDocument({
    List<String?>? input,
    PassportMrzResult? expectedOutput,
  }) =>
      expect(TravelDocumentMrzParser().parse(input), expectedOutput);

  void expectResultIdCard({
    List<String?>? input,
    PassportMrzResult? expectedOutput,
  }) =>
      expect(IdCardMrzParser().parse(input), expectedOutput);

  void expectExceptionPassportParser<T>({List<String?>? input}) =>
      expect(() => PassportMrzParser().parse(input), throwsA(isA<T>()));

  void expectExceptionIdCardParser<T>({List<String?>? input}) =>
      expect(() => IdCardMrzParser().parse(input), throwsA(isA<T>()));

  void expectExceptionTravelDocumentParser<T>({List<String?>? input}) =>
      expect(() => TravelDocumentMrzParser().parse(input), throwsA(isA<T>()));

  group('invalid input throws $InvalidMrzInputException', () {
    test(
      'null input',
      () => expectExceptionPassportParser<InvalidMrzInputException>(),
    );

    test(
      '1-line null input',
      () => expectExceptionPassportParser<InvalidMrzInputException>(
        input: [null],
      ),
    );

    test(
      '1-line input',
      () => expectExceptionPassportParser<InvalidMrzInputException>(
        input: ['0123456789'],
      ),
    );

    test(
      '4-lines input',
      () => expectExceptionPassportParser<InvalidMrzInputException>(
        input: [
          '0123456789',
          '0123456789',
          '0123456789',
          '0123456789',
        ],
      ),
    );
    test(
      '3-lines input with 10 symbols',
      () => expectExceptionPassportParser<InvalidMrzInputException>(
        input: [
          '0123456789',
          '0123456789',
          '0123456789',
        ],
      ),
    );

    test(
      '3-lines input with 40 symbols',
      () => expectExceptionPassportParser<InvalidMrzInputException>(
        input: [
          '0123456789012345678901234567890123456789',
          '0123456789012345678901234567890123456789',
          '0123456789012345678901234567890123456789',
        ],
      ),
    );

    test(
      '2-lines input with 10 symbols',
      () => expectExceptionPassportParser<InvalidMrzInputException>(
        input: [
          '0123456789',
          '0123456789',
        ],
      ),
    );

    test(
      '2-lines input with 40 symbols',
      () => expectExceptionPassportParser<InvalidMrzInputException>(
        input: [
          '0123456789012345678901234567890123456789',
          '0123456789012345678901234567890123456789',
        ],
      ),
    );

    test(
      '2-lines input with 50 symbols',
      () => expectExceptionPassportParser<InvalidMrzInputException>(
        input: [
          '01234567890123456789012345678901234567890123456789',
          '01234567890123456789012345678901234567890123456789',
        ],
      ),
    );

    test(
      '2-lines input with 36 invalid symbols',
      () => expectExceptionPassportParser<InvalidMrzInputException>(
        input: [
          '012345678901234567890123456789!asdfg',
          '012345678901234567890123456789{}>,.?',
        ],
      ),
    );

    test(
      '2-lines input with 44 invalid symbols',
      () => expectExceptionPassportParser<InvalidMrzInputException>(
        input: [
          '01234567890123456789012345678901234567!asdfg',
          '01234567890123456789012345678901234567{}>,.?',
        ],
      ),
    );

    test(
      '3-lines input with 30 invalid symbols',
      () => expectExceptionPassportParser<InvalidMrzInputException>(
        input: [
          '012345678901234567890123!asdfg',
          '012345678901234567890123{}>,.?',
        ],
      ),
    );
  });

  group('TD1 ID-cards', () {
    test(
      'correct input parses',
      () => expectResultIdCard(
        input: [
          'I<SWE59000002<8198703142391<<<',
          '8703145M1701027SWE<<<<<<<<<<<8',
          'SPECIMEN<<SVEN<<<<<<<<<<<<<<<<',
        ],
        expectedOutput: PassportMrzResult(
          documentType: 'I',
          countryCode: 'SWE',
          surnames: 'SPECIMEN',
          givenNames: 'SVEN',
          documentNumber: '59000002',
          nationalityCountryCode: 'SWE',
          birthDate: DateTime(1987, 03, 14),
          sex: Sex.male,
          expiryDate: DateTime(2017, 01, 02),
          personalNumber: '198703142391',
          personalNumber2: '',
        ),
      ),
    );
    test(
      'correct input with long document number (Belgian ID card from PRADO)',
      () => expectResultIdCard(
        input: [
          'IDBEL600001476<9355<<<<<<<<<<<',
          '1301014F2311207UT0130101987390',
          'SPECIMEN<<SPECIMEN<<<<<<<<<<<<',
        ],
        expectedOutput: PassportMrzResult(
          documentType: 'ID',
          countryCode: 'BEL',
          surnames: 'SPECIMEN',
          givenNames: 'SPECIMEN',
          documentNumber: '600001476935',
          nationalityCountryCode: 'UTO',
          birthDate: DateTime(2013),
          sex: Sex.female,
          expiryDate: DateTime(2023, 11, 20),
          personalNumber: '',
          personalNumber2: '13010198739',
        ),
      ),
    );

    test(
      'document number check digit does not match throws $InvalidDocumentNumberException',
      () => expectExceptionIdCardParser<InvalidDocumentNumberException>(
        input: [
          'I<SWE59000002<0198703142391<<<',
          '8703145M1701027SWE<<<<<<<<<<<8',
          'SPECIMEN<<SVEN<<<<<<<<<<<<<<<<',
        ],
      ),
    );

    test(
      'birth date check digit does not match throws $InvalidBirthDateException',
      () => expectExceptionIdCardParser<InvalidBirthDateException>(
        input: [
          'I<SWE59000002<8198703142391<<<',
          '8703140M1701027SWE<<<<<<<<<<<8',
          'SPECIMEN<<SVEN<<<<<<<<<<<<<<<<',
        ],
      ),
    );

    test(
      'expiry date check digit does not match throws $InvalidExpiryDateException',
      () => expectExceptionIdCardParser<InvalidExpiryDateException>(
        input: [
          'I<SWE59000002<8198703142391<<<',
          '8703145M1701020SWE<<<<<<<<<<<8',
          'SPECIMEN<<SVEN<<<<<<<<<<<<<<<<',
        ],
      ),
    );

    test(
      'final check digit does not match throws $InvalidMrzValueException',
      () => expectExceptionIdCardParser<InvalidMrzValueException>(
        input: [
          'I<SWE59000002<8198703142391<<<',
          '8703145M1701027SWE<<<<<<<<<<<0',
          'SPECIMEN<<SVEN<<<<<<<<<<<<<<<<',
        ],
      ),
    );
  });

  group('TD2 passport', () {
    test(
      'correct input parses, long document number',
      () => expectResultTravelDocument(
        input: [
          'P<D<<MUSTERMANN<<ERIKA<<<<<<<<<<<<<<',
          'C01X00T478D<<6408125F2702283<<<<<<<4',
        ],
        expectedOutput: PassportMrzResult(
          documentType: 'P',
          countryCode: 'D',
          surnames: 'MUSTERMANN',
          givenNames: 'ERIKA',
          documentNumber: 'C01X00T47',
          nationalityCountryCode: 'D',
          birthDate: DateTime(1964, 08, 12),
          sex: Sex.female,
          expiryDate: DateTime(2027, 02, 28),
          personalNumber: '',
        ),
      ),
    );

    test(
      'correct input parses, short document number',
      () => expectResultTravelDocument(
        input: [
          'P<D<<MUSTERMANN<<ERIKA<<<<<<<<<<<<<<',
          'C01X00<<<6D<<6408125F2702283<<<<<<<8',
        ],
        expectedOutput: PassportMrzResult(
          documentType: 'P',
          countryCode: 'D',
          surnames: 'MUSTERMANN',
          givenNames: 'ERIKA',
          documentNumber: 'C01X00',
          nationalityCountryCode: 'D',
          birthDate: DateTime(1964, 08, 12),
          sex: Sex.female,
          expiryDate: DateTime(2027, 02, 28),
          personalNumber: '',
        ),
      ),
    );

    test(
      'document number check digit does not match throws $InvalidDocumentNumberException',
      () => expectExceptionTravelDocumentParser<InvalidDocumentNumberException>(
        input: [
          'P<D<<MUSTERMANN<<ERIKA<<<<<<<<<<<<<<',
          'C01X00T470D<<6408125F2702283<<<<<<<4',
        ],
      ),
    );

    test(
      'birth date check digit does not match throws $InvalidBirthDateException',
      () => expectExceptionTravelDocumentParser<InvalidBirthDateException>(
        input: [
          'P<D<<MUSTERMANN<<ERIKA<<<<<<<<<<<<<<',
          'C01X00T478D<<6408120F2702283<<<<<<<4',
        ],
      ),
    );

    test(
      'expiry date check digit does not match rthrows $InvalidExpiryDateException',
      () => expectExceptionTravelDocumentParser<InvalidExpiryDateException>(
        input: [
          'P<D<<MUSTERMANN<<ERIKA<<<<<<<<<<<<<<',
          'C01X00T478D<<6408125F2702280<<<<<<<4',
        ],
      ),
    );

    test(
      'final check digit does not match throws $InvalidMrzValueException',
      () => expectExceptionTravelDocumentParser<InvalidMrzValueException>(
        input: [
          'P<D<<MUSTERMANN<<ERIKA<<<<<<<<<<<<<<',
          'C01X00T478D<<6408125F2702283<<<<<<<0',
        ],
      ),
    );
  });

  group('MRV-B visa', () {
    test(
      'correct input parses',
      () => expectResultTravelDocument(
        input: [
          'VCFINMEIKAELAEINEN<<MATTI<<<<<<<<<<<',
          '0005467<<2RUS7001017M1111019<M901101',
        ],
        expectedOutput: PassportMrzResult(
          documentType: 'VC',
          countryCode: 'FIN',
          surnames: 'MEIKAELAEINEN',
          givenNames: 'MATTI',
          documentNumber: '0005467',
          nationalityCountryCode: 'RUS',
          birthDate: DateTime(1970),
          sex: Sex.male,
          expiryDate: DateTime(2011, 11),
          personalNumber: 'M901101',
        ),
      ),
    );

    test(
      'document number check digit does not match throws $InvalidDocumentNumberException',
      () => expectExceptionTravelDocumentParser<InvalidDocumentNumberException>(
        input: [
          'VCFINMEIKAELAEINEN<<MATTI<<<<<<<<<<<',
          '0005467<<0RUS7001017M1111019<M901101',
        ],
      ),
    );

    test(
      'birth date check digit does not match throws $InvalidBirthDateException',
      () => expectExceptionTravelDocumentParser<InvalidBirthDateException>(
        input: [
          'VCFINMEIKAELAEINEN<<MATTI<<<<<<<<<<<',
          '0005467<<2RUS7001010M1111019<M901101',
        ],
      ),
    );

    test(
      'expiry date check digit does not match throws $InvalidExpiryDateException',
      () => expectExceptionTravelDocumentParser<InvalidExpiryDateException>(
        input: [
          'VCFINMEIKAELAEINEN<<MATTI<<<<<<<<<<<',
          '0005467<<2RUS7001017M1111010<M901101',
        ],
      ),
    );
  });

  group('TD3 passport', () {
    test(
      'correct input parses, long document number',
      () => expectResultPassport(
        input: [
          'P<UTOERIKSSON<<ANNA<MARIA<<<<<<<<<<<<<<<<<<<',
          'L898902C36UTO7408122F1204159ZE184226B<<<<<10',
        ],
        expectedOutput: PassportMrzResult(
          documentType: 'P',
          countryCode: 'UTO',
          surnames: 'ERIKSSON',
          givenNames: 'ANNA MARIA',
          documentNumber: 'L898902C3',
          nationalityCountryCode: 'UTO',
          birthDate: DateTime(1974, 08, 12),
          sex: Sex.female,
          expiryDate: DateTime(2012, 04, 15),
          personalNumber: 'ZE184226B',
        ),
      ),
    );

    test(
      'correct input parses, shorter document number',
      () => expectResultPassport(
        input: [
          'P<AUSMCCABE<<NICOLE<SANDRA<<<<<<<<<<<<<<<<<<',
          'L4041765<4AUS8211169F1305218<<<<<<<<<<<<<<00',
        ],
        expectedOutput: PassportMrzResult(
          documentType: 'P',
          countryCode: 'AUS',
          surnames: 'MCCABE',
          givenNames: 'NICOLE SANDRA',
          documentNumber: 'L4041765',
          nationalityCountryCode: 'AUS',
          birthDate: DateTime(1982, 11, 16),
          sex: Sex.female,
          expiryDate: DateTime(2013, 05, 21),
          personalNumber: '',
        ),
      ),
    );

    test(
      'correct input parses, no optional data and no check digit',
      () => expectResultPassport(
        input: [
          'I<UTOERIKSSON<<ANNA<MARIA<<<<<<<<<<<<<<<<<<<',
          'D231458907UTO7408122F1204159<<<<<<<<<<<<<<<6',
        ],
        expectedOutput: PassportMrzResult(
          documentType: 'I',
          countryCode: 'UTO',
          surnames: 'ERIKSSON',
          givenNames: 'ANNA MARIA',
          documentNumber: 'D23145890',
          nationalityCountryCode: 'UTO',
          birthDate: DateTime(1974, 08, 12),
          sex: Sex.female,
          expiryDate: DateTime(2012, 04, 15),
          personalNumber: '',
        ),
      ),
    );

    test(
      'document number check digit does not match throws $InvalidDocumentNumberException',
      () => expectExceptionPassportParser<InvalidDocumentNumberException>(
        input: [
          'P<UTOERIKSSON<<ANNA<MARIA<<<<<<<<<<<<<<<<<<<',
          'L898902C37UTO7408122F1204159ZE184226B<<<<<10',
        ],
      ),
    );

    test(
      'birth date check digit does not match throws $InvalidBirthDateException',
      () => expectExceptionPassportParser<InvalidBirthDateException>(
        input: [
          'P<UTOERIKSSON<<ANNA<MARIA<<<<<<<<<<<<<<<<<<<',
          'L898902C36UTO7408120F1204159ZE184226B<<<<<10',
        ],
      ),
    );

    test(
      'expiry date check digit does not match throws $InvalidExpiryDateException',
      () => expectExceptionPassportParser<InvalidExpiryDateException>(
        input: [
          'P<UTOERIKSSON<<ANNA<MARIA<<<<<<<<<<<<<<<<<<<',
          'L898902C36UTO7408122F1204150ZE184226B<<<<<10',
        ],
      ),
    );

    test(
      'personal number check digit does not match throws $InvalidOptionalDataException',
      () => expectExceptionPassportParser<InvalidOptionalDataException>(
        input: [
          'P<UTOERIKSSON<<ANNA<MARIA<<<<<<<<<<<<<<<<<<<',
          'L898902C36UTO7408122F1204159ZE184226B<<<<<00',
        ],
      ),
    );

    test(
      'final check digit does not match throws $InvalidMrzValueException',
      () => expectExceptionPassportParser<InvalidMrzValueException>(
        input: [
          'P<UTOERIKSSON<<ANNA<MARIA<<<<<<<<<<<<<<<<<<<',
          'L898902C36UTO7408122F1204159ZE184226B<<<<<19',
        ],
      ),
    );
  });

  group('MRV-A visa', () {
    test(
      'correct input parses',
      () => expectResultPassport(
        input: [
          'VNUSATRAVELER<<HAPPY<<<<<<<<<<<<<<<<<<<<<<<<',
          '12345678<8KOR5001013F1304071B3SE000IL4243934',
        ],
        expectedOutput: PassportMrzResult(
          documentType: 'VN',
          countryCode: 'USA',
          surnames: 'TRAVELER',
          givenNames: 'HAPPY',
          documentNumber: '12345678',
          nationalityCountryCode: 'KOR',
          birthDate: DateTime(1950),
          sex: Sex.female,
          expiryDate: DateTime(2013, 04, 07),
          personalNumber: 'B3SE000IL4243934',
        ),
      ),
    );

    test(
      'document number check digit does not match throws $InvalidDocumentNumberException',
      () => expectExceptionPassportParser<InvalidDocumentNumberException>(
        input: [
          'VNUSATRAVELER<<HAPPY<<<<<<<<<<<<<<<<<<<<<<<<',
          '12345678<0KOR5001013F1304071B3SE000IL4243934',
        ],
      ),
    );

    test(
      'birth date check digit does not match throws $InvalidBirthDateException',
      () => expectExceptionPassportParser<InvalidBirthDateException>(
        input: [
          'VNUSATRAVELER<<HAPPY<<<<<<<<<<<<<<<<<<<<<<<<',
          '12345678<8KOR5001010F1304071B3SE000IL4243934',
        ],
      ),
    );

    test(
      'expiry date check digit does not match throws $InvalidExpiryDateException',
      () => expectExceptionPassportParser<InvalidExpiryDateException>(
        input: [
          'VNUSATRAVELER<<HAPPY<<<<<<<<<<<<<<<<<<<<<<<<',
          '12345678<8KOR5001013F1304070B3SE000IL4243934',
        ],
      ),
    );
  });

  group('French ID', () {
    test(
      'correct input parses',
      () => expectResultTravelDocument(
        input: [
          'IDFRABERTHIER<<<<<<<<<<<<<<<<<<<<<<<',
          '8806923102858CORINNE<<<<<<<6512068F6',
        ],
        expectedOutput: PassportMrzResult(
          documentType: 'ID',
          countryCode: 'FRA',
          surnames: 'BERTHIER',
          givenNames: 'CORINNE',
          documentNumber: '880692310285',
          nationalityCountryCode: 'FRA',
          birthDate: DateTime(1965, 12, 06),
          sex: Sex.female,
          expiryDate: DateTime(1998, 06),
          personalNumber: '',
          personalNumber2: '923',
        ),
      ),
    );

    test(
      'correct input with department and office in first line parses',
      () => expectResultTravelDocument(
        input: [
          'IDFRABERTHIER<<<<<<<<<<<<<<<<<923255',
          '8806923102858CORINNE<<<<<<<6512068F2',
        ],
        expectedOutput: PassportMrzResult(
          documentType: 'ID',
          countryCode: 'FRA',
          surnames: 'BERTHIER',
          givenNames: 'CORINNE',
          documentNumber: '880692310285',
          nationalityCountryCode: 'FRA',
          birthDate: DateTime(1965, 12, 06),
          sex: Sex.female,
          expiryDate: DateTime(1998, 06),
          personalNumber: '923255',
          personalNumber2: '923',
        ),
      ),
    );

    test(
      'correct input with multiple names parses',
      () => expectResultTravelDocument(
        input: [
          'IDFRALOISEAU<<<<<<<<<<<<<<<<<<<<<<<<',
          '970675K002774HERVE<<DJAMEL<7303216M4',
        ],
        expectedOutput: PassportMrzResult(
          documentType: 'ID',
          countryCode: 'FRA',
          surnames: 'LOISEAU',
          givenNames: 'HERVE DJAMEL',
          documentNumber: '970675K00277',
          nationalityCountryCode: 'FRA',
          birthDate: DateTime(1973, 03, 21),
          sex: Sex.male,
          expiryDate: DateTime(2007, 06),
          personalNumber: '',
          personalNumber2: '75K',
        ),
      ),
    );

    test(
      'issued before Jan 2014 valid for 10 years',
      () => expectResultTravelDocument(
        input: [
          'IDFRABERTHIER<<<<<<<<<<<<<<<<<<<<<<<',
          '8806923102858CORINNE<<<<<<<6512068F6',
        ],
        expectedOutput: PassportMrzResult(
          documentType: 'ID',
          countryCode: 'FRA',
          surnames: 'BERTHIER',
          givenNames: 'CORINNE',
          documentNumber: '880692310285',
          nationalityCountryCode: 'FRA',
          birthDate: DateTime(1965, 12, 06),
          sex: Sex.female,
          expiryDate: DateTime(1998, 06),
          personalNumber: '',
          personalNumber2: '923',
        ),
      ),
    );

    test(
      'issued after Jan 2014 for adult valid for 15 years',
      () => expectResultTravelDocument(
        input: [
          'IDFRABERTHIER<<<<<<<<<<<<<<<<<<<<<<<',
          '1506923102850CORINNE<<<<<<<6512068F2',
        ],
        expectedOutput: PassportMrzResult(
          documentType: 'ID',
          countryCode: 'FRA',
          surnames: 'BERTHIER',
          givenNames: 'CORINNE',
          documentNumber: '150692310285',
          nationalityCountryCode: 'FRA',
          birthDate: DateTime(1965, 12, 06),
          sex: Sex.female,
          expiryDate: DateTime(2030, 06),
          personalNumber: '',
          personalNumber2: '923',
        ),
      ),
    );

    test(
      'issued after Jan 2014 for minor valid for 10 years',
      () => expectResultTravelDocument(
        input: [
          'IDFRABERTHIER<<<<<<<<<<<<<<<<<<<<<<<',
          '1506923102850CORINNE<<<<<<<0012061F6',
        ],
        expectedOutput: PassportMrzResult(
          documentType: 'ID',
          countryCode: 'FRA',
          surnames: 'BERTHIER',
          givenNames: 'CORINNE',
          documentNumber: '150692310285',
          nationalityCountryCode: 'FRA',
          birthDate: DateTime(2000, 12, 06),
          sex: Sex.female,
          expiryDate: DateTime(2025, 06),
          personalNumber: '',
          personalNumber2: '923',
        ),
      ),
    );

    test(
      'document number check digit does not match throws $InvalidDocumentNumberException',
      () => expectExceptionTravelDocumentParser<InvalidDocumentNumberException>(
        input: [
          'IDFRABERTHIER<<<<<<<<<<<<<<<<<<<<<<<',
          '8806923102850CORINNE<<<<<<<6512068F6',
        ],
      ),
    );

    test(
      'birth date check digit does not match throws $InvalidBirthDateException',
      () => expectExceptionTravelDocumentParser<InvalidBirthDateException>(
        input: [
          'IDFRABERTHIER<<<<<<<<<<<<<<<<<<<<<<<',
          '8806923102858CORINNE<<<<<<<6512060F6',
        ],
      ),
    );

    test(
      'final check digit does not match throws $InvalidMrzValueException',
      () => expectExceptionTravelDocumentParser<InvalidMrzValueException>(
        input: [
          'IDFRABERTHIER<<<<<<<<<<<<<<<<<<<<<<<',
          '8806923102858CORINNE<<<<<<<6512068F0',
        ],
      ),
    );
  });

  group('tryParse', () {
    test(
      'invalid input returns null',
      () => expect(PassportMrzParser().tryParse(null), null),
    );

    test(
      'correct input parses',
      () => expect(
        PassportMrzParser().tryParse([
          'VNUSATRAVELER<<HAPPY<<<<<<<<<<<<<<<<<<<<<<<<',
          '12345678<8KOR5001013F1304071B3SE000IL4243934',
        ]),
        PassportMrzResult(
          documentType: 'VN',
          countryCode: 'USA',
          surnames: 'TRAVELER',
          givenNames: 'HAPPY',
          documentNumber: '12345678',
          nationalityCountryCode: 'KOR',
          birthDate: DateTime(1950),
          sex: Sex.female,
          expiryDate: DateTime(2013, 04, 07),
          personalNumber: 'B3SE000IL4243934',
        ),
      ),
    );
  });

  group('a document number that does not match its check digit', () {
    // No character of the document number is swapped to make the check digit
    // fit. The parser used to swap every O for a 0, or every 0 for an O, until
    // it did. That uses the check digit up: a number misread somewhere else
    // can then come out as another number that passes every check.
    //
    // The ICAO specimen, L898902C3, and the same passport with the made-up
    // number LO98902C3, which has the letter O.
    const names = 'P<UTOERIKSSON<<ANNA<MARIA<<<<<<<<<<<<<<<<<<<';

    void expectRefused(String secondLine) {
      final input = [names, secondLine];
      expect(
        () => PassportMrzParser().parse(input),
        throwsA(isA<InvalidDocumentNumberException>()),
      );
      expect(PassportMrzParser().tryParse(input), isNull);
    }

    test(
      'a number with the letter O is returned as read when its check digit fits',
      () => expectResultPassport(
        input: [names, 'LO98902C34UTO7408122F1204159ZE184226B<<<<<14'],
        expectedOutput: PassportMrzResult(
          documentType: 'P',
          countryCode: 'UTO',
          surnames: 'ERIKSSON',
          givenNames: 'ANNA MARIA',
          documentNumber: 'LO98902C3',
          nationalityCountryCode: 'UTO',
          birthDate: DateTime(1974, 08, 12),
          sex: Sex.female,
          expiryDate: DateTime(2012, 04, 15),
          personalNumber: 'ZE184226B',
        ),
      ),
    );

    test('a 0 read where an O is printed is refused, not swapped', () {
      expectRefused('L098902C34UTO7408122F1204159ZE184226B<<<<<14');
    });

    test('an O read where a 0 is printed is refused, not swapped', () {
      expectRefused('L8989O2C36UTO7408122F1204159ZE184226B<<<<<10');
    });

    test('a misread of another character does not come out as another number',
        () {
      // The second 8 read as a 6. Swapping the 0 for an O made the check digit
      // and the composite check digit fit again, so this used to parse as
      // L8969O2C3: a number that is not on the document.
      expectRefused('L896902C36UTO7408122F1204159ZE184226B<<<<<10');
    });

    test('a wrong check digit is refused', () {
      expectRefused('L898902C37UTO7408122F1204159ZE184226B<<<<<10');
    });
  });

  group('the number of a Dutch passport or identity card', () {
    // The Netherlands does not use the letter O in these numbers, so an O read
    // in one is a 0. That is known from the format of the document and does
    // not look at the check digit, which still rejects every other misread.
    //
    // Made-up documents with the number NX0B815K7, that expire on 2 August
    // 2028.
    const number = 'NX0B815K7';
    const passportNames = 'P<NLDJANSSEN<<ROOS<<<<<<<<<<<<<<<<<<<<<<<<<<';
    const passportData = 'NX0B815K74NLD6503101F2808026<<<<<<<<<<<<<<<6';
    const cardData = '6503101F2808026NLD<<<<<<<<<<<6';
    const cardNames = 'JANSSEN<<ROOS<<<<<<<<<<<<<<<<<';

    List<String> passport({String data = passportData}) =>
        [passportNames, data];
    List<String> card({
      String first = 'I<NLDNX0B815K74<<<<<<<<<<<<<<<',
      String data = cardData,
    }) =>
        [first, data, cardNames];

    test('is returned as printed', () {
      expect(PassportMrzParser().parse(passport()).documentNumber, number);
      expect(IdCardMrzParser().parse(card()).documentNumber, number);
    });

    test('an O read in the number of a passport is a 0', () {
      final result = PassportMrzParser().parse(
        passport(data: 'NXOB815K74NLD6503101F2808026<<<<<<<<<<<<<<<6'),
      );

      expect(result.documentNumber, number);
      // The O's of the name are no part of the number.
      expect(result.givenNames, 'ROOS');
    });

    test('an O read in the number of an identity card is a 0', () {
      final result = IdCardMrzParser().parse(
        card(first: 'I<NLDNXOB815K74<<<<<<<<<<<<<<<'),
      );

      expect(result.documentNumber, number);
      expect(result.givenNames, 'ROOS');
    });

    test('every O read in the number is a 0', () {
      // NX0B81502, with both of its zeros read as an O.
      expect(
        PassportMrzParser()
            .parse(
              passport(data: 'NXOB815O29NLD6503101F2808026<<<<<<<<<<<<<<<6'),
            )
            .documentNumber,
        'NX0B81502',
      );
      expect(
        IdCardMrzParser()
            .parse(card(first: 'I<NLDNXOB815O29<<<<<<<<<<<<<<<'))
            .documentNumber,
        'NX0B81502',
      );
    });

    test('another misread is refused, with or without an O read for a 0', () {
      for (final data in [
        // The 8 read as a B.
        'NX0BB15K74NLD6503101F2808026<<<<<<<<<<<<<<<6',
        'NXOBB15K74NLD6503101F2808026<<<<<<<<<<<<<<<6',
        // The check digit read as a 5.
        'NXOB815K75NLD6503101F2808026<<<<<<<<<<<<<<<6',
      ]) {
        expect(
          () => PassportMrzParser().parse(passport(data: data)),
          throwsA(isA<InvalidDocumentNumberException>()),
          reason: data,
        );
      }
      expect(
        () => IdCardMrzParser().parse(
          card(first: 'I<NLDNXOBB15K74<<<<<<<<<<<<<<<'),
        ),
        throwsA(isA<InvalidDocumentNumberException>()),
      );
    });

    group('that has no 0 either', () {
      // Since 1 December 2019 the Netherlands leaves the 0 out as well. These
      // documents are valid for ten years at most, so one that expires on or
      // after 1 December 2029 has no 0, and an O read in it is some other
      // character.
      test('keeps the O it was read with, which the check digit refuses', () {
        // Expires on 1 December 2029.
        expect(
          () => PassportMrzParser().parse(
            passport(data: 'NXOB815K74NLD6503101F2912017<<<<<<<<<<<<<<<8'),
          ),
          throwsA(isA<InvalidDocumentNumberException>()),
        );
        expect(
          () => IdCardMrzParser().parse(
            card(
              first: 'I<NLDNXOB815K74<<<<<<<<<<<<<<<',
              data: '6503101F2912017NLD<<<<<<<<<<<8',
            ),
          ),
          throwsA(isA<InvalidDocumentNumberException>()),
        );
      });

      test('is returned as printed', () {
        expect(
          PassportMrzParser()
              .parse(
                passport(data: 'NX0B815K74NLD6503101F2912017<<<<<<<<<<<<<<<8'),
              )
              .documentNumber,
          number,
        );
        expect(
          IdCardMrzParser()
              .parse(card(data: '6503101F2912017NLD<<<<<<<<<<<8'))
              .documentNumber,
          number,
        );
      });

      test('does not count for a document that expires a day earlier', () {
        // Expires on 30 November 2029, so issued before the 0 was left out.
        expect(
          PassportMrzParser()
              .parse(
                passport(data: 'NXOB815K74NLD6503101F2911308<<<<<<<<<<<<<<<6'),
              )
              .documentNumber,
          number,
        );
        expect(
          IdCardMrzParser()
              .parse(
                card(
                  first: 'I<NLDNXOB815K74<<<<<<<<<<<<<<<',
                  data: '6503101F2911308NLD<<<<<<<<<<<6',
                ),
              )
              .documentNumber,
          number,
        );
      });
    });

    test('a residence permit the Netherlands issued keeps its O', () {
      // Issued by the Netherlands to someone who is not a national. Its number
      // may have an O: NXOB815K7.
      expect(
        IdCardMrzParser().parse([
          'I<NLDNXOB815K78<<<<<<<<<<<<<<<',
          '6503101F2808026UTO<<<<<<<<<<<8',
          'ERIKSSON<<ANNA<MARIA<<<<<<<<<<',
        ]).documentNumber,
        'NXOB815K7',
      );
    });

    test('an identity card of another state keeps its O', () {
      // A passport of another state is in the group above.
      expect(
        IdCardMrzParser().parse([
          'I<UTODO31458903<<<<<<<<<<<<<<<',
          '7408122F1204159UTO<<<<<<<<<<<4',
          'ERIKSSON<<ANNA<MARIA<<<<<<<<<<',
        ]).documentNumber,
        'DO3145890',
      );
    });
  });
}

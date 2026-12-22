## [Unreleased]

* **Breaking:** the passport (TD3) parser no longer swaps `O` and `0` in a
  document number that does not match its check digit; it throws
  `InvalidDocumentNumberException`, like the other parsers. The swap used the
  check digit up: a number with another character misread could come out as a
  different number that passed every check. A caller that reads the MRZ with
  OCR should read it again instead
* The passport (TD3) and identity card (TD1) parsers read an `O` in the
  document number of a Dutch passport or identity card as a `0`, when the
  document expires before 1 December 2029. The Netherlands does not use the
  letter O in those numbers, and since 1 December 2019 not the digit 0 either.
  A document is valid for ten years at most, so one that expires later has
  neither: it keeps the `O` it was read with, for the check digit to refuse.
  The rule goes by the issuing state and the nationality, both `NLD`, and by
  the expiry date, and not by the check digit of the number, which still
  rejects the result. A Dutch residence permit and a document of another state
  keep their `O`

## [2.0.1]

* Implements new ICAO9303 part 5 long document numbers for TD1 (by @nicoinn)
* Support Dart 3, while maintaining backward compatibility with Dart 2 (by @tomasaquiles-ca)

## [2.0.0]

* Support null-safety

## [1.2.0]

* French Id format support

## [1.1.0]

Improvements:

* Make `MRZParser.parse()` throw meaningful instances of `MRZException`
* Support documents with document number shorted than 9 characters
  ([#2](https://github.com/olexale/mrz_parser/issues/2))

New features:

* Provide `MRZParser.tryParse()` method which returns `null` if parsing
  was unsuccessful

## [1.0.0] - First release

First release with following formats:
* TD1
* TD2
* TD3
* MRV-A
* MRV-B

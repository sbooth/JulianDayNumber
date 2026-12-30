# JulianDayNumber

[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fsbooth%2FJulianDayNumber%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/sbooth/JulianDayNumber)
[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fsbooth%2FJulianDayNumber%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/sbooth/JulianDayNumber)

Julian day number and Julian date calculations supporting the following calendars:

| Calendar | Epoch ¹ | Era |
| --- | --- | --- |
| [Armenian](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/armeniancalendar) | 0552-07-11 CE | Armenian |
| [Babylonian](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/babyloniancalendar) | 0311-04-03 BCE | Seleucid |
| [Baháʼí](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/bahaicalendar) | 1844-03-21 CE | Baháʼí |
| [Coptic](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/copticcalendar) | 0284-08-29 CE | Diocletian |
| [Egyptian](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/egyptiancalendar) | 0747-02-26 BCE | Nabonassar |
| [Ethiopian](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/ethiopiancalendar) | 0008-08-29 CE | Incarnation |
| [French Republican](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/frenchrepublicancalendar) | 1792-09-22 CE | Republican |
| [Gregorian](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/gregoriancalendar) | 0001-01-03 CE | CE |
| [Hebrew](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/hebrewcalendar) | 3761-10-07 BCE | AM |
| [Islamic](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/islamiccalendar) | 0622-07-16 CE | AH |
| [ISO](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/isocalendar) | |
| [Julian](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/juliancalendar) | 0001-01-01 CE | CE |
| [Julian/Gregorian](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/juliangregoriancalendar) | 0001-01-01 CE | CE |
| [Khwarizmian](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/khwarizmiancalendar) | 0632-06-21 CE | Yazdegerd |
| [Macedonian](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/macedoniancalendar) | 0312-09-01 BCE | Alexander |
| [Maya Calendar Round](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/mayacalendarround) | | |
| [Maya Long Count](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/mayalongcountcalendar) | 3114-09-06 BCE | |
| [Persian](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/persiancalendar) | 0632-06-16 CE | Yazdegerd |
| [Revised Julian](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/revisedjuliancalendar) | 0001-01-03 CE | CE |
| [Śaka](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/sakacalendar) | 0079-03-24 CE | Śaka |
| [Solar Hijri](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/solarhijricalendar) | 0622-03-19 CE | AP |
| [Syrian](https://swiftpackageindex.com/sbooth/juliandaynumber/main/documentation/juliandaynumber/syriancalendar) | 0312-10-01 BCE | Alexander |

¹ Epoch in Julian calendar

The Julian day number interconverting algorithms use integer math to avoid rounding errors and the implementations have been round-trip tested for all valid Julian day numbers in the years -999,999 to +999,999.

## Installation

### Swift Package Manager

Add a package dependency to https://github.com/sbooth/JulianDayNumber in Xcode.

### Manual or Custom Build

1. Clone the [JulianDayNumber](https://github.com/sbooth/JulianDayNumber) repository.
2. `swift build`.

## Examples

1. Calculate the Julian date for the total solar eclipse on 1919-05-29.

```swift
let jd = JulianGregorianCalendar.julianDateFrom(year: 1919, month: 5, day: 29)
// 2422107.5
```

> [!NOTE]
> The Julian/Gregorian calendar is a hybrid calendar commonly used in astronomy. It uses the Julian calendar for dates on or before October 4, 1582 and the Gregorian calendar for dates on or after October 15, 1582.

2. Convert the Julian date 2422107.5 to a `Date` instance.

```swift
let d = Date(julianDate: 2422107.5)
// Foundation.Date	1919-05-29 00:00:00 UTC
```

3. Convert the Gregorian calendar date 2013-10-31 to a date in the Julian calendar.

```swift
let julianYMD = GregorianCalendar.convert(year: 2013, month: 10, day:31, to: JulianCalendar.self)
// (year: 2013, month: 10, day: 18)
```

## Documentation

The [latest documentation](https://swiftpackageindex.com/sbooth/JulianDayNumber/main/documentation/juliandaynumber) is hosted by [Swift Package Index](https://swiftpackageindex.com).

All public classes, structs, and functions should be documented. If you notice a documentation shortcoming please [open a new issue](https://github.com/sbooth/JulianDayNumber/issues/new/choose).

## Limits

The following table summarizes the arithmetic limits for Julian day number calculations on platforms where `Int` is 64 bits.

| Calendar | Minimum JDN | Maximum JDN |
| --- | --- | --- |
| Armenian | `Int.min` | `Int.max` |
| Babylonian | `Int.min` | `Int.max` |
| Baháʼí | `Int.min` | `Int.max` |
| Coptic | `Int.min` | `Int.max` |
| Egyptian | `Int.min` | `Int.max` |
| Ethiopian | `Int.min` | `Int.max` |
| French Republican | `Int.min` | `Int.max` |
| Gregorian | `Int.min` | `Int.max` |
| Hebrew | `Int.min` | `Int.max` |
| Islamic | `Int.min` | `Int.max` |
| ISO | `Int.min` | `Int.max` |
| Julian | `Int.min` | `Int.max` |
| Julian/Gregorian | `Int.min` | `Int.max` |
| Khwarizmian | `Int.min` | `Int.max` |
| Macedonian | `Int.min` | `Int.max` |
| Maya Long Count | `Int.min` | `Int.max` |
| Persian | `Int.min` | `Int.max` |
| Revised Julian | `Int.min` | `Int.max` |
| Śaka | `Int.min` | `Int.max` |
| Solar Hijri | `Int.min` | `Int.max` |
| Syrian | `Int.min` | `Int.max` |

## License

JulianDayNumber is released under the [MIT License](https://github.com/sbooth/JulianDayNumber/blob/main/LICENSE.txt).

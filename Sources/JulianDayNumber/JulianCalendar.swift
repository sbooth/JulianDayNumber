//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

/// The Julian calendar is a solar calendar with 365 days in the year plus an additional leap day every fourth year.
///
/// The year consists of twelve months. The second month contains an additional day in leap years.
///
/// | Month | Name | Days |
/// | ---: | --- | --- |
/// | 1 | January | 31 |
/// | 2 | February | 28 (29 in leap years) |
/// | 3 | March | 31 |
/// | 4 | April | 30 |
/// | 5 | May | 31 |
/// | 6 | June | 30 |
/// | 7 | July | 31 |
/// | 8 | August | 31 |
/// | 9 | September | 30 |
/// | 10 | October | 31 |
/// | 11 | November | 30 |
/// | 12 | December | 31 |
///
/// The Julian calendar took effect on January 1, 45 BCE.
///
/// The Julian calendar epoch in the Julian calendar is January 1, 1 CE.
///
/// - seealso: [Julian calendar](https://en.wikipedia.org/wiki/Julian_calendar)
public struct JulianCalendar: YearMonthDayCalendar {
	/// The Julian day number of the epoch of the Julian calendar.
	///
	/// This JDN corresponds to January 1, 1 CE in the Julian calendar.
	public static let epoch: JulianDayNumber = 1721424

	/// The earliest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.min`.
	public static let earliestDate: DateType = date(fromJulianDayNumber: .min)

	/// The latest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.max`.
	public static let latestDate: DateType = date(fromJulianDayNumber: .max)

	/// The leap year cycle of the Julian calendar is 3 common years of 365 days and 1 leap year of 366 days.
	static let leapYearCycle = (years: 4, days: 1461)

	/// The era arithmetic for the Julian calendar.
	///
	/// Era 0 begins on March 1, 1 BCE in the Julian calendar, which is JDN 1721118 = 1178 × 1461 + 60.
	@inline(__always)
	private static var era: EraArithmetic {
		EraArithmetic(years: leapYearCycle.years, days: leapYearCycle.days, zeroBlock: 1178, zeroDayOfBlock: 60)
	}

	public static func julianDayNumber(from date: DateType) -> JulianDayNumber {
		let (e, yoe, m) = era.eraFrom(year: date.year, month: date.month)
		let doe = yoe * 365 + (153 * m + 2) / 5
		return era.julianDayNumberFrom(era: e, dayOfEra: doe, day: date.day)
	}

	public static func date(fromJulianDayNumber J: JulianDayNumber) -> DateType {
		let (e, doe) = era.eraFrom(julianDayNumber: J)
		let yoe = (doe - doe / 1460) / 365
		let doy = doe - 365 * yoe
		return era.dateFrom(era: e, yearOfEra: yoe, dayOfYear: doy)
	}

	/// The Julian day number when the Julian calendar took effect.
	///
	/// This JDN corresponds to January 1, 45 BCE in the Julian calendar.
	///
	/// - note: This date is computed using the regular four-year leap year rule. Because leap years were
	/// observed irregularly following Caesar's reform, the day the Romans called January 1, 45 BCE may differ slightly.
	///
	/// - seealso: ``stabilizationJulianDayNumber``
	public static let effectiveJulianDayNumber: JulianDayNumber = 1704987

	/// The Julian day number from which the Julian calendar's four-year leap year rule matches the dates used in Rome.
	///
	/// This JDN corresponds to March 1, 4 CE in the Julian calendar.
	///
	/// Following Caesar's reform leap days were mistakenly inserted every third year. Augustus corrected the error
	/// by omitting leap days for a period, after which they were observed every fourth year. The details of the
	/// correction are uncertain; this value assumes 4 CE was the last year in which a leap day was omitted.
	///
	/// Earlier dates follow the regular four-year rule and may not match the dates actually used in Rome.
	public static let stabilizationJulianDayNumber: JulianDayNumber = 1722579

	/// The number of months in one year.
	public static let numberOfMonthsInYear = 12

	/// The number of days in each month indexed from `0` (January) to `11` (December).
	static let monthLengths = [ 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 ]

	/// Returns `true` if the specified Julian day number occurred before the Julian calendar took effect.
	///
	/// The Julian calendar took effect on JDN 1704987.
	///
	/// - note: Dates on or after JDN 1704987 but before ``stabilizationJulianDayNumber`` are not considered proleptic,
	/// although they may not match the dates actually used in Rome.
	///
	/// - parameter julianDayNumber: A Julian day number.
	///
	/// - returns: `true` if the specified specified Julian day number occurred before the Julian calendar took effect.
	public static func isProleptic(julianDayNumber: JulianDayNumber) -> Bool {
		julianDayNumber < effectiveJulianDayNumber
	}

	/// Returns `true` if the specified year is a leap year in the Julian calendar.
	///
	/// A Julian year is a leap (bissextile) year if its numerical designation is divisible by 4.
	///
	/// - parameter Y: A year number.
	///
	/// - returns: `true` if the specified year is a leap year in the Julian calendar.
	public static func isLeapYear(_ Y: Year) -> Bool {
		Y % 4 == 0
	}

	public static func numberOfMonths(inYear Y: Year) -> Int {
		numberOfMonthsInYear
	}

	public static func numberOfDays(inYear Y: Year) -> Int {
		isLeapYear(Y) ? 366 : 365
	}

	public static func numberOfDaysIn(month M: Month, year Y: Year) -> Int {
		guard M > 0, M <= numberOfMonthsInYear else {
			return 0
		}

		if M == 2 {
			return isLeapYear(Y) ? 29 : 28
		} else {
			return monthLengths[M - 1]
		}
	}
}

extension JulianCalendar {
	/// A day of the week number from `1` (Sunday) to `7` (Saturday).
	public typealias DayOfWeek = Int

	/// Returns the day of the week for the specified Julian day number in the Julian calendar.
	///
	/// - parameter J: A Julian day number.
	///
	/// - returns: The day of the week for the specified Julian day number.
	public static func dayOfWeek(forJulianDayNumber J: JulianDayNumber) -> DayOfWeek {
		DayOfWeek(1 + ((J % 7) + 8) % 7)
	}

	/// Returns the month and day of Easter in the specified year in the Julian calendar.
	///
	/// - parameter Y: A year number.
	///
	/// - returns: The month and day of Easter in the specified year.
	public static func easter(year Y: Year) -> (month: Month, day: Day) {
		// Algorithm from the Explanatory Supplement to the Astronomical Almanac, 3rd edition, S.E Urban and P.K. Seidelmann eds., (Mill Valley, CA: University Science Books), Chapter 15, pp. 585-624.
		// The dates of Easter repeat every 532 years
		let Y = Y.flooredRemainder(dividingBy: 532)
		let a = 22 + ((225 - 11 * (Y % 19)) % 30)
		let g = a + ((56 + 6 * Y - Y / 4 - a) % 7)
		let M = 3 + g / 32
		let D = 1 + ((g - 1) % 31)
		return (M, D)
	}
}

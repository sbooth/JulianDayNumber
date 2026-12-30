//
// SPDX-FileCopyrightText: 2026 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

/// The Revised Julian calendar, also known as the Milanković calendar, is a solar calendar with 365 days in the year
/// plus an additional leap day in 218 of every 900 years.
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
/// The Revised Julian calendar was proposed by Milutin Milanković in 1923 and is used by several Orthodox churches,
/// which adopted it at different times.
///
/// Dates from March 1, 1600 to February 28, 2800 are the same as in the Gregorian calendar.
///
/// - Note: Most churches using the Revised Julian calendar determine the date of Easter using the Julian calendar.
///
/// The Revised Julian calendar epoch in the Julian calendar is January 3, 1 CE.
///
/// - SeeAlso: [Revised Julian calendar](https://en.wikipedia.org/wiki/Revised_Julian_calendar)
public struct RevisedJulianCalendar: YearMonthDayCalendar {
	/// The Julian day number of the epoch of the Revised Julian calendar.
	///
	/// This JDN corresponds to January 3, 1 CE in the Julian calendar.
	public static let epoch: JulianDayNumber = 1721426

	/// The earliest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.min`.
	public static let earliestDate: DateType = date(fromJulianDayNumber: .min)

	/// The latest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.max`.
	public static let latestDate: DateType = date(fromJulianDayNumber: .max)

	/// The leap year cycle of the Revised Julian calendar is 682 common years of 365 days and 218 leap years of 366
	/// days.
	static let leapYearCycle = (years: 900, days: 328718)

	/// The era arithmetic for the Revised Julian calendar.
	///
	/// Era 0 begins on March 1, 1 BCE in the Revised Julian calendar, which is JDN 1721120 = 5 × 328718 + 77530.
	private static let era = EraArithmetic(years: leapYearCycle.years, days: leapYearCycle.days, zeroBlock: 5, zeroDayOfBlock: 77530)

	/// Returns the number of days in an era preceding the specified year of the era.
	///
	/// - Parameter yoe: A year of an era in the closed interval `[0, 900]`.
	///
	/// - Returns: The number of days in the era preceding the year.
	private static func daysPreceding(yearOfEra yoe: Int) -> Int {
		// The last two terms are the leap days in the centurial years 200 and 600
		yoe * 365 + yoe / 4 - yoe / 100 + (yoe + 700) / 900 + (yoe + 300) / 900
	}

	public static func julianDayNumber(from date: DateType) -> JulianDayNumber {
		let (e, yoe, m) = era.eraFrom(year: date.year, month: date.month)
		let doe = daysPreceding(yearOfEra: yoe) + (153 * m + 2) / 5
		return era.julianDayNumberFrom(era: e, dayOfEra: doe, day: date.day)
	}

	public static func date(fromJulianDayNumber J: JulianDayNumber) -> DateType {
		let (e, doe) = era.eraFrom(julianDayNumber: J)
		// An era has fewer than 365 leap days so this estimate is at most one year too large
		var yoe = doe / 365
		if daysPreceding(yearOfEra: yoe) > doe {
			yoe -= 1
		}
		return era.dateFrom(era: e, yearOfEra: yoe, dayOfYear: doe - daysPreceding(yearOfEra: yoe))
	}

	/// The number of months in one year.
	public static let numberOfMonthsInYear = JulianCalendar.numberOfMonthsInYear

	/// Returns `true` if the specified year is a leap year in the Revised Julian calendar.
	///
	/// A Revised Julian year is a leap (bissextile) year if its numerical designation is divisible by 4
	/// excluding centurial years that do not leave a remainder of 200 or 600 when divided by 900.
	///
	/// - Parameter Y: A year number.
	///
	/// - Returns: `true` if the specified year is a leap year in the Revised Julian calendar.
	public static func isLeapYear(_ Y: Year) -> Bool {
		if Y % 100 == 0 {
			let remainder = Y.flooredRemainder(dividingBy: leapYearCycle.years)
			return remainder == 200 || remainder == 600
		}
		return Y % 4 == 0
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
			return JulianCalendar.monthLengths[M - 1]
		}
	}
}

extension RevisedJulianCalendar {
	/// A day of the week number from `1` (Sunday) to `7` (Saturday).
	public typealias DayOfWeek = JulianCalendar.DayOfWeek

	/// Returns the day of the week for the specified Julian day number in the Revised Julian calendar.
	///
	/// - Parameter J: A Julian day number.
	///
	/// - Returns: The day of the week for the specified Julian day number.
	public static func dayOfWeek(forJulianDayNumber J: JulianDayNumber) -> DayOfWeek {
		JulianCalendar.dayOfWeek(forJulianDayNumber: J)
	}
}

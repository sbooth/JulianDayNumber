//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

/// The Gregorian calendar is a solar calendar with 365 days in the year plus an additional leap day in certain years.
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
/// The months and length of months in the Gregorian calendar are the same as for the Julian calendar.
/// The only difference is that the Gregorian reform omitted a leap day in three centurial years every 400 years.
///
/// The Gregorian calendar took effect on October 15, 1582. Julian Thursday, October 4 was followed by Gregorian Friday,
/// October 15.
///
/// The Gregorian calendar epoch in the Julian calendar is January 3, 1 CE.
///
/// - Note: The actual adoption date of the Gregorian calendar varies by country.
///
/// - SeeAlso: [Gregorian calendar](https://en.wikipedia.org/wiki/Gregorian_calendar)
public struct GregorianCalendar: YearMonthDayCalendar {
	/// The Julian day number of the epoch of the Gregorian calendar.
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

	/// The recurrence (solar) cycle of the Gregorian calendar is 303 common years of 365 days and 97 leap years of 366
	/// days.
	///
	/// This is also the leap year cycle because 146097 days is a whole number of weeks.
	static let recurrenceCycle = (years: 400, days: 146097)

	/// The era arithmetic for the Gregorian calendar.
	///
	/// Era 0 begins on March 1, 1 BCE in the Gregorian calendar, which is JDN 1721120 = 11 × 146097 + 114053.
	private static let era = EraArithmetic(years: recurrenceCycle.years, days: recurrenceCycle.days, zeroBlock: 11, zeroDayOfBlock: 114053)

	public static func julianDayNumber(from date: DateType) -> JulianDayNumber {
		let (e, yoe, m) = era.eraFrom(year: date.year, month: date.month)
		let doe = yoe * 365 + yoe / 4 - yoe / 100 + (153 * m + 2) / 5
		return era.julianDayNumberFrom(era: e, dayOfEra: doe, day: date.day)
	}

	public static func date(fromJulianDayNumber J: JulianDayNumber) -> DateType {
		let (e, doe) = era.eraFrom(julianDayNumber: J)
		let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
		let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
		return era.dateFrom(era: e, yearOfEra: yoe, dayOfYear: doy)
	}

	/// The Julian day number when the Gregorian calendar took effect.
	///
	/// This JDN corresponds to October 15, 1582 in the Gregorian calendar.
	public static let effectiveJulianDayNumber: JulianDayNumber = 2299161

	/// The number of months in one year.
	public static let numberOfMonthsInYear = JulianCalendar.numberOfMonthsInYear

	/// Returns `true` if the specified Julian day number occurred before the Gregorian calendar took effect.
	///
	/// The Gregorian calendar took effect on JDN 2299161.
	///
	/// - Parameter julianDayNumber: A Julian day number.
	///
	/// - Returns: `true` if the specified Julian day number occurred before the Gregorian calendar took effect.
	public static func isProleptic(julianDayNumber: JulianDayNumber) -> Bool {
		julianDayNumber < effectiveJulianDayNumber
	}

	/// Returns `true` if the specified year is a leap year in the Gregorian calendar.
	///
	/// A Gregorian year is a leap (bissextile) year if its numerical designation is divisible by 4
	/// excluding centurial years *not* divisible by 400.
	///
	/// - Parameter Y: A year number.
	///
	/// - Returns: `true` if the specified year is a leap year in the Gregorian calendar.
	public static func isLeapYear(_ Y: Year) -> Bool {
		Y % 100 == 0 ? Y % 400 == 0 : Y % 4 == 0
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

extension GregorianCalendar {
	/// A day of the week number from `1` (Sunday) to `7` (Saturday).
	public typealias DayOfWeek = JulianCalendar.DayOfWeek

	/// Returns the day of the week for the specified Julian day number in the Gregorian calendar.
	///
	/// - Parameter J: A Julian day number.
	///
	/// - Returns: The day of the week for the specified Julian day number.
	public static func dayOfWeek(forJulianDayNumber J: JulianDayNumber) -> DayOfWeek {
		JulianCalendar.dayOfWeek(forJulianDayNumber: J)
	}

	/// Returns the day of the week for the specified year, month, and day in the Gregorian calendar.
	///
	/// - Important: The date is not validated. Out-of-range months and days are carried over.
	///
	/// - Parameter Y: A year number.
	/// - Parameter M: A month number.
	/// - Parameter D: A day number.
	///
	/// - Returns: The day of the week for the specified year, month, and day.
	public static func dayOfWeekFrom(year Y: Year, month M: Month, day D: Day) -> DayOfWeek {
		var (Y, M) = normalizedYearAndMonth(year: Y, month: M, monthsPerYear: numberOfMonthsInYear)

		// Richards' algorithm is only valid for positive years.
		if Y < 1 {
			Y += (-Y / recurrenceCycle.years + 1) * recurrenceCycle.years
		}

		let a = (9 + M) % 12
		let b = Y - a / 10
		return 1 + (2 + D + (13 * a + 2) / 5 + b + b / 4 - b / 100 + b / 400).flooredRemainder(dividingBy: 7)
	}

	/// Returns the month and day of Easter in the specified year in the Gregorian calendar.
	///
	/// - Parameter Y: A year number.
	///
	/// - Returns: The month and day of Easter in the specified year.
	public static func easter(year Y: Year) -> (month: Month, day: Day) {
		// Algorithm from the Explanatory Supplement to the Astronomical Almanac, 3rd edition, S.E Urban and P.K. Seidelmann eds., (Mill Valley, CA: University Science Books), Chapter 15, pp. 585-624.
		// The dates of Easter repeat every 5,700,000 years
		let Y = Y.flooredRemainder(dividingBy: 5_700_000)
		let a = Y / 100
		let b = a - a / 4
		let c = (Y % 19)
		let e = ((15 + 19 * c + b - (a - (a + 8) / 25 + 1) / 3) % 30)
		let f = e - (c + 11 * e) / 319
		let g = 22 + f + (4 - Y - Y / 4 + b - f).flooredRemainder(dividingBy: 7)
		let M = 3 + g / 32
		let D = 1 + ((g - 1) % 31)
		return (M, D)
	}
}

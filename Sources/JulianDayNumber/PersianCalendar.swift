//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

/// The Persian calendar is a solar calendar with 365 days in the year.
///
/// The year consists of twelve months having 30 days each. The eighth month is followed by five epagomenal days.
///
/// | Month | Days |
/// | ---: | --- |
/// | 1 | 30 |
/// | 2 | 30 |
/// | 3 | 30 |
/// | 4 | 30 |
/// | 5 | 30 |
/// | 6 | 30 |
/// | 7 | 30 |
/// | 8 | 30 |
/// | 9 | 5 |
/// | 10 | 30 |
/// | 11 | 30 |
/// | 12 | 30 |
/// | 13 | 30 |
///
/// The Persian calendar epoch in the Julian calendar is June 16, 632 CE.
///
/// - Important: This is the historical calendar of the Yazdegerd era, which has no leap years. It is not the
///   Solar Hijri calendar used in Iran today.
///
/// - SeeAlso: [Persian calendar](https://en.wikipedia.org/wiki/Persian_calendar)
public struct PersianCalendar: YearMonthDayCalendar {
	/// The Julian day number of the epoch of the Persian calendar.
	///
	/// This JDN corresponds to June 16, 632 CE in the Julian calendar.
	public static let epoch: JulianDayNumber = 1952063

	/// The earliest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.min`.
	public static let earliestDate: DateType = date(fromJulianDayNumber: .min)

	/// The latest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.max`.
	public static let latestDate: DateType = date(fromJulianDayNumber: .max)

	/// The converter for the Persian calendar.
	private static let converter = JDNConverter(y: 5348, j: 77, m: 9, n: 13, r: 1, p: 365, q: 0, v: 0, u: 1, s: 30, t: 0, w: 0)

	public static func julianDayNumber(from date: DateType) -> JulianDayNumber {
		converter.julianDayNumber(from: date)
	}

	public static func date(fromJulianDayNumber J: JulianDayNumber) -> DateType {
		converter.date(fromJulianDayNumber: J)
	}

	/// The number of months in one year.
	public static let numberOfMonthsInYear = 13

	/// The number of days in one year.
	public static let numberOfDaysInYear = 365

	/// The number of days in each month indexed from `0` (?) to `12` (?), with the epagomenal days (?) treated as month
	/// `8`.
	private static let monthLengths = [ 30, 30, 30, 30, 30, 30, 30, 30, 5, 30, 30, 30, 30 ]

	/// Returns the number of days in the specified month in the Persian calendar.
	///
	/// - Parameter M: A month number.
	///
	/// - Returns: The number of days in the specified month.
	public static func numberOfDays(inMonth M: Month) -> Int {
		guard M > 0, M <= numberOfMonthsInYear else {
			return 0
		}
		return monthLengths[M - 1]
	}

	public static func numberOfMonths(inYear Y: Year) -> Int {
		numberOfMonthsInYear
	}

	public static func numberOfDays(inYear Y: Year) -> Int {
		numberOfDaysInYear
	}

	public static func numberOfDaysIn(month M: Month, year Y: Year) -> Int {
		numberOfDays(inMonth: M)
	}
}

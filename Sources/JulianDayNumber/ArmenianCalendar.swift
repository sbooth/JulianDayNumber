//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

/// The Armenian calendar is a solar calendar with 365 days in the year.
///
/// The year consists of twelve months having 30 days each. The twelfth month is followed by five epagomenal days
/// (Aweleach).
///
/// | Month | Name | | Days |
/// | ---: | --- | --- | --- |
/// | 1 | Nawasardi | նաւասարդ | 30 |
/// | 2 | Hoṙi | հոռի | 30 |
/// | 3 | Sahmi | սահմի | 30 |
/// | 4 | Trē | տրէ | 30 |
/// | 5 | Kʿałoch | քաղոց | 30 |
/// | 6 | Arach | արաց | 30 |
/// | 7 | Mehekani | մեհեկան | 30 |
/// | 8 | Areg | արեգ | 30 |
/// | 9 | Ahekani | ահեկան | 30 |
/// | 10 | Mareri | մարերի | 30 |
/// | 11 | Margach | մարգաց | 30 |
/// | 12 | Hrotich | հրոտից | 30 |
/// | 13 | Aweleach | աւելեաց | 5 |
///
/// The Armenian calendar epoch in the Julian calendar is July 11, 552 CE.
///
/// - SeeAlso: [Armenian calendar](https://en.wikipedia.org/wiki/Armenian_calendar)
public struct ArmenianCalendar: YearMonthDayCalendar {
	/// The Julian day number of the epoch of the Armenian calendar.
	///
	/// This JDN corresponds to July 11, 552 CE in the Julian calendar.
	public static let epoch: JulianDayNumber = 1922868

	/// The earliest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.min`.
	public static let earliestDate: DateType = date(fromJulianDayNumber: .min)

	/// The latest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.max`.
	public static let latestDate: DateType = date(fromJulianDayNumber: .max)

	/// The converter for the Armenian calendar.
	private static let converter = JDNConverter(y: 5268, j: 317, m: 0, n: 13, r: 1, p: 365, q: 0, v: 0, u: 1, s: 30, t: 0, w: 0)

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

	/// The number of days in each month indexed from `0` (Nawasardi) to `11` (Hrotich), with the epagomenal days
	/// (Aweleach) treated as month `12`.
	private static let monthLengths = [ 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 5 ]

	/// Returns the number of days in the specified month in the Armenian calendar.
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

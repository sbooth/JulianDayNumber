//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

/// The modified French Republican calendar is an arithmetic calendar with 365 days in the year plus an additional leap
/// day in certain years.
///
/// The year began on the day of the autumnal equinox as observed in Paris.
///
/// The year consists of twelve months having 30 days each. The twelfth month is followed by five epagomenal days
/// (Sansculottides) with a sixth in leap years.
///
/// | Month | Name | Days |
/// | ---: | --- | --- |
/// | 1 | Vendémiaire | 30 |
/// | 2 | Brumaire | 30 |
/// | 3 | Frimaire | 30 |
/// | 4 | Nivôse | 30 |
/// | 5 | Pluviôse | 30 |
/// | 6 | Ventôse | 30 |
/// | 7 | Germinal | 30 |
/// | 8 | Floréal | 30 |
/// | 9 | Prairial | 30 |
/// | 10 | Messidor | 30 |
/// | 11 | Thermidor | 30 |
/// | 12 | Fructidor | 30 |
/// | 13 | Sansculottides | 5 (6 in leap years) |
///
/// The French Republican calendar took effect on September 22, 1792 in the Gregorian calendar.
/// It was abolished by Napoleon in 1806.
///
/// The French Republican calendar epoch in the Gregorian calendar is September 22, 1792.
///
/// - SeeAlso: [French Republican calendar](https://en.wikipedia.org/wiki/French_Republican_calendar)
public struct FrenchRepublicanCalendar: YearMonthDayCalendar {
	/// The Julian day number of the epoch of the French Republican calendar.
	///
	/// This JDN corresponds to September 22, 1792 in the Gregorian calendar.
	public static let epoch: JulianDayNumber = 2375840

	/// The earliest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.min`.
	public static let earliestDate: DateType = date(fromJulianDayNumber: .min)

	/// The latest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.max`.
	public static let latestDate: DateType = date(fromJulianDayNumber: .max)

	/// The converter for the French Republican calendar.
	private static let converter = JDNGregorianConverter(y: 6504, j: 111, m: 0, n: 13, r: 4, p: 1461, q: 0, v: 3, u: 1, s: 30, t: 0, w: 0, A: 396, B: 578797, C: -51)

	public static func julianDayNumber(from date: DateType) -> JulianDayNumber {
		converter.julianDayNumber(from: date)
	}

	public static func date(fromJulianDayNumber J: JulianDayNumber) -> DateType {
		converter.date(fromJulianDayNumber: J)
	}

	/// The number of months in one year.
	public static let numberOfMonthsInYear = 13

	/// The number of days in each month indexed from `0` (Vendémiaire) to `11` (Fructidor), with the epagomenal days
	/// (Sansculottides) treated as month `12`.
	private static let monthLengths = [ 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 5 ]

	/// Returns `true` if the specified year is a leap year in the French Republican calendar.
	///
	/// A French Republican year is a leap year if its numerical designation plus one would be a leap year in the
	/// Gregorian calendar.
	///
	/// - Parameter Y: A year number.
	///
	/// - Returns: `true` if the specified year is a leap year in the French Republican calendar.
	public static func isLeapYear(_ Y: Year) -> Bool {
		Y < .max ? GregorianCalendar.isLeapYear(Y + 1) : GregorianCalendar.isLeapYear(Y + (1 - 400))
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

		let days = monthLengths[M - 1]
		return M == 13 && isLeapYear(Y) ? days + 1 : days
	}
}

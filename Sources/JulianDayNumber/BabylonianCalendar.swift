//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Foundation

/// The administrative Babylonian calendar.
///
/// The true Babylonian calendar is a lunisolar calendar.
///
/// The Babylonian calendar epoch in the Julian calendar is April 3, 312 BCE.
///
/// - seealso: [Babylonian calendar](https://en.wikipedia.org/wiki/Babylonian_calendar)
public struct BabylonianCalendar: YearMonthDayCalendar {
	/// The Julian day number of the epoch of the Babylonian calendar.
	///
	/// This JDN corresponds to April 3, 312 BCE in the Julian calendar.
	public static let epoch: JulianDayNumber = 1607558

	/// The earliest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.min`.
	public static let earliestDate: DateType = date(fromJulianDayNumber: .min)

	/// The latest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.max`.
	public static let latestDate: DateType = date(fromJulianDayNumber: .max)

	public static func julianDayNumber(from date: DateType) -> JulianDayNumber {
		(6940 * ((235 * date.year + 13).flooredQuotient(dividingBy: 19) + date.month - 1)).flooredQuotient(dividingBy: 235) + date.day + 1607174
	}

	public static func date(fromJulianDayNumber J: JulianDayNumber) -> DateType {
		let (m1, ε1) = (235 * J - 377685891).flooredQuotientAndRemainder(dividingBy: 6940)
		let (a, ε2) = (19 * m1 + 5).flooredQuotientAndRemainder(dividingBy: 235)
		let m = ε2.flooredQuotient(dividingBy: 19) + 1
		let d = ε1.flooredQuotient(dividingBy: 235) + 1
		return (a, m, d)
	}

	/// The number of months in one year.
	public static let numberOfMonthsInYear = 12

	/// The number of days in one month.
	public static let numberOfDaysInMonth = 30

	/// The number of days in one year.
	public static let numberOfDaysInYear = 360

	public static func numberOfDaysIn(month M: Month, year Y: Year) -> Int {
		numberOfDaysInMonth
	}

	public static func numberOfMonths(inYear Y: Year) -> Int {
		numberOfMonthsInYear
	}

	public static func numberOfDays(inYear Y: Year) -> Int {
		numberOfDaysInYear
	}
}

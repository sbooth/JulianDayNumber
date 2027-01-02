//
// SPDX-FileCopyrightText: 2027 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

extension ArithmeticCalendar {
	/// Converts a date and a fraction of a day to a Julian date and returns the result.
	///
	/// - Important: The date is not validated. Out-of-range components are carried over as they are by
	///   ``julianDayNumber(from:)``.
	///
	/// - Parameters:
	///   - date: A date to convert.
	///   - dayFraction: The fraction of the day since midnight on the half-open interval `[0, 1)`.
	///
	/// - Returns: The Julian date corresponding to the specified date and fraction of a day.
	///
	/// - SeeAlso: ``dateAndDayFraction(fromJulianDate:)``
	public static func julianDate(from date: DateType, dayFraction: Double = 0) -> JulianDate {
		Double(julianDayNumber(from: date)) - 0.5 + dayFraction
	}

	/// Converts a Julian date to a date and a fraction of a day and returns the result.
	///
	/// - Note: Days begin at midnight, including in calendars where they traditionally begin at another time such as
	///   sunset.
	///
	/// - Precondition: `(julianDate + 0.5).rounded(.down)` is representable as `Int`.
	///
	/// - Parameter julianDate: A Julian date.
	///
	/// - Returns: The date corresponding to the specified Julian date and the fraction of the day since midnight on the
	///   half-open interval `[0, 1)`.
	///
	/// - SeeAlso: ``julianDate(from:dayFraction:)``
	public static func dateAndDayFraction(fromJulianDate julianDate: JulianDate) -> (date: DateType, dayFraction: Double) {
		let julianDatePlus12Hours = julianDate + 0.5
		let J = julianDatePlus12Hours.rounded(.down)
		return (date(fromJulianDayNumber: JulianDayNumber(J)), julianDatePlus12Hours - J)
	}
}

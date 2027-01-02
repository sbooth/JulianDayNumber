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
		// Combining the fractions first avoids rounding twice
		Double(julianDayNumber(from: date)) + (dayFraction - 0.5)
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
		// Adding 0.5 to the Julian date may round to the next day
		let wholeDays = julianDate.rounded(.down)
		let fraction = julianDate - wholeDays
		let J = fraction < 0.5 ? wholeDays : wholeDays + 1
		let dayFraction = fraction < 0.5 ? min(fraction + 0.5, Double(1).nextDown) : fraction - 0.5
		return (date(fromJulianDayNumber: JulianDayNumber(J)), dayFraction)
	}
}

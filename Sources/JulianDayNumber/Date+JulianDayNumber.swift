//
// SPDX-FileCopyrightText: 2027 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Foundation

/// The Julian day number of the day in UTC beginning at Foundation's reference date.
/// - Note: The reference date is 2001-01-01 00:00:00 UTC.
private let referenceJDN_UTC: JulianDayNumber = 2451911

extension Date {
	/// The Julian day number of the day in UTC containing the date value.
	///
	/// - Note: Days begin at midnight, as they do when converting calendar dates. This is not the integer part of
	///   ``julianDate``, which increases at noon.
	///
	/// - Important: The result is exact for Julian day numbers in the closed interval `[-1e11, 1e11]`, which is about
	///   274 million years in either direction. Outside this interval a date value can't represent every second and
	///   the result may be a different day. A day that is not representable as `Int` is a runtime error.
	///
	/// - SeeAlso: ``julianDayNumber(in:)``
	public var julianDayNumber: JulianDayNumber {
		julianDayNumber(secondsFromUTC: 0)
	}

	/// Returns the Julian day number of the day in the specified time zone containing the date value.
	///
	/// Use this function to determine the current date in a calendar at a particular location:
	///
	/// ```swift
	/// GregorianCalendar.date(fromJulianDayNumber: Date().julianDayNumber(in: .current))
	/// ```
	///
	/// - Note: Days begin at midnight, including in calendars where they traditionally begin at another time such as
	///   sunset.
	///
	/// - Important: The result is exact for Julian day numbers in the closed interval `[-1e11, 1e11]`, which is about
	///   274 million years in either direction. Outside this interval a date value can't represent every second and
	///   the result may be a different day. A day that is not representable as `Int` is a runtime error.
	///
	/// - Parameter timeZone: A time zone.
	///
	/// - Returns: The Julian day number of the day containing the date value.
	public func julianDayNumber(in timeZone: TimeZone) -> JulianDayNumber {
		julianDayNumber(secondsFromUTC: timeZone.secondsFromGMT(for: self))
	}

	/// Returns the Julian day number of the day containing the date value at the specified offset from UTC.
	///
	/// - Parameter seconds: The offset from UTC in seconds.
	///
	/// - Returns: The Julian day number of the day containing the date value.
	private func julianDayNumber(secondsFromUTC seconds: Int) -> JulianDayNumber {
		// Without rounding to whole seconds a time just before midnight may be rounded to the next day by the division
		let localSeconds = timeIntervalSinceReferenceDate.rounded(.down) + Double(seconds)
		// Add the reference day before converting because the number of days from it may not be representable as `Int`
		return JulianDayNumber((localSeconds / 86400).rounded(.down) + Double(referenceJDN_UTC))
	}

	/// Creates a date value initialized to 00:00:00 UTC on the day with the specified Julian day number.
	///
	/// - Note: This is 12 hours before the date value created using the same number as a Julian date, which is noon.
	///
	/// - Important: The date value is exact for Julian day numbers in the closed interval `[-1e11, 1e11]`. Outside this
	///   interval the date value may be on a different day.
	///
	/// - Parameter J: A Julian day number.
	public init(julianDayNumber J: JulianDayNumber) {
		self.init(timeIntervalSinceReferenceDate: (Double(J) - Double(referenceJDN_UTC)) * 86400)
	}
}

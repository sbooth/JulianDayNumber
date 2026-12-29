//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

/// A calendar with dates determined by fixed arithmetic rules that supports Julian day number to date conversion.
public protocol ArithmeticCalendar {
	/// A date in the calendar.
	associatedtype DateType

	/// The calendar's epoch.
	static var epoch: JulianDayNumber { get }

	/// The earliest date that can be converted to a Julian day number.
	///
	/// The default implementation returns the date corresponding to JDN `Int.min`.
	static var earliestDate: DateType { get }

	/// The latest date that can be converted to a Julian day number.
	///
	/// The default implementation returns the date corresponding to JDN `Int.max`.
	static var latestDate: DateType { get }

	/// Converts a date to a Julian day number and returns the result.
	///
	/// - important: No validation checks are performed on the date values.
	///
	/// - parameter date: A date to convert.
	///
	/// - returns: The Julian day number corresponding to the specified date.
	///
	/// - seealso: ``date(fromJulianDayNumber:)``
	static func julianDayNumber(from date: DateType) -> JulianDayNumber

	/// Converts a Julian day number to a date and returns the result.
	///
	/// - parameter J: A Julian day number.
	///
	/// - returns: The date corresponding to the specified Julian day number.
	///
	/// - seealso: ``julianDayNumber(from:)``
	static func date(fromJulianDayNumber J: JulianDayNumber) -> DateType

	/// Returns `true` if the specified date is valid.
	///
	/// - parameter date: A date to check.
	///
	/// - returns: `true` if the specified date is valid.
	static func isValidDate(_ date: DateType) -> Bool
}

extension ArithmeticCalendar {
	public static var earliestDate: DateType {
		date(fromJulianDayNumber: .min)
	}

	public static var latestDate: DateType {
		date(fromJulianDayNumber: .max)
	}
}

extension ArithmeticCalendar {
	/// Converts the specified date to a date in another calendar.
	///
	/// - parameter date: A date to convert.
	/// - parameter calendar: The calendar to use for conversion.
	///
	/// - returns: The specified date converted to a date in the specified calendar.
	public static func convert<C>(_ date: DateType, to calendar: C.Type) -> C.DateType where C: ArithmeticCalendar {
		C.date(fromJulianDayNumber: julianDayNumber(from: date))
	}
}

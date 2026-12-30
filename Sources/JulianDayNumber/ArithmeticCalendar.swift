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
	/// - Important: No validation checks are performed on the date values.
	///
	/// - Parameter date: A date to convert.
	///
	/// - Returns: The Julian day number corresponding to the specified date.
	///
	/// - SeeAlso: ``date(fromJulianDayNumber:)``
	static func julianDayNumber(from date: DateType) -> JulianDayNumber

	/// Converts a Julian day number to a date and returns the result.
	///
	/// - Parameter J: A Julian day number.
	///
	/// - Returns: The date corresponding to the specified Julian day number.
	///
	/// - SeeAlso: ``julianDayNumber(from:)``
	static func date(fromJulianDayNumber J: JulianDayNumber) -> DateType

	/// Returns `true` if the specified date is valid.
	///
	/// - Parameter date: A date to check.
	///
	/// - Returns: `true` if the specified date is valid.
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
	/// - Parameter date: A date to convert.
	/// - Parameter calendar: The calendar to use for conversion.
	///
	/// - Returns: The specified date converted to a date in the specified calendar.
	public static func convert<C>(_ date: DateType, to calendar: C.Type) -> C.DateType where C: ArithmeticCalendar {
		C.date(fromJulianDayNumber: julianDayNumber(from: date))
	}
}

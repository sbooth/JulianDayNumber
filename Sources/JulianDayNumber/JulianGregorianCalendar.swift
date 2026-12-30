//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

/// A hybrid calendar that uses the Julian calendar for dates on or before October 4, 1582 and the Gregorian calendar
/// for dates on or after October 15, 1582.
///
/// This calendar is commonly used in astronomy.
///
/// - Note: Many countries adopted the Gregorian calendar after 1582. Dates in the intervening years may not match the
///   dates used locally.
public struct JulianGregorianCalendar: YearMonthDayCalendar {
	/// The Julian day number of the epoch of the Julian/Gregorian calendar.
	///
	/// This JDN corresponds to January 1, 1 CE in the Julian calendar.
	public static let epoch = JulianCalendar.epoch

	/// The earliest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.min`.
	public static let earliestDate: DateType = date(fromJulianDayNumber: .min)

	/// The latest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.max`.
	public static let latestDate: DateType = date(fromJulianDayNumber: .max)

	/// The year, month, and day of the last valid Julian calendar date in the Julian/Gregorian calendar.
	public static let lastJulianCalendarDate: DateType = (year: 1582, month: 10, day: 4)

	/// The year, month, and day of the first valid Gregorian calendar date in the Julian/Gregorian calendar.
	public static let firstGregorianCalendarDate: DateType = (year: 1582, month: 10, day: 15)

	/// Converts a date in the Julian/Gregorian calendar to a Julian day number.
	///
	/// Dates before October 15, 1582 are treated as dates in the Julian calendar while later dates are treated as dates
	/// in the Gregorian calendar.
	///
	/// - Important: No validation checks are performed on the date values.
	///
	/// - Parameter date: A date to convert.
	///
	/// - Returns: The Julian day number corresponding to the specified date.
	public static func julianDayNumber(from date: DateType) -> JulianDayNumber {
		date < firstGregorianCalendarDate ? JulianCalendar.julianDayNumber(from: date) : GregorianCalendar.julianDayNumber(from: date)
	}

	/// Converts a Julian day number to a date in the Julian/Gregorian calendar.
	///
	/// Julian day numbers less than 2299161 are treated as dates in the Julian calendar while equal or larger Julian
	/// day numbers are treated as dates in the Gregorian calendar.
	///
	/// - Parameter J: A Julian day number.
	///
	/// - Returns: The date corresponding to the specified Julian day number.
	public static func date(fromJulianDayNumber J: JulianDayNumber) -> DateType {
		J < GregorianCalendar.effectiveJulianDayNumber ? JulianCalendar.date(fromJulianDayNumber: J): GregorianCalendar.date(fromJulianDayNumber: J)
	}

	/// The number of months in one year.
	public static let numberOfMonthsInYear = JulianCalendar.numberOfMonthsInYear

	/// Returns `true` if the specified Julian day number occurred before the Gregorian calendar took effect.
	///
	/// - Parameter julianDayNumber: A Julian day number.
	///
	/// - Returns: `true` if the specified specified Julian day number occurred before the Gregorian calendar took
	///   effect.
	public static func isJulian(julianDayNumber: JulianDayNumber) -> Bool {
		julianDayNumber < GregorianCalendar.effectiveJulianDayNumber
	}

	/// Returns `true` if the specified year is a leap year in the Julian/Gregorian calendar.
	///
	/// - Parameter Y: A year number.
	///
	/// - Returns: `true` if the specified year is a leap year in the Julian/Gregorian calendar.
	public static func isLeapYear(_ Y: Year) -> Bool {
		// 1582 was not a leap year so there is no need to special-case
		Y < firstGregorianCalendarDate.year ? JulianCalendar.isLeapYear(Y) : GregorianCalendar.isLeapYear(Y)
	}

	public static func isValidDate(_ date: DateType) -> Bool {
		if date >= firstGregorianCalendarDate {
			return GregorianCalendar.isValidDate(date)
		} else if date <= lastJulianCalendarDate {
			return JulianCalendar.isValidDate(date)
		} else {
			return false
		}
	}

	public static func numberOfMonths(inYear Y: Year) -> Int {
		numberOfMonthsInYear
	}

	/// Returns the number of days in the specified year in the Julian/Gregorian calendar.
	///
	/// - Parameter Y: A year number.
	///
	/// - Note: This function accounts for the Julian to Gregorian calendar changeover.
	///
	/// - Returns: The number of days in the specified year.
	public static func numberOfDays(inYear Y: Year) -> Int {
		if Y > firstGregorianCalendarDate.year {
			return GregorianCalendar.numberOfDays(inYear: Y)
		} else if Y < firstGregorianCalendarDate.year {
			return JulianCalendar.numberOfDays(inYear: Y)
		} else {
			return 355
		}
	}

	/// Returns the number of days in the specified month and year in the Julian/Gregorian calendar.
	///
	/// - Parameter M: A month number.
	/// - Parameter Y: A year number.
	///
	/// - Note: This function accounts for the Julian to Gregorian calendar changeover.
	///
	/// - Returns: The number of days in the specified month and year.
	public static func numberOfDaysIn(month M: Month, year Y: Year) -> Int {
		if (Y, M) > (firstGregorianCalendarDate.year, firstGregorianCalendarDate.month) {
			return GregorianCalendar.numberOfDaysIn(month: M, year: Y)
		} else if (Y, M) < (firstGregorianCalendarDate.year, firstGregorianCalendarDate.month) {
			return JulianCalendar.numberOfDaysIn(month: M, year: Y)
		} else {
			return 21
		}
	}
}

extension JulianGregorianCalendar {
	/// A day of the week number from `1` (Sunday) to `7` (Saturday).
	public typealias DayOfWeek = JulianCalendar.DayOfWeek

	/// Returns the day of the week for the specified Julian day number in the Julian/Gregorian calendar.
	///
	/// - Parameter J: A Julian day number.
	///
	/// - Returns: The day of the week for the specified Julian day number.
	public static func dayOfWeek(forJulianDayNumber J: JulianDayNumber) -> DayOfWeek {
		JulianCalendar.dayOfWeek(forJulianDayNumber: J)
	}

	/// Returns the month and day of Easter in the specified year in the Julian/Gregorian calendar.
	///
	/// - Parameter Y: A year number.
	///
	/// - Returns: The month and day of Easter in the specified year.
	public static func easter(year Y: Year) -> (month: Month, day: Day) {
		Y > firstGregorianCalendarDate.year ? GregorianCalendar.easter(year: Y) : JulianCalendar.easter(year: Y)
	}
}

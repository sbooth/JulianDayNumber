//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

/// A calendar measuring time using years, months, and days.
public protocol YearMonthDayCalendar: ArithmeticCalendar where DateType == YearMonthDay {
	/// A year number relative to the calendar's epoch.
	///
	/// Year numbers may be positive or negative and the first year following the epoch has year number `1`.
	typealias Year = Int

	/// A month number within a calendar year.
	///
	/// Month numbers are always positive and the first month of a year has month number `1`.
	typealias Month = Int

	/// A day number within a calendar month.
	///
	/// Day numbers are always positive and the first day of a month has day number `1`.
	typealias Day = Int

	/// A date consisting of a year number, month number, and day number.
	typealias YearMonthDay = (year: Year, month: Month, day: Day)

	/// Returns the number of months in the specified year or zero if the year number is invalid.
	///
	/// - Parameter Y: A year number.
	///
	/// - Returns: The number of months in the specified year.
	static func numberOfMonths(inYear Y: Year) -> Int

	/// Returns the number of days in the specified year or zero if the year number is invalid.
	///
	/// - Parameter Y: A year number.
	///
	/// - Returns: The number of days in the specified year.
	static func numberOfDays(inYear Y: Year) -> Int

	/// Returns the number of days in the specified month and year or zero if the month number
	/// or year number is invalid or they form an invalid combination.
	///
	/// - Parameter M: A month number.
	/// - Parameter Y: A year number.
	///
	/// - Returns: The number of days in the specified month and year.
	static func numberOfDaysIn(month M: Month, year Y: Year) -> Int
}

extension YearMonthDayCalendar {
	public static func isValidDate(_ date: DateType) -> Bool {
		// It isn't necessary to validate `date.month` independently since it is checked in
		// `numberOfDaysIn(month:year:)`
		date.day > 0 && date.day <= numberOfDaysIn(month: date.month, year: date.year)
	}

	/// Returns `true` if the specified year, month, and day form a valid date.
	///
	/// - Parameter Y: A year number.
	/// - Parameter M: A month number.
	/// - Parameter D: A day number.
	///
	/// - Returns: `true` if the specified date is valid.
	public static func isValidDate(year Y: Year, month M: Month, day D: Day) -> Bool {
		isValidDate((Y, M, D))
	}
}

extension YearMonthDayCalendar {
	/// Converts a year, month, and day to a Julian day number and returns the result.
	///
	/// - Parameter Y: A year number.
	/// - Parameter M: A month number.
	/// - Parameter D: A day number.
	///
	/// - Returns: The Julian day number corresponding to the specified year, month, and day.
	public static func julianDayNumberFrom(year Y: Year, month M: Month, day D: Day) -> JulianDayNumber {
		julianDayNumber(from: (Y, M, D))
	}

	/// An ordinal day.
	public typealias OrdinalDay = Int

	/// Converts a year, month, and day to an ordinal day and returns the result.
	///
	/// - Parameter Y: A year number.
	/// - Parameter M: A month number.
	/// - Parameter D: A day number.
	///
	/// - Returns: The ordinal day corresponding to the specified year, month, and day.
	public static func ordinalDayFrom(year Y: Year, month M: Month, day D: Day) -> OrdinalDay {
		OrdinalDay(julianDayNumberFrom(year: Y, month: M, day: D) - julianDayNumberFrom(year: Y, month: 1, day: 1) + 1)
	}

	/// Converts a year and ordinal day to a year, month, and day and returns the result.
	///
	/// - Parameter Y: A year number.
	/// - Parameter N: An ordinal day number.
	///
	/// - Returns: The year, month, and day corresponding to the specified year and ordinal day.
	public static func dateFrom(year Y: Year, ordinalDay N: OrdinalDay) -> DateType {
		date(fromJulianDayNumber: julianDayNumberFrom(year: Y, month: 1, day: 1) + JulianDayNumber(N) - 1)
	}
}

extension YearMonthDayCalendar {
	/// Converts the specified date to a date in another calendar.
	///
	/// - Parameter Y: A year number.
	/// - Parameter M: A month number.
	/// - Parameter D: A day number.
	/// - Parameter calendar: The calendar to use for conversion.
	///
	/// - Returns: The specified date converted to a date in the specified calendar.
	public static func convert<C>(year Y: Year, month M: Month, day D: Day, to calendar: C.Type) -> C.DateType where C: ArithmeticCalendar {
		convert((Y, M, D), to: calendar)
	}
}

// MARK: - Internal Functions

/// Carries an out-of-range month number into the year and returns the result.
///
/// - Parameter Y: A year number.
/// - Parameter M: A month number.
/// - Parameter n: The number of months in every year.
///
/// - Returns: The equivalent year and month, with the month in the closed interval `[1, n]`.
@inline(__always)
func normalizedYearAndMonth(year Y: Int, month M: Int, monthsPerYear n: Int) -> (year: Int, month: Int) {
	if M >= 1 && M <= n { return (Y, M) }
	let (quotient, remainder) = M.flooredQuotientAndRemainder(dividingBy: n)
	// Month `0` is the last month of the previous year
	return remainder == 0 ? (Y + quotient - 1, n) : (Y + quotient, remainder)
}

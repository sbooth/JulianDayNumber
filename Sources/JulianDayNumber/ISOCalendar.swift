//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

/// The ISO week-numbering calendar.
///
/// - SeeAlso: [ISO week date](https://en.wikipedia.org/wiki/ISO_week_date)
public struct ISOCalendar: ArithmeticCalendar {
	/// A year in the ISO calendar is equivalent to the Gregorian calendar year with the same value.
	public typealias Year = GregorianCalendar.Year

	/// A week number for a full week in the ISO calendar numbered from `1` to `52` (for short years) or `53` (for long
	/// years).
	public typealias WeekNumber = Int

	/// A weekday number in the ISO calendar numbered from `1` (Monday) to `7` (Sunday).
	public typealias WeekdayNumber = Int

	/// An ISO week date consists of a year, week number, and weekday number.
	public typealias DateType = (year: Year, week: WeekNumber, weekday: WeekdayNumber)

	/// The Julian day number of the epoch of the ISO calendar.
	///
	/// This JDN corresponds to January 3, 1 CE in the Julian calendar.
	public static let epoch = GregorianCalendar.epoch

	/// The earliest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.min`.
	public static let earliestDate: DateType = date(fromJulianDayNumber: .min)

	/// The latest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.max`.
	public static let latestDate: DateType = date(fromJulianDayNumber: .max)

	/// The recurrence cycle of the ISO calendar is 400 years, 20,871 weeks, or 146,097 days.
	static let recurrenceCycle = GregorianCalendar.recurrenceCycle

	/// Returns the Julian day number of the first day of week 1 in the specified year.
	///
	/// - Parameter Y: A year number in the half-open interval `[0, 400)`.
	///
	/// - Returns: The Julian day number of the Monday of the week containing January 4.
	private static func firstDayOfWeek1(year Y: Year) -> JulianDayNumber {
		let J = GregorianCalendar.julianDayNumber(from: (Y, 1, 4))
		// JDN 0 is a Monday
		return J - J % 7
	}

	public static func julianDayNumber(from date: DateType) -> JulianDayNumber {
		// Translate the year into the first cycle
		var (cycle, year) = date.year.flooredQuotientAndRemainder(dividingBy: recurrenceCycle.years)
		let J = firstDayOfWeek1(year: year) + (date.week - 1) * 7 + date.weekday - 1

		let (carry, day) = J.flooredQuotientAndRemainder(dividingBy: recurrenceCycle.days)
		cycle += carry

		// For negative cycles avoid overflow in the product when the result is representable
		return cycle < 0 ? (cycle + 1) * recurrenceCycle.days + (day - recurrenceCycle.days) : cycle * recurrenceCycle.days + day
	}

	public static func date(fromJulianDayNumber J: JulianDayNumber) -> DateType {
		// The recurrence cycle is a whole number of weeks
		let (cycle, day) = J.flooredQuotientAndRemainder(dividingBy: recurrenceCycle.days)
		let weekday = day % 7 + 1
		// A week belongs to the year containing its Thursday
		let year = GregorianCalendar.date(fromJulianDayNumber: day - weekday + 4).year
		let (yearCycle, yearOfCycle) = year.flooredQuotientAndRemainder(dividingBy: recurrenceCycle.years)
		let firstDay = firstDayOfWeek1(year: yearOfCycle) + yearCycle * recurrenceCycle.days
		return (cycle * recurrenceCycle.years + year, (day - firstDay) / 7 + 1, weekday)
	}

	/// Returns the number of ISO full weeks in a year.
	///
	/// - Parameter Y: A Gregorian year number.
	///
	/// - Returns: The number of full weeks in the specified year.
	static func isoWeeksInYear(_ Y: Int) -> Int {
		/// Returns the day of the week for December 31st in the specified year.
		///
		/// - Parameter Y: A Gregorian year number in the half-open interval `[0, 400)`.
		///
		/// - Returns: The day of the week for December 31st in the specified year.
		func p(_ Y: Int) -> Int {
			(Y + Y / 4 - Y / 100 + Y / 400) % 7
		}

		// The days of the week repeat every 400 years
		let y = Y.flooredRemainder(dividingBy: 400)
		if p(y) == 4 || p((y + 399) % 400) == 3 {
			return 53
		}
		return 52
	}

	public static func isValidDate(_ date: (year: Year, week: WeekNumber, weekday: WeekdayNumber)) -> Bool {
		date.weekday > 0 && date.weekday <= 7 && date.week > 0 && date.week <= isoWeeksInYear(date.year)
	}

	/// Returns the ISO week date for the specified year, month, and day.
	///
	/// - Parameter Y: A Gregorian year number.
	/// - Parameter M: A month number.
	/// - Parameter D: A day number.
	///
	/// - Returns: The ISO week date corresponding to the specified year, month, and day.
	public static func isoDateFrom(year Y: Int, month M: Int, day D: Int) -> (year: Year, week: WeekNumber, weekday: WeekdayNumber) {
		// Use the equivalent year in the 400-year cycle since the Julian day number may not be representable
		let y = Y.flooredRemainder(dividingBy: recurrenceCycle.years)
		let date = GregorianCalendar.convert((y, M, D), to: ISOCalendar.self)
		return (Y + (date.year - y), date.week, date.weekday)
	}

	/// Returns the date for the specified year, ISO week number, and ISO weekday number.
	///
	/// - Parameter Y: A Gregorian year number.
	/// - Parameter week: An ISO week number.
	/// - Parameter weekday: An ISO weekday number.
	///
	/// - Returns: The date corresponding to the specified Gregorian year, ISO week number, and ISO weekday number.
	public static func dateFromISO(year Y: Year, week: WeekNumber, weekday: WeekdayNumber) -> (year: Int, month: Int, day: Int) {
		// Use the equivalent year in the 400-year cycle since the Julian day number may not be representable
		let y = Y.flooredRemainder(dividingBy: recurrenceCycle.years)
		let date = convert((y, week, weekday), to: GregorianCalendar.self)
		return (Y + (date.year - y), date.month, date.day)
	}
}

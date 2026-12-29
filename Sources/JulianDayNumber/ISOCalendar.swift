//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

/// The ISO week-numbering calendar.
///
/// - seealso: [ISO week date](https://en.wikipedia.org/wiki/ISO_week_date)
public struct ISOCalendar: CalendarProtocol {
	/// A year in the ISO calendar is equivalent to the Gregorian calendar year with the same value.
	public typealias Year = GregorianCalendar.Year

	/// A week number for a full week in the ISO calendar numbered from `1` to  `52` (for short years) or `53` (for long years).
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
	public static let earliestDate: DateType = dateFromJulianDayNumber(.min)

	/// The latest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.max`.
	public static let latestDate: DateType = dateFromJulianDayNumber(.max)

	public static func julianDayNumberFromDate(_ date: DateType) -> JulianDayNumber {
		GregorianCalendar.julianDayNumberFromDate(dateFromISO(year: date.year, week: date.week, weekday: date.weekday))
	}

	public static func dateFromJulianDayNumber(_ J: JulianDayNumber) -> DateType {
		let (Y, M, D) = GregorianCalendar.dateFromJulianDayNumber(J)
		return isoDateFrom(year: Y, month: M, day: D)
	}

	/// Returns the number of ISO full weeks in a year.
	///
	/// - parameter Y: A Gregorian year number.
	///
	/// - returns: The number of full weeks in the specified year.
	static func isoWeeksInYear(_ Y: Int) -> Int {
		/// Returns the day of the week for December 31st in the specified year.
		///
		/// - parameter Y: A Gregorian year number in the half-open interval `[0, 400)`.
		///
		/// - returns: The day of the week for December 31st in the specified year.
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

	/// Returns the ISO weekday for the specified year, month, and day.
	///
	/// - parameter Y: A Gregorian year number.
	/// - parameter M: A month number.
	/// - parameter D: A day number.
	///
	/// - returns: The ISO weekday from `1` (Monday) to `7` (Sunday) corresponding to the specified year, month, and day.
	static func isoWeekdayFrom(year Y: Int, month M: Int, day D: Int) -> WeekdayNumber {
		let weekday = GregorianCalendar.dayOfWeekFrom(year: Y, month: M, day: D) - 1
		return weekday < 1 ? weekday + 7 : weekday
	}

	public static func isValidDate(_ date: (year: Year, week: WeekNumber, weekday: WeekdayNumber)) -> Bool {
		date.weekday > 0 && date.weekday <= 7 && date.week > 0 && date.week <= isoWeeksInYear(date.year)
	}

	/// Returns the ISO week date for the specified year, month, and day.
	///
	/// - parameter Y: A Gregorian year number.
	/// - parameter M: A month number.
	/// - parameter D: A day number.
	///
	/// - returns: The ISO week date corresponding to the specified year, month, and day.
	public static func isoDateFrom(year Y: Int, month M: Int, day D: Int) -> (year: Year, week: WeekNumber, weekday: WeekdayNumber) {
		// The days of the week repeat every 400 years. Using the equivalent year avoids
		// overflow when January 1 of `Y` precedes the earliest representable Julian day number.
		let y = Y.flooredRemainder(dividingBy: GregorianCalendar.recurrenceCycle.years)
		let N = GregorianCalendar.ordinalDayFrom(year: y, month: M, day: D)
		let weekday = isoWeekdayFrom(year: y, month: M, day: D)
		let w = (10 + N - weekday) / 7
		if w == 0 {
			return (Y - 1, isoWeeksInYear(Y - 1), weekday)
		} else if w > isoWeeksInYear(Y) {
			return (Y + 1, 1, weekday)
		}
		return (Y, w, weekday)
	}

	/// Returns the date for the specified year, ISO week number, and ISO weekday number.
	///
	/// - parameter Y: A Gregorian year number.
	/// - parameter week: An ISO week number.
	/// - parameter weekday: An ISO weekday number.
	///
	/// - returns: The date corresponding to the specified Gregorian year, ISO week number, and ISO weekday number.
	public static func dateFromISO(year Y: Year, week: WeekNumber, weekday: WeekdayNumber) -> (year: Int, month: Int, day: Int) {
		// Use the equivalent year in the 400-year cycle to avoid overflow in intermediate values
		let y = Y.flooredRemainder(dividingBy: GregorianCalendar.recurrenceCycle.years)
		let N = week * 7 + weekday - isoWeekdayFrom(year: y, month: 1, day: 4) - 3
		let date = GregorianCalendar.dateFrom(year: y, ordinalDay: N)
		return (Y + (date.year - y), date.month, date.day)
	}
}

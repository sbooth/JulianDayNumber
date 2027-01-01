//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

/// The Babylonian calendar is a lunisolar calendar with either 354, 355, 383, or 384 days in the year.
///
/// A common year has 354 or 355 days. A leap year has 383 or 384 days.
///
/// The number of days in a month follows the lunar phases. Any month may have 29 or 30 days depending on the year.
///
/// Common years consist of twelve months.
///
/// | Month | Name |
/// | ---: | --- |
/// | 1 | Nīsannu |
/// | 2 | Ayyāru |
/// | 3 | Sīmannu |
/// | 4 | Duʾūzu |
/// | 5 | Abu |
/// | 6 | Ulūlu |
/// | 7 | Tašrītu |
/// | 8 | Araḫsamna |
/// | 9 | Kislīmu |
/// | 10 | Ṭebētu |
/// | 11 | Šabāṭu |
/// | 12 | Addāru |
///
/// Leap years consist of thirteen months. The additional month is a second Addāru in six of the seven leap years in the
/// cycle of 19 years.
///
/// | Month | Name |
/// | ---: | --- |
/// | 1 | Nīsannu |
/// | 2 | Ayyāru |
/// | 3 | Sīmannu |
/// | 4 | Duʾūzu |
/// | 5 | Abu |
/// | 6 | Ulūlu |
/// | 7 | Tašrītu |
/// | 8 | Araḫsamna |
/// | 9 | Kislīmu |
/// | 10 | Ṭebētu |
/// | 11 | Šabāṭu |
/// | 12 | Addāru |
/// | 13 | Addāru II |
///
/// In year 18 of the cycle the additional month is a second Ulūlu. The first cycle begins with year 1, so these are years
/// 18, 37, 56, and so on.
///
/// | Month | Name |
/// | ---: | --- |
/// | 1 | Nīsannu |
/// | 2 | Ayyāru |
/// | 3 | Sīmannu |
/// | 4 | Duʾūzu |
/// | 5 | Abu |
/// | 6 | Ulūlu |
/// | 7 | Ulūlu II |
/// | 8 | Tašrītu |
/// | 9 | Araḫsamna |
/// | 10 | Kislīmu |
/// | 11 | Ṭebētu |
/// | 12 | Šabāṭu |
/// | 13 | Addāru |
///
/// The true Babylonian calendar has no arithmetic rule for the length of a month. A month begins on the evening when
/// the new crescent Moon is first visible. This implementation is an arithmetic calendar that approximates the lunar
/// phases using the mean length of a month, and dates may differ from the true Babylonian calendar by one or two days.
///
/// This is an arithmetic version of the civil calendar, sometimes called the administrative calendar. It is unrelated
/// to the schematic year of twelve months having 30 days each, which was used for accounting and astronomical
/// calculations.
///
/// Years are numbered using the Seleucid era as reckoned in Babylon.
///
/// - Important: The cycle of 19 years was in regular use from the fourth century BCE to the first century CE. Dates
///   outside this period are proleptic or approximate.
///
/// - Note: Days begin at sunset in the Babylonian calendar. A date corresponds to the Julian day number of the daylight
///   period of the day.
///
/// The Babylonian calendar epoch in the Julian calendar is April 3, 311 BCE.
///
/// - SeeAlso: [Babylonian calendar](https://en.wikipedia.org/wiki/Babylonian_calendar)
public struct BabylonianCalendar: YearMonthDayCalendar {
	/// The Julian day number of the epoch of the Babylonian calendar.
	///
	/// This JDN corresponds to April 3, 311 BCE in the Julian calendar.
	public static let epoch: JulianDayNumber = 1607923

	/// The earliest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.min`.
	public static let earliestDate: DateType = date(fromJulianDayNumber: .min)

	/// The latest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.max`.
	public static let latestDate: DateType = date(fromJulianDayNumber: .max)

	/// The recurrence cycle of the calendar is 170 cycles of 19 years, or 47 cycles of 850 months.
	static let recurrenceCycle = (years: 3230, days: 1179747)

	/// Returns the number of months in the recurrence cycle preceding the specified year.
	///
	/// - Parameter n: A year of the cycle in the closed interval `[0, 3230]`, where `0` is the first year.
	///
	/// - Returns: The number of months in the cycle preceding the year.
	private static func monthsPreceding(yearOfCycle n: Int) -> Int {
		// 19 years contain 235 months
		(235 * n + 13) / 19
	}

	/// Returns the number of days in the recurrence cycle preceding the specified month.
	///
	/// - Parameter n: A month relative to the start of the cycle, where `0` is the first month. Months outside the
	///   cycle are carried over.
	///
	/// - Returns: The number of days in the cycle preceding the month.
	private static func daysPreceding(monthOfCycle n: Int) -> Int {
		// 850 months contain 25101 days, for a mean month of 29.530588 days
		let days = 25101 * n + 60
		// Round toward negative infinity for months before the start of the cycle
		return (days < 0 ? days - 849 : days) / 850
	}

	/// Translates a year into the first recurrence cycle.
	///
	/// - Parameter Y: A year number.
	///
	/// - Returns: The number of cycles from the first recurrence cycle and the year of the cycle in the half-open
	///   interval `[0, 3230)`, where `0` is the first year.
	private static func cycleAndYearOfCycle(_ Y: Year) -> (cycle: Int, yearOfCycle: Int) {
		// The first year of cycle 0 is year 1
		let (quotient, remainder) = Y.flooredQuotientAndRemainder(dividingBy: recurrenceCycle.years)
		return remainder == 0 ? (quotient - 1, recurrenceCycle.years - 1) : (quotient, remainder - 1)
	}

	public static func julianDayNumber(from date: DateType) -> JulianDayNumber {
		var (cycle, n) = cycleAndYearOfCycle(date.year)
		let J = epoch + daysPreceding(monthOfCycle: monthsPreceding(yearOfCycle: n) + date.month - 1) + date.day - 1

		let (carry, day) = J.flooredQuotientAndRemainder(dividingBy: recurrenceCycle.days)
		cycle += carry

		// For negative cycles avoid overflow in the product when the result is representable
		return cycle < 0 ? (cycle + 1) * recurrenceCycle.days + (day - recurrenceCycle.days) : cycle * recurrenceCycle.days + day
	}

	public static func date(fromJulianDayNumber J: JulianDayNumber) -> DateType {
		// Cycle 0 begins on the epoch, which is JDN 1607923 = 1 × 1179747 + 428176
		var (cycle, day) = J.flooredQuotientAndRemainder(dividingBy: recurrenceCycle.days)
		cycle -= 1
		day -= 428176
		if day < 0 {
			cycle -= 1
			day += recurrenceCycle.days
		}

		// The last month beginning on or before the day and the last year beginning in or before the month
		let m = (850 * day + 789) / 25101
		let n = (19 * m + 5) / 235

		return (cycle * recurrenceCycle.years + n + 1, m - monthsPreceding(yearOfCycle: n) + 1, day - daysPreceding(monthOfCycle: m) + 1)
	}

	/// Returns `true` if the specified year is a leap year in the Babylonian calendar.
	///
	/// There are seven leap years in a cycle of nineteen years.
	/// These are years 1, 4, 7, 9, 12, 15, and 18 of the cycle.
	/// The year 1 SE was the first of a cycle.
	///
	/// - Parameter Y: A year number.
	///
	/// - Returns: `true` if `Y` is a leap year in the Babylonian calendar.
	public static func isLeapYear(_ Y: Year) -> Bool {
		numberOfMonths(inYear: Y) == 13
	}

	public static func numberOfMonths(inYear Y: Year) -> Int {
		let n = cycleAndYearOfCycle(Y).yearOfCycle
		return monthsPreceding(yearOfCycle: n + 1) - monthsPreceding(yearOfCycle: n)
	}

	public static func numberOfDays(inYear Y: Year) -> Int {
		let n = cycleAndYearOfCycle(Y).yearOfCycle
		return daysPreceding(monthOfCycle: monthsPreceding(yearOfCycle: n + 1)) - daysPreceding(monthOfCycle: monthsPreceding(yearOfCycle: n))
	}

	public static func numberOfDaysIn(month M: Month, year Y: Year) -> Int {
		guard M > 0, M <= numberOfMonths(inYear: Y) else {
			return 0
		}

		let m = monthsPreceding(yearOfCycle: cycleAndYearOfCycle(Y).yearOfCycle) + M - 1
		return daysPreceding(monthOfCycle: m + 1) - daysPreceding(monthOfCycle: m)
	}
}

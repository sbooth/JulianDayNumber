//
// SPDX-FileCopyrightText: 2026 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

/// The Solar Hijri calendar is a solar calendar with 365 days in the year plus an additional leap day every fourth or
/// fifth year.
///
/// The year consists of twelve months. The twelfth month contains an additional day in leap years.
///
/// | Month | Name | | Days |
/// | ---: | --- | --- | --- |
/// | 1 | Farvardin | فروردین | 31 |
/// | 2 | Ordibehesht | اردیبهشت | 31 |
/// | 3 | Khordad | خرداد | 31 |
/// | 4 | Tir | تیر | 31 |
/// | 5 | Mordad | مرداد | 31 |
/// | 6 | Shahrivar | شهریور | 31 |
/// | 7 | Mehr | مهر | 30 |
/// | 8 | Aban | آبان | 30 |
/// | 9 | Azar | آذر | 30 |
/// | 10 | Dey | دی | 30 |
/// | 11 | Bahman | بهمن | 30 |
/// | 12 | Esfand | اسفند | 29 (30 in leap years) |
///
/// This is the official calendar of Iran, where it took effect in 1304 AP (1925 CE). It is not the calendar of the
/// Yazdegerd era, which is ``PersianCalendar``.
///
/// The official calendar has no arithmetic rule. The year begins on the day of the March equinox, or on the following
/// day if the equinox occurs after noon, at the 52.5° E meridian. This implementation uses a 33-year cycle containing 8
/// leap years with tables of corrections from 1 to 3000 AP.
///
/// - Important: The 33-year cycle requires no corrections from 1178 to 1501 AP (1799 to 2123 CE). The corrections for
///   other years depend on the rotation of the Earth, which is not known exactly for the distant past and can only be
///   predicted for the future, and may differ from other implementations. Dates before 1 AP and after 3000 AP use only
///   the 33-year cycle and are approximate.
///
/// The Solar Hijri calendar epoch in the Julian calendar is March 19, 622 CE.
///
/// - SeeAlso: [Solar Hijri calendar](https://en.wikipedia.org/wiki/Solar_Hijri_calendar)
public struct SolarHijriCalendar: YearMonthDayCalendar {
	/// The Julian day number of the epoch of the Solar Hijri calendar.
	///
	/// This JDN corresponds to March 19, 622 CE in the Julian calendar.
	public static let epoch: JulianDayNumber = 1948321

	/// The earliest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.min`.
	public static let earliestDate: DateType = date(fromJulianDayNumber: .min)

	/// The latest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.max`.
	public static let latestDate: DateType = date(fromJulianDayNumber: .max)

	/// The leap year cycle used to approximate the Solar Hijri calendar is 25 common years of 365 days and 8 leap years
	/// of 366 days.
	static let leapYearCycle = (years: 33, days: 12053)

	/// The Julian day number of the first day of year 1 in the 33-year cycle.
	///
	/// This is one day before ``epoch`` because the new year in year 1 is later than in the 33-year cycle.
	private static let cycleEpoch: JulianDayNumber = 1948320

	/// The years that begin one day later than in the 33-year cycle.
	///
	/// The values were determined by calculating the time of the March equinox in each year from 1 to 1177 AP using
	/// [Astronomia](https://github.com/sbooth/Astronomia) and comparing it to apparent solar noon at 52.5° E, using the
	/// expression for ΔT by Stephenson, Morrison, and Hohenkerk.
	///
	/// - Note: The equinoxes in 1078 and 1177 AP are within one minute of noon, which is less than the uncertainty of
	///   the calculation.
	static let lateNewYears = [
		1, 22, 26, 30, 34, 55, 59, 63, 67, 88, 92, 96, 100, 121,
		125, 129, 133, 154, 158, 162, 187, 191, 195, 220, 224, 228, 253, 257,
		261, 286, 290, 294, 319, 323, 327, 352, 356, 360, 385, 389, 393, 418,
		422, 451, 455, 484, 488, 517, 521, 550, 554, 583, 587, 616, 620, 649,
		653, 682, 715, 748, 781, 814, 847, 880, 913, 946, 979, 1012, 1045, 1078,
		1177,
	]

	/// The years that begin one day earlier than in the 33-year cycle.
	///
	/// The values were determined by calculating the time of the March equinox in each year from 1178 to 3000 AP and
	/// comparing it to apparent solar noon at 52.5° E, using the expressions for ΔT by Espenak and Meeus.
	static let earlyNewYears = [
		1503, 1602, 1635, 1668, 1701, 1734, 1767, 1800, 1833, 1866, 1899, 1932, 1965, 1998,
		2031, 2060, 2064, 2097, 2130, 2159, 2163, 2192, 2196, 2225, 2229, 2258, 2262, 2291,
		2295, 2324, 2328, 2357, 2361, 2390, 2394, 2423, 2427, 2456, 2460, 2489, 2493, 2522,
		2526, 2555, 2559, 2588, 2592, 2621, 2625, 2654, 2658, 2687, 2691, 2720, 2724, 2749,
		2753, 2757, 2782, 2786, 2790, 2819, 2823, 2848, 2852, 2856, 2881, 2885, 2889, 2914,
		2918, 2922, 2947, 2951, 2955, 2980, 2984, 2988,
	]

	/// Returns the number of days from the first day of the specified year in the 33-year cycle to the first day of the
	/// year.
	///
	/// - Parameter Y: A year number.
	///
	/// - Returns: `1`, `0`, or `-1`.
	private static func newYearCorrection(forYear Y: Year) -> Int {
		if Y < 1178 {
			return Y > 0 && contains(Y, in: lateNewYears) ? 1 : 0
		} else {
			return Y > 1501 && contains(Y, in: earlyNewYears) ? -1 : 0
		}
	}

	/// Returns `true` if a sorted array contains the specified year.
	///
	/// - Parameters:
	///   - Y: A year number.
	///   - years: An array of year numbers in ascending order.
	///
	/// - Returns: `true` if `years` contains `Y`.
	private static func contains(_ Y: Year, in years: [Year]) -> Bool {
		var low = 0
		var high = years.count
		while low < high {
			let middle = (low + high) / 2
			if years[middle] < Y {
				low = middle + 1
			} else {
				high = middle
			}
		}
		return low < years.count && years[low] == Y
	}

	/// Returns the number of days in the 33-year cycle preceding the specified year.
	///
	/// - Parameter n: The number of years since the start of the cycle, in the closed interval `[0, 33]`. The value for
	///   `33` is the number of days in the cycle.
	///
	/// - Returns: The number of days in the cycle preceding the year.
	private static func daysPreceding(yearOfCycle n: Int) -> Int {
		365 * n + (8 * n + 29) / 33
	}

	public static func julianDayNumber(from date: DateType) -> JulianDayNumber {
		let (Y, M) = normalizedYearAndMonth(year: date.year, month: date.month, monthsPerYear: numberOfMonthsInYear)

		// The first year of cycle 0 is year 1
		let (quotient, remainder) = Y.flooredQuotientAndRemainder(dividingBy: leapYearCycle.years)
		var (cycle, n) = remainder == 0 ? (quotient - 1, leapYearCycle.years - 1) : (quotient, remainder - 1)

		let daysPrecedingMonth = M <= 7 ? 31 * (M - 1) : 30 * (M - 1) + 6
		let J = cycleEpoch + daysPreceding(yearOfCycle: n) + newYearCorrection(forYear: Y) + daysPrecedingMonth + date.day - 1

		let (carry, day) = J.flooredQuotientAndRemainder(dividingBy: leapYearCycle.days)
		cycle += carry

		// For negative cycles avoid overflow in the product when the result is representable
		return cycle < 0 ? (cycle + 1) * leapYearCycle.days + (day - leapYearCycle.days) : cycle * leapYearCycle.days + day
	}

	public static func date(fromJulianDayNumber J: JulianDayNumber) -> DateType {
		// Cycle 0 begins on JDN 1948320 = 161 × 12053 + 7787
		var (cycle, day) = J.flooredQuotientAndRemainder(dividingBy: leapYearCycle.days)
		cycle -= 161
		day -= 7787
		if day < 0 {
			cycle -= 1
			day += leapYearCycle.days
		}

		// A cycle has fewer than 365 leap days so this estimate is at most one year too large
		var n = day / 365
		if daysPreceding(yearOfCycle: n) > day {
			n -= 1
		}

		var Y = cycle * leapYearCycle.years + n + 1
		var dayOfYear = day - daysPreceding(yearOfCycle: n) - newYearCorrection(forYear: Y)

		// The correction may move the first or last day of the year to an adjacent year
		if dayOfYear < 0 {
			// The year before a late new year is always a leap year
			Y -= 1
			dayOfYear = 365
		} else if dayOfYear >= 365, !isLeapYear(Y) {
			Y += 1
			dayOfYear = 0
		}

		let (month, dayOfMonth) = dayOfYear < 186 ? dayOfYear.quotientAndRemainder(dividingBy: 31) : (dayOfYear - 6).quotientAndRemainder(dividingBy: 30)
		return (Y, month + 1, dayOfMonth + 1)
	}

	/// The number of months in one year.
	public static let numberOfMonthsInYear = 12

	/// The number of days in each month indexed from `0` (Farvardin) to `11` (Esfand).
	private static let monthLengths = [ 31, 31, 31, 31, 31, 31, 30, 30, 30, 30, 30, 29 ]

	/// Returns `true` if the specified year is a leap year in the Solar Hijri calendar.
	///
	/// - Parameter Y: A year number.
	///
	/// - Returns: `true` if the specified year is a leap year in the Solar Hijri calendar.
	public static func isLeapYear(_ Y: Year) -> Bool {
		let isLeapYearInCycle = (25 * Y.flooredRemainder(dividingBy: leapYearCycle.years) + 11) % 33 < 8
		guard Y >= 0, Y <= 3000 else {
			return isLeapYearInCycle
		}
		return (isLeapYearInCycle ? 1 : 0) + newYearCorrection(forYear: Y + 1) - newYearCorrection(forYear: Y) == 1
	}

	public static func numberOfMonths(inYear Y: Year) -> Int {
		numberOfMonthsInYear
	}

	public static func numberOfDays(inYear Y: Year) -> Int {
		isLeapYear(Y) ? 366 : 365
	}

	public static func numberOfDaysIn(month M: Month, year Y: Year) -> Int {
		guard M > 0, M <= numberOfMonthsInYear else {
			return 0
		}

		let days = monthLengths[M - 1]
		return M == 12 && isLeapYear(Y) ? days + 1 : days
	}
}

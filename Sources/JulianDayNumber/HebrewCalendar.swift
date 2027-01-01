//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

/// The Hebrew calendar is a lunisolar calendar with either 353, 354, 355, 383, 384, or 385 days in the year.
///
/// A common year has 353, 354, or 355 days. A leap year is always 30 days longer.
///
/// The number of days in a year depends on whether the year is a common or leap year and whether it is deficient,
/// regular, or abundant.
///
/// | | Common Year | Leap Year |
/// | --- | --- | --- |
/// | Deficient | 353 | 383 |
/// | Regular | 354 | 384 |
/// | Abundant | 355 | 385 |
///
/// Common years consist of twelve months.
///
/// | Month | Name | | Days |
/// | ---: | --- | --- | --- |
/// | 1 | Tishrei | תִּשְׁרֵי‎ | 30 |
/// | 2 | Cheshvan | חֶשְׁוָן‎ | 29 (30 in abundant years) |
/// | 3 | Kislev | כִּסְלֵו‎ | 30 (29 in deficient years) |
/// | 4 | Tevet | טֵבֵת‎ | 29 |
/// | 5 | Shevat | שְׁבָט‎ | 30 |
/// | 6 | Adar | אֲדָר‎ | 29 |
/// | 7 | Nisan | נִיסָן‎ | 30 |
/// | 8 | Iyar | אִייָר‎ | 29 |
/// | 9 | Sivan | סִיוָן‎ | 30 |
/// | 10 | Tammuz | תַּמּוּז‎ | 29 |
/// | 11 | Av | אָב‎ | 30 |
/// | 12 | Elul | אֱלוּל‎ | 29 |
///
/// Leap years consist of thirteen months.
///
/// | Month | Name | | Days |
/// | ---: | --- | --- | --- |
/// | 1 | Tishrei | תִּשְׁרֵי‎ | 30 |
/// | 2 | Cheshvan | חֶשְׁוָן‎ | 29 (30 in abundant years) |
/// | 3 | Kislev | כִּסְלֵו‎ | 30 (29 in deficient years) |
/// | 4 | Tevet | טֵבֵת‎ | 29 |
/// | 5 | Shevat | שְׁבָט‎ | 30 |
/// | 6 | Adar | אדר א׳‎ | 30 |
/// | 7 | Adar II | אדר ב׳‎ | 29 |
/// | 8 | Nisan | נִיסָן‎ | 30 |
/// | 9 | Iyar | אִייָר‎ | 29 |
/// | 10 | Sivan | סִיוָן‎ | 30 |
/// | 11 | Tammuz | תַּמּוּז‎ | 29 |
/// | 12 | Av | אָב‎ | 30 |
/// | 13 | Elul | אֱלוּל‎ | 29 |
///
/// The Hebrew calendar epoch in the Julian calendar is October 7, 3761 BCE.
///
/// - SeeAlso: [Hebrew calendar](https://en.wikipedia.org/wiki/Hebrew_calendar)
public struct HebrewCalendar: YearMonthDayCalendar {
	/// The Julian day number of the epoch of the Hebrew calendar.
	///
	/// This JDN corresponds to October 7, 3761 BCE in the Julian calendar.
	public static let epoch: JulianDayNumber = 347998

	/// The earliest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.min`.
	public static let earliestDate: DateType = date(fromJulianDayNumber: .min)

	/// The latest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.max`.
	public static let latestDate: DateType = date(fromJulianDayNumber: .max)

	/// The recurrence cycle of the Hebrew calendar is 689,472 years, 8,527,680 months, 35,975,351 weeks, or 251,827,457
	/// days.
	static let recurrenceCycle = (years: 689472, months: 8527680, days: 251827457)

	/// Translates a year into the first recurrence cycle.
	///
	/// - Parameter Y: A year number.
	///
	/// - Returns: The number of cycles from the first recurrence cycle and the equivalent year from `1` to
	///   `recurrenceCycle.years`.
	private static func cycleAndYear(_ Y: Year) -> (cycle: Int, year: Year) {
		let (cycle, year) = Y.flooredQuotientAndRemainder(dividingBy: recurrenceCycle.years)
		return year == 0 ? (cycle - 1, recurrenceCycle.years) : (cycle, year)
	}

	/// Translates a year and month into the first recurrence cycle, carrying an out-of-range month into the year.
	///
	/// - Parameters:
	///   - Y: A year number.
	///   - M: A month number.
	///
	/// - Returns: The number of cycles from the first recurrence cycle, the equivalent year from `1` to
	///   `recurrenceCycle.years`, and the month.
	private static func cycleYearAndMonth(year Y: Year, month M: Month) -> (cycle: Int, year: Year, month: Month) {
		let (cycle, Y) = cycleAndYear(Y)

		// Every year has at least twelve months
		if M >= 1 && M <= 12 {
			return (cycle, Y, M)
		}

		// Years have twelve or thirteen months so count the months from the start of the cycle
		let (monthCycles, m) = M.flooredQuotientAndRemainder(dividingBy: recurrenceCycle.months)
		let (carry, months) = (monthsPreceding(year: Y) + m - 1).flooredQuotientAndRemainder(dividingBy: recurrenceCycle.months)
		let year = (19 * months + 252) / 235
		return (cycle + monthCycles + carry, year, months - monthsPreceding(year: year) + 1)
	}

	/// Returns the number of months in the first recurrence cycle preceding the specified year.
	///
	/// - Parameter Y: A year number from `1` to `recurrenceCycle.years`.
	///
	/// - Returns: The number of months preceding the year.
	private static func monthsPreceding(year Y: Year) -> Int {
		(235 * Y - 234) / 19
	}

	public static func julianDayNumber(from date: DateType) -> JulianDayNumber {
		var (cycle, Y, M) = cycleYearAndMonth(year: date.year, month: date.month)

		let a = firstDayOfTishrei(year: Y)
		let b = firstDayOfTishrei(year: Y + 1)
		let K = b - a - 352 - 27 * (((7 * Y + 13) % 19) / 12)
		let J = a + A[K - 1][M - 1] + date.day - 1

		let (carry, day) = J.flooredQuotientAndRemainder(dividingBy: recurrenceCycle.days)
		cycle += carry

		// For negative cycles avoid overflow in the product when the result is representable
		return cycle < 0 ? (cycle + 1) * recurrenceCycle.days + (day - recurrenceCycle.days) : cycle * recurrenceCycle.days + day
	}

	public static func date(fromJulianDayNumber J: JulianDayNumber) -> DateType {
		// Translate `J` into the first recurrence cycle, which starts at the epoch
		var (cycle, J) = J.flooredQuotientAndRemainder(dividingBy: recurrenceCycle.days)
		if J < epoch {
			cycle -= 1
			J += recurrenceCycle.days
		}

		var Y = yearContaining(julianDayNumber: J)
		let a = firstDayOfTishrei(year: Y)
		let b = firstDayOfTishrei(year: Y + 1)
		let K = b - a - 352 - 27 * (((7 * Y + 13) % 19) / 12)
		let c = J - a + 1
		precondition(c >= 0)
		let AK = A[K - 1]
		let M = AK.lastIndex(where: {$0 < c})! + 1
		let D = c - AK[M - 1]

		Y += cycle * recurrenceCycle.years

		return (Y, M, D)
	}

	/// The number of days preceding the first of the month in a year with characterization K.
	///
	/// The array is indexed first by `K - 1` and the resultant array by `M - 1`.
	static let A = [
		// A deficient common year.
		[0, 30, 59, 88, 117, 147, 176, 206, 235, 265, 294, 324],
		// A regular common year.
		[0, 30, 59, 89, 118, 148, 177, 207, 236, 266, 295, 325],
		// An abundant common year.
		[0, 30, 60, 90, 119, 149, 178, 208, 237, 267, 296, 326],
		// A deficient leap year.
		[0, 30, 59, 88, 117, 147, 177, 206, 236, 265, 295, 324, 354],
		// A regular leap year.
		[0, 30, 59, 89, 118, 148, 178, 207, 237, 266, 296, 325, 355],
		// An abundant leap year.
		[0, 30, 60, 90, 119, 149, 179, 208, 238, 267, 297, 326, 356],
	]

	/// The number of days in each month for a year with characterization K.
	///
	/// The array is indexed first by `K - 1` and the resultant array by `M - 1`.
	private static let monthLengths = [
		// A deficient common year.
		[ 30, 29, 29, 29, 30, 29, 30, 29, 30, 29, 30, 29 ],
		// A regular common year.
		[ 30, 29, 30, 29, 30, 29, 30, 29, 30, 29, 30, 29 ],
		// An abundant common year.
		[ 30, 30, 30, 29, 30, 29, 30, 29, 30, 29, 30, 29 ],
		// A deficient leap year.
		[ 30, 29, 29, 29, 30, 30, 29, 30, 29, 30, 29, 30, 29 ],
		// A regular leap year.
		[ 30, 29, 30, 29, 30, 30, 29, 30, 29, 30, 29, 30, 29 ],
		// An abundant leap year.
		[ 30, 30, 30, 29, 30, 30, 29, 30, 29, 30, 29, 30, 29 ],
	]

	/// Returns `true` if the specified year is an embolismic (leap) year in the Hebrew calendar.
	///
	/// There are seven embolismic years in a cycle of nineteen years.
	/// These are years 3, 6, 8, 11, 14, 17, and 19 of the cycle.
	/// The year 1 AM was the first of a cycle.
	///
	/// - Parameter Y: A year number.
	///
	/// - Returns: `true` if the specified year is an embolismic (leap) year in the Hebrew calendar.
	public static func isLeapYear(_ Y: Year) -> Bool {
		let yearInCycle = Y > 0 ? (Y - 1) % 19 + 1 : (Y % 19) + 19
		return yearInCycle == 3 || yearInCycle == 6 || yearInCycle == 8 || yearInCycle == 11 || yearInCycle == 14 || yearInCycle == 17 || yearInCycle == 19
	}

	public static func numberOfMonths(inYear Y: Year) -> Int {
		isLeapYear(Y) ? 13 : 12
	}

	public static func numberOfDays(inYear Y: Year) -> Int {
		let Y = cycleAndYear(Y).year

		let a = firstDayOfTishrei(year: Y)
		let b = firstDayOfTishrei(year: Y + 1)
		let K = b - a - 352 - 27 * (((7 * Y + 13) % 19) / 12)

		switch K {
		case 1: 	return 353
		case 2: 	return 354
		case 3: 	return 355
		case 4: 	return 383
		case 5: 	return 384
		case 6: 	return 385
		default: 	fatalError("Invalid value \(K) for K")
		}
	}

	public static func numberOfDaysIn(month M: Month, year Y: Year) -> Int {
		guard M > 0 else {
			return 0
		}

		let Y = cycleAndYear(Y).year

		let a = firstDayOfTishrei(year: Y)
		let b = firstDayOfTishrei(year: Y + 1)
		let K = b - a - 352 - 27 * (((7 * Y + 13) % 19) / 12)

		if (K > 3 && M > 13) || (K < 4 && M > 12) {
			return 0
		}

		return monthLengths[K - 1][M - 1]
	}
}

// Algorithm adapted from the Explanatory Supplement to the Astronomical Almanac, 3rd edition, S.E Urban and P.K. Seidelmann eds., (Mill Valley, CA: University Science Books), Chapter 15, pp. 585-624.

extension HebrewCalendar {
	/// Returns the Julian day number of the first day of Tishrei in the specified year.
	///
	/// - Parameter Y: A year A.M.
	///
	/// - Returns: The Julian day number of the first day of Tishrei in the specified year.
	static func firstDayOfTishrei(year Y: Year) -> JulianDayNumber {
		precondition(Y > 0, "First day of Tishrei calculations only valid for year numbers > 0")

		// It is possible to adjust the year by a multiple of the cycle to have this function
		// calculate correct values for the first day of Tishrei in proleptic years. However,
		// this isn't a public function and the callers perform the translation before calling.

		// Richards states:
		//   > N.B. If integers requiring more than 15 bits are not acceptable, steps 1 to 3 may be replaced by:
		// [the steps below]
		// The multiple of 1080 in `a` is added directly to `c` so that `793 * a` can't overflow a 32-bit `Int`

		let a = (235 * Y - 234) / 19
		let b = 204 + 793 * (a % 1080)
		let c = 5 + 12 * a + 793 * (a / 1080) + b / 1080
		var d = 1 + 29 * a + c / 24
		let e = (b % 1080) + 1080 * (c % 24)
		let f = 1 + (d % 7)
		let g = ((7 * Y + 13) % 19) / 12
		let h = ((7 * Y + 6) % 19) / 12
		// Richards gives 16788 (15h 588p) for the last condition in Algorithm 5, but the rule
		// is 15h 589p, or 16789, as stated in his own description of the postponements (p. 604).
		if e >= 19440 || (e >= 9924 && f == 3 && g == 0) || (e >= 16789 && f == 2 && g == 0 && h == 1) {
			d = d + 1
		}
		return d + (((d + 5) % 7) % 2) + 347997
	}

	/// Returns the year A.M. containing the specified Julian day number.
	///
	/// - Parameter J: A Julian day number.
	///
	/// - Returns: The year containing the specified Julian day number.
	static func yearContaining(julianDayNumber J: JulianDayNumber) -> Year {
		precondition(J >= epoch, "Julian day number must be >= epoch")

		// This product requires more than 32 bits
		let M = Int(25920 * Int64(J - 347996) / 765433) + 1
		var Y = 19 * (M / 235) + (19 * (M % 235) - 2) / 235 + 1
		let K = firstDayOfTishrei(year: Y)
		if K > J {
			Y = Y - 1
		}
		return Y
	}
}

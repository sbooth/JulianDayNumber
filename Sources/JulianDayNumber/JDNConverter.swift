//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

/// Possible values for a temporal translation.
enum TemporalTranslation {
	/// The value was translated backward in time.
	case negative
	/// The value was not translated.
	case none
	/// The value was translated forward in time.
	case positive
}

/// A converter implementing algorithms for interconverting a Julian day number and a year, month, and day for selected
/// arithmetic calendars.
///
/// The algorithms are adapted from Richards, E.G. 2012,
/// "[Calendars](https://aa.usno.navy.mil/downloads/c15_usb_online.pdf)," from the *Explanatory Supplement to the
/// Astronomical Almanac, 3rd edition*, S.E Urban and P.K. Seidelmann eds., (Mill Valley, CA: University Science Books),
/// Chapter 15, pp. 585-624.
struct JDNConverter {
	/// The number of years in the computational calendar which precede the epoch.
	let y: Int
	/// The number of days the epoch of the computational calendar (0/0/0) precedes day zero.
	let j: Int
	/// The month number which corresponds to month zero in the computational calendar.
	let m: Int
	/// The number of months in a year, counting any epagonomai as an extra month.
	let n: Int
	/// The number of years in an intercalation cycle.
	let r: Int
	/// The number of days in an intercalation cycle.
	let p: Int
	let q: Int
	let v: Int
	let u: Int
	let s: Int
	let t: Int
	let w: Int

	/// Converts a date to a Julian day number and returns the result.
	///
	/// Out-of-range months and days are carried over.
	///
	/// - Parameter date: A date to convert.
	///
	/// - Returns: The Julian day number corresponding to the specified date.
	func julianDayNumber(from date: YearMonthDayCalendar.YearMonthDay) -> JulianDayNumber {
		var (Y, M) = normalizedYearAndMonth(year: date.year, month: date.month, monthsPerYear: n)

		// Arithmetic upper limit
		// `Y` values larger than this cause overflow when `e` is computed
		let maxY = (.max / p) - y + (n - (M - m)) / n

		// Algorithmic lower limit
		let minY = 1 - y

		var cycles = 0
		var adjustment = TemporalTranslation.none

		// Translate out-of-range years into the valid range using
		// multiples of the intercalating period
		if Y > maxY {
			adjustment = .negative
			cycles = (Y - maxY) / r
			Y -= cycles * r + r
		} else if Y < minY {
			adjustment = .positive
			cycles = (Y - minY) / -r
			Y += cycles * r + r
		}

		let h = M - m
		let g = Y + y - (n - h) / n
		let f = (h - 1 + n) % n
		let e = (p * g + q) / r + date.day - 1 - j
		var J = e + (s * f + t) / u

		if adjustment == .negative {
			J = translate(J, byCycles: cycles + 1)
		} else if adjustment == .positive {
			J = translate(J, byCycles: -(cycles + 1))
		}

		return J
	}

	/// Converts a Julian day number to a date and returns the result.
	///
	/// - Parameter J: A Julian day number.
	///
	/// - Returns: The date corresponding to the specified Julian day number.
	func date(fromJulianDayNumber J: JulianDayNumber) -> YearMonthDayCalendar.YearMonthDay {
		// Arithmetic upper limit
		// `J` values larger than this cause overflow when `e` is computed
		let maxJ = (.max - v) / r - j

		// Algorithmic lower limit
		// Richards' algorithm is only valid for JDNs ≥ 0.
		let minJ = 0

		var J = J
		var cycles = 0

		if J > maxJ || J < minJ {
			let qr = J.quotientAndRemainder(dividingBy: -p)
			cycles = qr.quotient + 1
			J = p + qr.remainder
		}

		let f = J + j
		let e = r * f + v
		let g = (e % p) / r
		let h = u * g + w
		let D = (h % s) / u + 1
		let M = ((h / s + m) % n) + 1
		var Y = e / p - y + (n + m - M) / n

		if cycles != 0 {
			Y -= cycles * r
		}

		return (Y, M, D)
	}

	/// Translates a Julian day number by a number of intercalation cycles and returns the result.
	///
	/// Unlike `J + count * p`, this only overflows if the result itself isn't representable.
	///
	/// - Parameters:
	///   - J: A Julian day number.
	///   - count: The number of intercalation cycles, which may be negative.
	///
	/// - Returns: The translated Julian day number.
	private func translate(_ J: JulianDayNumber, byCycles count: Int) -> JulianDayNumber {
		let (quotient, remainder) = J.flooredQuotientAndRemainder(dividingBy: p)
		let cycles = quotient + count
		return cycles < 0 ? (cycles + 1) * p + (remainder - p) : cycles * p + remainder
	}
}

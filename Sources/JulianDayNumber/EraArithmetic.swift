//
// SPDX-FileCopyrightText: 2026 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

// Based on https://howardhinnant.github.io/date_algorithms.html

/// The leap year cycle, or era, of a calendar with the month lengths of the Julian calendar.
///
/// Eras begin on March 1 so that the leap day is the last day of a year. Era 0 begins on March 1, 1 BCE.
/// Julian day numbers are split into blocks having the same length as an era.
struct EraArithmetic {
	/// The number of years in an era.
	let years: Int
	/// The number of days in an era.
	let days: Int
	/// The block containing the first day of era 0.
	let zeroBlock: Int
	/// The day in block `zeroBlock` on which era 0 begins.
	let zeroDayOfBlock: Int

	/// Returns the era, the year of the era, and the March-based month for a year and month.
	///
	/// - Parameter Y: A year number.
	/// - Parameter M: A month number.
	///
	/// - Returns: The era, the year of the era in the half-open interval `[0, years)`, and the month in the half-open
	///   interval `[0, 12)`, where `0` is March.
	@inline(__always)
	func eraFrom(year Y: Int, month M: Int) -> (era: Int, yearOfEra: Int, month: Int) {
		// Add the era of the month's year carry separately so the year can't overflow
		let (carry, m) = (M - 3).flooredQuotientAndRemainder(dividingBy: 12)
		let (era, yoe) = Y.flooredQuotientAndRemainder(dividingBy: years)
		let (carryEra, y) = (yoe + carry).flooredQuotientAndRemainder(dividingBy: years)
		return (era + carryEra, y, m)
	}

	/// Returns the Julian day number for a day of a month in an era.
	///
	/// - Parameter era: An era.
	/// - Parameter doe: The day of the era of the first day of the month, where `0` is the first day of the era.
	/// - Parameter D: A day number.
	///
	/// - Returns: The Julian day number of the day.
	@inline(__always)
	func julianDayNumberFrom(era: Int, dayOfEra doe: Int, day D: Int) -> JulianDayNumber {
		let (dayBlocks, d) = D.flooredQuotientAndRemainder(dividingBy: days)
		let (carry, r) = (doe + d - 1 + zeroDayOfBlock).flooredQuotientAndRemainder(dividingBy: days)
		let q = era + zeroBlock + dayBlocks + carry
		// For negative blocks avoid overflow in the product when the result is representable
		return q < 0 ? (q + 1) * days + (r - days) : q * days + r
	}

	/// Returns the era and the day of the era for a Julian day number.
	///
	/// - Parameter J: A Julian day number.
	///
	/// - Returns: The era and the day of the era in the half-open interval `[0, days)`.
	@inline(__always)
	func eraFrom(julianDayNumber J: JulianDayNumber) -> (era: Int, dayOfEra: Int) {
		let (q, r) = J.flooredQuotientAndRemainder(dividingBy: days)
		return r >= zeroDayOfBlock ? (q - zeroBlock, r - zeroDayOfBlock) : (q - zeroBlock - 1, r - zeroDayOfBlock + days)
	}

	/// Returns the date for a day of a year of an era.
	///
	/// - Parameter era: An era.
	/// - Parameter yoe: A year of the era in the half-open interval `[0, years)`.
	/// - Parameter doy: A day of the year in the closed interval `[0, 365]`, where `0` is March 1.
	///
	/// - Returns: The year, month, and day of the date.
	@inline(__always)
	func dateFrom(era: Int, yearOfEra yoe: Int, dayOfYear doy: Int) -> YearMonthDayCalendar.YearMonthDay {
		let m = (5 * doy + 2) / 153
		let D = doy - (153 * m + 2) / 5 + 1
		let M = m < 10 ? m + 3 : m - 9
		return (era * years + yoe + (M <= 2 ? 1 : 0), M, D)
	}
}

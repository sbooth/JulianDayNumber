//
// SPDX-FileCopyrightText: 2026 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

/// Carries an out-of-range month number into the year and returns the result.
///
/// - Parameter Y: A year number.
/// - Parameter M: A month number.
/// - Parameter n: The number of months in every year.
///
/// - Returns: The equivalent year and month, with the month in the closed interval `[1, n]`.
@inline(__always)
func normalizedYearAndMonth(year Y: Int, month M: Int, monthsPerYear n: Int) -> (year: Int, month: Int) {
	if M >= 1 && M <= n {
		return (Y, M)
	}
	let (quotient, remainder) = M.flooredQuotientAndRemainder(dividingBy: n)
	// Month `0` is the last month of the previous year
	return remainder == 0 ? (Y + quotient - 1, n) : (Y + quotient, remainder)
}

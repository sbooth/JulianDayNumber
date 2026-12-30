//
// SPDX-FileCopyrightText: 2026 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

extension Int {
	/// Returns the quotient, rounded toward negative infinity, and the nonnegative remainder of this value divided by a
	/// positive divisor.
	///
	/// Unlike `/` and `%`, which round the quotient toward zero, the remainder is never negative.
	///
	/// - Precondition: `divisor` is greater than one.
	///
	/// - Parameter divisor: The value to divide this value by.
	///
	/// - Returns: The quotient and remainder.
	@inline(__always)
	func flooredQuotientAndRemainder(dividingBy divisor: Int) -> (quotient: Int, remainder: Int) {
		let (quotient, remainder) = quotientAndRemainder(dividingBy: divisor)
		return remainder < 0 ? (quotient - 1, remainder + divisor) : (quotient, remainder)
	}

	/// Returns the quotient, rounded toward negative infinity, of this value divided by a positive divisor.
	///
	/// - Precondition: `divisor` is greater than one.
	///
	/// - Parameter divisor: The value to divide this value by.
	///
	/// - Returns: The quotient.
	@inline(__always)
	func flooredQuotient(dividingBy divisor: Int) -> Int {
		flooredQuotientAndRemainder(dividingBy: divisor).quotient
	}

	/// Returns the nonnegative remainder of this value divided by a positive divisor.
	///
	/// - Precondition: `divisor` is greater than one.
	///
	/// - Parameter divisor: The value to divide this value by.
	///
	/// - Returns: The remainder in the half-open interval `[0, divisor)`.
	@inline(__always)
	func flooredRemainder(dividingBy divisor: Int) -> Int {
		flooredQuotientAndRemainder(dividingBy: divisor).remainder
	}
}

//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Foundation

/// A Julian date.
///
/// The Julian date (JD) is the Julian day number (JDN) plus the fraction of a day since the preceding noon in Universal
/// Time. Julian dates are expressed as a JDN with a decimal fraction added.
///
/// - Note: Because a Julian date is a `Double` the time of day is approximate. For present-day dates adjacent values
///   are about 40 microseconds apart.
///
/// - SeeAlso: [Julian day](https://en.wikipedia.org/wiki/Julian_day)
public typealias JulianDate = Double

extension YearMonthDayCalendar {
	/// An hour number on the half-open interval `[0, 24)`.
	public typealias Hour = Int

	/// A minute number on the half-open interval `[0, 60)`.
	public typealias Minute = Int

	/// A second number on the half-open interval `[0, 60)`.
	public typealias Second = Double

	/// A decimal fractional day number.
	public typealias FractionalDay = Double

	/// Converts the specified year, month, day, hour, minute, and second to a Julian date and returns the result.
	///
	/// - Important: The date is not validated. Out-of-range months and days are carried over.
	///
	/// - Parameter Y: A year number.
	/// - Parameter M: A month number.
	/// - Parameter D: A day number.
	/// - Parameter h: An hour number on the half-open interval `[0, 24)`.
	/// - Parameter m: A minute number on the half-open interval `[0, 60)`.
	/// - Parameter s: A second number on the half-open interval `[0, 60)`.
	///
	/// - Returns: The Julian date corresponding to the specified year, month, day, hour, minute, and second.
	public static func julianDateFrom(year Y: Year, month M: Month, day D: Day, hour h: Hour = 0, minute m: Minute = 0, second s: Second = 0) -> JulianDate {
		julianDateFrom(year: Y, month: M, day: Double(D) + fractionalDayFrom(hour: h, minute: m, second: s))
	}

	/// Converts the specified year, month, and decimal fractional day to a Julian date and returns the result.
	///
	/// - Important: The date is not validated. Out-of-range months and days are carried over.
	///
	/// - Precondition: `D` is finite and its integer part is representable as `Int`.
	///
	/// - Parameter Y: A year number.
	/// - Parameter M: A month number.
	/// - Parameter D: A decimal fractional day number.
	///
	/// - Returns: The Julian date corresponding to the specified year, month, and decimal day.
	public static func julianDateFrom(year Y: Year, month M: Month, day D: FractionalDay) -> JulianDate {
		let (day, dayFraction) = modf(D)
		return Double(julianDayNumberFrom(year: Y, month: M, day: Int(day))) - 0.5 + dayFraction
	}

	/// Converts the specified Julian date to a year, month, day, hour, minute, and second and returns the result.
	///
	/// - Note: The time is not rounded and may be slightly earlier or later than the time used to create the Julian
	///   date. For example, 10:20:00 may be returned as 10:19:59.99999. Round to the desired precision before
	///   displaying the time.
	///
	/// - Precondition: `julianDate` is finite and its integer part is representable as `Int`.
	///
	/// - Parameter julianDate: A Julian date.
	///
	/// - Returns: The year, month, day, hour, minute, and second corresponding to the specified Julian date.
	public static func dateAndTimeFromJulianDate(_ julianDate: JulianDate) -> (year: Year, month: Month, day: Day, hour: Hour, minute: Minute, second: Second) {
		let julianDatePlus12Hours = julianDate + 0.5
		let J = JulianDayNumber(julianDatePlus12Hours.rounded(.down))
		let (Y, M, D) = date(fromJulianDayNumber: J)
		var (_, dayFraction) = modf(julianDatePlus12Hours)
		if dayFraction < 0 {
			dayFraction += 1
		}
		let (h, m, s) = timeFromFractionalDay(dayFraction)
		return (Y, M, D, h, m, s)
	}
}

// MARK: - Internal Functions

/// Converts an hour, minute, and second to a decimal fractional day and returns the result.
///
/// This function assumes a day is exactly 24 hours, an hour is exactly 60 minutes, and a minute is exactly 60 seconds.
///
/// - Parameter h: An hour number on the half-open interval `[0, 24)`.
/// - Parameter m: A minute number on the half-open interval `[0, 60)`.
/// - Parameter s: A second number on the half-open interval `[0, 60)`.
///
/// - Returns: The decimal fractional day for the specified hour, minute, and second.
func fractionalDayFrom(hour h: YearMonthDayCalendar.Hour, minute m: YearMonthDayCalendar.Minute, second s: YearMonthDayCalendar.Second) -> YearMonthDayCalendar.FractionalDay {
	(Double(h) / 24) + (Double(m) / 1440) + (s / 86400)
}

/// Converts a decimal fractional day to an hour, minute, and second and returns the result.
///
/// This function assumes a day is exactly 24 hours, an hour is exactly 60 minutes, and a minute is exactly 60 seconds.
///
/// - Parameter fractionalDay: A decimal fractional day in the half-open interval `[0,1)`.
///
/// - Returns: The hour, minute, and second for the specified decimal fractional day.
func timeFromFractionalDay(_ fractionalDay: YearMonthDayCalendar.FractionalDay) -> (hour: YearMonthDayCalendar.Hour, minute: YearMonthDayCalendar.Minute, second: YearMonthDayCalendar.Second) {
	let (hour, hourFraction) = modf(fractionalDay * 24)
	let (minute, minuteFraction) = modf(hourFraction * 60)
	let second = minuteFraction * 60
	return (Int(hour), Int(minute), second)
}

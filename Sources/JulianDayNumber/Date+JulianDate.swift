//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Foundation

/// The Julian date in UTC corresponding to Foundation's reference date.
/// - Note: The reference date is 2001-01-01 00:00:00 UTC.
private let referenceJD_UTC: JulianDate = 2451910.5
/// The number of seconds between the reference date and epoch J2000.
/// - Note: The J2000 epoch is 2000-01-01 11:58:55.816 UTC.
private let j2000TimeIntervalSinceReferenceDate: TimeInterval = -31579264.184

extension Date {
	/// The Julian date in UTC corresponding to the date value.
	public var julianDate: JulianDate {
		timeIntervalSinceReferenceDate / 86400 + referenceJD_UTC
	}

	/// Creates a date value initialized to the specified Julian date in UTC.
	/// - Parameter JD: A Julian date in UTC.
	public init(julianDate JD: JulianDate) {
		self.init(timeIntervalSinceReferenceDate: (JD - referenceJD_UTC) * 86400)
	}

	/// The interval between the date value and the J2000 epoch.
	///
	/// The value is negative for dates before the epoch.
	///
	/// - Note: This value does not account for leap seconds.
	public var timeIntervalSinceJ2000: TimeInterval {
		timeIntervalSinceReferenceDate - j2000TimeIntervalSinceReferenceDate
	}

	/// Creates a date value relative to the J2000 epoch by a given number of seconds.
	/// - Parameter timeIntervalSinceJ2000: A number of seconds.
	public init(timeIntervalSinceJ2000: TimeInterval) {
		self.init(timeIntervalSinceReferenceDate: timeIntervalSinceJ2000 + j2000TimeIntervalSinceReferenceDate)
	}

	/// The number of days between the date value and the J2000 epoch.
	///
	/// - Note: This value does not account for leap seconds.
	public var daysSinceJ2000: Double {
		timeIntervalSinceJ2000 / 86400
	}

	/// Creates a date value relative to the J2000 epoch by a given number of days.
	/// - Parameter daysSinceJ2000: A decimal number of days.
	public init(daysSinceJ2000: Double) {
		self.init(timeIntervalSinceJ2000: daysSinceJ2000 * 86400)
	}

	/// The epoch J2000.
	///
	/// The J2000 epoch is defined as 2000-01-01 12:00:00 TT.
	///
	/// The following times are equivalent and correspond to the J2000 epoch:
	/// | Time Standard | Time and Date | Julian Date |
	/// | -- | --- | --- |
	/// | TT | 2000-01-01 12:00:00 | 2451545.0 |
	/// | UTC | 2000-01-01 11:58:55.816 | 2451544.9992571296 |
	public static let j2000 = Date(timeIntervalSinceJ2000: 0)
}

//
// SPDX-FileCopyrightText: 2027 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

/// The Chinese calendar is a lunisolar calendar with twelve months in the year plus an additional leap month in certain
/// years.
///
/// A common year has 353, 354, or 355 days. A leap year has 383, 384, or 385 days.
///
/// The number of days in a month follows the lunar phases. Any month may have 29 or 30 days depending on the year.
///
/// | Month | Name | |
/// | ---: | --- | --- |
/// | 1 | Zhēngyuè | 正月 |
/// | 2 | Èryuè | 二月 |
/// | 3 | Sānyuè | 三月 |
/// | 4 | Sìyuè | 四月 |
/// | 5 | Wǔyuè | 五月 |
/// | 6 | Liùyuè | 六月 |
/// | 7 | Qīyuè | 七月 |
/// | 8 | Bāyuè | 八月 |
/// | 9 | Jiǔyuè | 九月 |
/// | 10 | Shíyuè | 十月 |
/// | 11 | Shíyīyuè | 十一月 |
/// | 12 | Shíʼèryuè | 十二月 |
///
/// A leap month has the same number as the month it follows and is distinguished by ``Month/isLeap``. Any month may be
/// followed by a leap month.
///
/// Years are numbered using the year of the Gregorian calendar in which they begin. The Chinese year begins in January
/// or February, so dates in the final weeks of the Chinese year are in the following Gregorian year.
///
/// The Chinese calendar has no arithmetic rule. A month begins on the day of the new moon and the winter solstice is
/// always in the eleventh month. When there are thirteen months from one eleventh month to the next, the first month in
/// which the Sun does not reach a multiple of 30° of ecliptic longitude is a leap month. This implementation uses a
/// table for the years from 1901 to 2300.
///
/// - Important: Dates before 1901 and after 2300 are approximate. They use the mean lengths of the month and year. In
///   the nearest centuries months begin within one day of the astronomical calendar, but some have a different number.
///
/// - Note: The times of new moons and solstices depend on the rotation of the Earth, which cannot be predicted exactly.
///   The new moons of September 28, 2057, September 4, 2089, and August 7, 2097 are so close to midnight that the
///   months beginning on those dates may begin one day later, and the month beginning on February 1, 2261 may begin one
///   day earlier. Others from 2101 to 2300 may also differ by one day if the rotation is not as predicted.
///
/// - SeeAlso: [Chinese calendar](https://en.wikipedia.org/wiki/Chinese_calendar)
public struct ChineseCalendar: ArithmeticCalendar {
	/// A year in the Chinese calendar, numbered using the year of the Gregorian calendar in which it begins.
	public typealias Year = Int

	/// A month in the Chinese calendar.
	///
	/// A month is identified by a number from `1` to `12` and whether it is a leap month. A leap month has the same
	/// number as the month it follows. Months that are not leap months can be written as integer literals:
	///
	/// ```swift
	/// ChineseCalendar.julianDayNumber(from: (2025, 6, 1))
	/// ChineseCalendar.julianDayNumber(from: (2025, .leap(6), 1))
	/// ```
	public struct Month: Hashable, Sendable {
		/// The month number.
		public var number: Int

		/// Whether the month is a leap month.
		public var isLeap: Bool

		/// Creates a month.
		///
		/// - Parameters:
		///   - number: A month number.
		///   - isLeap: Whether the month is a leap month.
		public init(_ number: Int, isLeap: Bool = false) {
			self.number = number
			self.isLeap = isLeap
		}

		/// Returns the leap month following the month with the specified number.
		///
		/// - Parameter number: A month number.
		///
		/// - Returns: The leap month.
		public static func leap(_ number: Int) -> Month {
			Month(number, isLeap: true)
		}
	}

	/// A day in the Chinese calendar numbered starting from `1`.
	public typealias Day = Int

	/// A date in the Chinese calendar consisting of a year, month, and day.
	public typealias DateType = (year: Year, month: Month, day: Day)

	/// The Julian day number of the epoch of the Chinese calendar.
	///
	/// This is the first day of year 1, which is approximate. This JDN corresponds to February 11, 1 CE in the Julian
	/// calendar.
	public static let epoch: JulianDayNumber = 1721465

	/// The earliest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.min`.
	public static let earliestDate: DateType = date(fromJulianDayNumber: .min)

	/// The latest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.max`.
	public static let latestDate: DateType = date(fromJulianDayNumber: .max)

	/// Converts a date to a Julian day number and returns the result.
	///
	/// - Important: The date is not validated. Out-of-range months and days are carried over. A leap month that does
	///   not exist is converted as the month with the same number. Converting a date before ``earliestDate`` or after
	///   ``latestDate`` is a runtime error.
	///
	///   A conversion always succeeds if the date is valid according to ``isValidDate(_:)`` and within the limits, or
	///   if every component is in the closed interval `[-1e12, 1e12]` on platforms where `Int` is 64 bits. Other
	///   conversions may fail at runtime.
	///
	/// - Parameter date: A date to convert.
	///
	/// - Returns: The Julian day number corresponding to the specified date.
	///
	/// - SeeAlso: ``date(fromJulianDayNumber:)``
	public static func julianDayNumber(from date: DateType) -> JulianDayNumber {
		let (Y, M) = normalizedYearAndMonth(year: date.year, month: date.month.number, monthsPerYear: 12)
		if Y < firstYear {
			return earlierYears.julianDayNumberFrom(year: Y, month: Month(M, isLeap: date.month.isLeap), day: date.day)
		} else if Y > lastYear {
			return laterYears.julianDayNumberFrom(year: Y, month: Month(M, isLeap: date.month.isLeap), day: date.day)
		}
		let year = tableYear(Y)
		return year.firstDay + year.daysPreceding(position: year.position(of: Month(M, isLeap: date.month.isLeap))) + date.day - 1
	}

	public static func date(fromJulianDayNumber J: JulianDayNumber) -> DateType {
		if J < firstDay {
			return earlierYears.date(fromJulianDayNumber: J)
		} else if J > lastDay {
			return laterYears.date(fromJulianDayNumber: J)
		}

		// The Chinese year begins after the reference day so the estimate is the Chinese year or the one following it
		var Y = min(firstYear + (4 * (J - firstReferenceDay) + 3) / 1461, lastYear)
		var year = tableYear(Y)
		if J < year.firstDay {
			Y -= 1
			year = tableYear(Y)
		}

		// No month is longer than 30 days so this estimate is never too large
		let dayOfYear = J - year.firstDay
		var position = dayOfYear / 30
		while position + 1 < year.numberOfMonths, year.daysPreceding(position: position + 1) <= dayOfYear {
			position += 1
		}

		let day = dayOfYear - year.daysPreceding(position: position) + 1
		if year.leapMonth == 0 || position < year.leapMonth {
			return (Y, Month(position + 1), day)
		}
		return (Y, Month(position, isLeap: position == year.leapMonth), day)
	}

	public static func isValidDate(_ date: DateType) -> Bool {
		date.day >= 1 && date.day <= numberOfDaysIn(month: date.month, year: date.year)
	}
}

extension ChineseCalendar {
	/// Returns the leap month in the specified year.
	///
	/// - Parameter Y: A year number.
	///
	/// - Returns: The leap month or `nil` if the year has no leap month.
	public static func leapMonth(inYear Y: Year) -> Month? {
		if Y < firstYear {
			return earlierYears.leapMonth(inYear: Y)
		} else if Y > lastYear {
			return laterYears.leapMonth(inYear: Y)
		}
		let month = tableYear(Y).leapMonth
		return month == 0 ? nil : .leap(month)
	}

	/// Returns the number of months in the specified year.
	///
	/// - Parameter Y: A year number.
	///
	/// - Returns: `13` if the year has a leap month and `12` otherwise.
	public static func numberOfMonths(inYear Y: Year) -> Int {
		leapMonth(inYear: Y) == nil ? 12 : 13
	}

	/// Returns the number of days in the specified year.
	///
	/// - Parameter Y: A year number.
	///
	/// - Returns: The number of days in the specified year.
	public static func numberOfDays(inYear Y: Year) -> Int {
		if Y < firstYear {
			return earlierYears.numberOfDays(inYear: Y)
		} else if Y > lastYear {
			return laterYears.numberOfDays(inYear: Y)
		}
		let year = tableYear(Y)
		return year.daysPreceding(position: year.numberOfMonths)
	}

	/// Returns the number of days in the specified month and year.
	///
	/// - Parameters:
	///   - M: A month.
	///   - Y: A year number.
	///
	/// - Returns: The number of days in the specified month or `0` if the month does not exist in the specified year.
	public static func numberOfDaysIn(month M: Month, year Y: Year) -> Int {
		guard M.number >= 1, M.number <= 12, !M.isLeap || leapMonth(inYear: Y) == M else {
			return 0
		}
		if Y < firstYear {
			return earlierYears.numberOfDaysIn(month: M, year: Y)
		} else if Y > lastYear {
			return laterYears.numberOfDaysIn(month: M, year: Y)
		}
		let year = tableYear(Y)
		let position = year.position(of: M)
		return year.daysPreceding(position: position + 1) - year.daysPreceding(position: position)
	}
}

extension ChineseCalendar.Month: Comparable {
	/// Returns `true` if a month is earlier in the year than another.
	///
	/// A leap month is later than the month with the same number.
	public static func < (lhs: Self, rhs: Self) -> Bool {
		lhs.number != rhs.number ? lhs.number < rhs.number : !lhs.isLeap && rhs.isLeap
	}
}

extension ChineseCalendar.Month: ExpressibleByIntegerLiteral {
	/// Creates a month that is not a leap month.
	public init(integerLiteral value: Int) {
		self.init(value)
	}
}

// MARK: - Table

extension ChineseCalendar {
	/// The first year in the table.
	private static let firstYear: Year = 1901

	/// The last year in the table.
	private static let lastYear: Year = 2300

	/// The Julian day number from which the first day of the first year in the table is counted.
	///
	/// This is January 1, 1901 in the Gregorian calendar. For later years the reference day advances by 1461 days every
	/// four years, so it is January 1 in the Gregorian calendar through 2100 and one or two days later through 2300.
	private static let firstReferenceDay: JulianDayNumber = 2415386

	/// The Julian day number of the first day in the table, which is February 19, 1901 in the Gregorian calendar.
	private static let firstDay: JulianDayNumber = 2415435

	/// The Julian day number of the last day in the table, which is February 9, 2301 in the Gregorian calendar.
	private static let lastDay: JulianDayNumber = 2561522

	/// A year in the table.
	private struct TableYear {
		/// The Julian day number of the first day of the year.
		let firstDay: JulianDayNumber

		/// The months having 30 days, where bit `0` is the first month of the year.
		let longMonths: UInt32

		/// The number of the leap month, or `0` if the year has no leap month.
		let leapMonth: Int

		/// The number of months in the year.
		var numberOfMonths: Int {
			leapMonth == 0 ? 12 : 13
		}

		/// Returns the number of months in the year preceding a month.
		///
		/// - Parameter M: A month with a number in the closed interval `[1, 12]`. A leap month that does not exist is
		///   treated as the month with the same number.
		///
		/// - Returns: The number of months preceding the month.
		func position(of M: Month) -> Int {
			leapMonth != 0 && M >= .leap(leapMonth) ? M.number : M.number - 1
		}

		/// Returns the number of days in the year preceding a month.
		///
		/// - Parameter position: The number of months in the year preceding the month.
		///
		/// - Returns: The number of days in the year preceding the month.
		func daysPreceding(position: Int) -> Int {
			29 * position + (longMonths & (1 << UInt32(position) - 1)).nonzeroBitCount
		}
	}

	/// Returns a year from the table.
	///
	/// - Parameter Y: A year number in the closed interval `[1901, 2300]`.
	///
	/// - Returns: The year.
	private static func tableYear(_ Y: Year) -> TableYear {
		let entry = years[Y - firstYear]
		let referenceDay = firstReferenceDay + 1461 * (Y - firstYear) / 4
		return TableYear(firstDay: referenceDay + Int(entry >> 17), longMonths: entry & 0x1fff, leapMonth: Int(entry >> 13 & 0xf))
	}

	/// The years from 1901 to 2300.
	///
	/// | Bits | Description |
	/// | --- | --- |
	/// | 0–12 | The months having 30 days, where bit `0` is the first month of the year |
	/// | 13–16 | The number of the leap month, or `0` if the year has no leap month |
	/// | 17–22 | The number of days from the reference day to the first day of the year |
	///
	/// The values were determined by calculating the times of the new moons and the times the Sun reaches multiples of
	/// 30° of ecliptic longitude using [Astronomia](https://github.com/sbooth/Astronomia), and the expression for ΔT by
	/// Stephenson, Morrison, and Hohenkerk. Days begin at midnight at 120° E from 1929 and at the meridian of Beijing
	/// in earlier years.
	///
	/// The fourth month of 1906 is the exception. It began on April 24, one day later than calculated, in the calendar
	/// used at the time.
	private static let years: [UInt32] = [
		0x620752, 0x4c0ea5, 0x38b64a, 0x5c064b, 0x440a9b, 0x309556, 0x56056a, 0x400b59, 0x2a5752, 0x500752,
		0x3adb25, 0x600b25, 0x480a4b, 0x32b4ab, 0x5802ad, 0x42056b, 0x2c4b69, 0x520da9, 0x3efd92, 0x640e92,
		0x4c0d25, 0x36ba4d, 0x5c0a56, 0x4602b6, 0x2e95b5, 0x5606d4, 0x400ea9, 0x2c5e92, 0x500e92, 0x3acd26,
		0x5e052b, 0x480a57, 0x32b2b6, 0x580b5a, 0x4406d4, 0x2e6ec9, 0x520749, 0x3cf693, 0x620a93, 0x4c052b,
		0x34ca5b, 0x5a0aad, 0x46056a, 0x309b55, 0x560ba4, 0x400b49, 0x2a5a93, 0x500a95, 0x38f52d, 0x5e0536,
		0x480aad, 0x34b5aa, 0x5805b2, 0x420da5, 0x2e7d4a, 0x540d4a, 0x3d0a95, 0x600a97, 0x4c0556, 0x36cab5,
		0x5a0ad5, 0x4606d2, 0x308ea5, 0x560ea5, 0x40064a, 0x286c97, 0x4e0a9b, 0x3af55a, 0x5e056a, 0x480b69,
		0x34b752, 0x5a0b52, 0x420b25, 0x2c964b, 0x520a4b, 0x3d14ab, 0x6002ad, 0x4a056d, 0x36cb69, 0x5c0da9,
		0x460d92, 0x309d25, 0x560d25, 0x415a4d, 0x640a56, 0x4e02b6, 0x38c5b5, 0x5e06d5, 0x480ea9, 0x34be92,
		0x5a0e92, 0x440d26, 0x2c6a56, 0x500a57, 0x3d14d6, 0x62035a, 0x4a06d5, 0x36b6c9, 0x5c0749, 0x460693,
		0x2e952b, 0x54052b, 0x3e0a5b, 0x2a555a, 0x4e056a, 0x38fb55, 0x600ba4, 0x4a0b49, 0x32ba93, 0x580a95,
		0x42052d, 0x2c8aad, 0x500ab5, 0x3d35aa, 0x6205d2, 0x4c0da5, 0x36dd4a, 0x5c0d4a, 0x460c95, 0x30952e,
		0x540556, 0x3e0ab5, 0x2a55b2, 0x5006d2, 0x38cea5, 0x5e0725, 0x48064b, 0x32ac97, 0x560cab, 0x42055a,
		0x2c6ad6, 0x520b69, 0x3d7752, 0x620b52, 0x4c0b25, 0x36da4b, 0x5a0a4b, 0x4404ab, 0x2ea55b, 0x5405ad,
		0x3e0b6a, 0x2a5b52, 0x500d92, 0x3afd25, 0x5e0d25, 0x480a55, 0x32b4ad, 0x5804b6, 0x4005b5, 0x2c6daa,
		0x520ec9, 0x3f1e92, 0x620e92, 0x4c0d26, 0x36ca56, 0x5a0a57, 0x440556, 0x2e86d5, 0x540755, 0x400749,
		0x286e93, 0x4e0693, 0x38f52b, 0x5e052b, 0x460a5b, 0x32b55a, 0x58056a, 0x420b65, 0x2c974a, 0x520b4a,
		0x3d1a95, 0x620a95, 0x4a052d, 0x34caad, 0x5a0ab5, 0x4605aa, 0x2e8ba5, 0x540da5, 0x400d4a, 0x2a7c95,
		0x4e0c96, 0x38f94e, 0x5e0556, 0x480ab5, 0x32b5b2, 0x5806d2, 0x420ea5, 0x2e8e4a, 0x50068b, 0x3b0c97,
		0x6004ab, 0x4a055b, 0x34cad6, 0x5a0b6a, 0x460752, 0x309725, 0x540b45, 0x3e0a8b, 0x28549b, 0x4e04ab,
		0x36e95b, 0x5c05ad, 0x480baa, 0x34bb52, 0x580d92, 0x420d25, 0x2c9a4b, 0x520a55, 0x3b34ad, 0x6004b6,
		0x4a06b5, 0x36cdaa, 0x5a0ec9, 0x460e92, 0x309d26, 0x560d2a, 0x3e0a56, 0x2874b6, 0x4e0556, 0x38ead5,
		0x5c0b55, 0x48074a, 0x32ae93, 0x580695, 0x40052b, 0x2a8a57, 0x500a9b, 0x3d755a, 0x60056a, 0x4a0b65,
		0x36d74a, 0x5c0b4a, 0x440b15, 0x2eb52b, 0x54054d, 0x3e0aad, 0x28556a, 0x4e05aa, 0x38eba5, 0x5e0da5,
		0x480d4a, 0x32bd15, 0x580d16, 0x42094e, 0x2a8aad, 0x500ad6, 0x3d75b4, 0x6206d2, 0x4a0ea5, 0x36ce8a,
		0x5a068b, 0x440d17, 0x2ea956, 0x52095b, 0x3e0ada, 0x2a76d4, 0x4e0754, 0x38f745, 0x5e0b45, 0x480a8b,
		0x30d52b, 0x5604ad, 0x40096b, 0x2c8b5a, 0x500daa, 0x3d5b54, 0x620da2, 0x4c0d45, 0x34da95, 0x5a0a95,
		0x44052d, 0x2eaaad, 0x520ab5, 0x3e0daa, 0x2a7da4, 0x500ea2, 0x38fd46, 0x5e0d4a, 0x480a96, 0x32d536,
		0x56055a, 0x400ad5, 0x2c96ca, 0x520752, 0x3a0ea5, 0x264d4a, 0x4a054b, 0x34ca97, 0x580aab, 0x44055a,
		0x2eaad5, 0x540b65, 0x3e0752, 0x287aa5, 0x4e0b25, 0x38fa4b, 0x5c094d, 0x460aad, 0x32d56a, 0x5805b4,
		0x400ba9, 0x2c9b52, 0x520d92, 0x3d3d25, 0x600d26, 0x4a0956, 0x34d2ad, 0x5a0ad6, 0x4406d4, 0x2e8da9,
		0x540ec9, 0x400e92, 0x286d26, 0x4c0527, 0x36ea57, 0x5c095b, 0x460ada, 0x32b6d4, 0x580754, 0x420749,
		0x2a9693, 0x500a93, 0x3b352b, 0x60052d, 0x48096d, 0x34eb6a, 0x5a0daa, 0x460ba4, 0x2ebb49, 0x540d49,
		0x3e0a95, 0x28752b, 0x4c052d, 0x370aad, 0x5c0ab5, 0x480daa, 0x32bda4, 0x580ea4, 0x420d4a, 0x2c9a95,
		0x500a96, 0x3b7536, 0x60055a, 0x4a0ad5, 0x34d6d2, 0x5a0752, 0x440ea5, 0x30b64a, 0x52064b, 0x3c0a97,
		0x287556, 0x4e055a, 0x36eb55, 0x5c0ba9, 0x480752, 0x32db25, 0x560b25, 0x400a4b, 0x2ab49b, 0x500aad,
		0x3a056a, 0x242b69, 0x4a0da9, 0x36fd52, 0x5a0d92, 0x440d25, 0x2eba4d, 0x540a56, 0x3c02b5, 0x2675ad,
		0x4e06d4, 0x390da9, 0x5c0ec9, 0x480e92, 0x32cd26, 0x560527, 0x3e0a57, 0x2a92b6, 0x500b5a, 0x3c06d4,
		0x244ea9, 0x4a0749, 0x34d693, 0x5a0a93, 0x42052b, 0x2caa5b, 0x520a6d, 0x3e056a, 0x267b55, 0x4e0ba4,
		0x38fb49, 0x5e0d49, 0x460a95, 0x30d52d, 0x56052e, 0x400aad, 0x2a956a, 0x5005b2, 0x3a0da5, 0x265d4a,
	]
}

// MARK: - Mean Calendar

extension ChineseCalendar {
	/// The calendar for years before the table.
	private static let earlierYears = MeanCalendar(firstDay: firstDay, year: firstYear, monthPhase: 3480, dayPhase: 3)

	/// The calendar for years after the table.
	private static let laterYears = MeanCalendar(firstDay: lastDay + 1, year: lastYear + 1, monthPhase: 2412, dayPhase: 0)

	/// A lunisolar calendar using the mean length of a month and the mean length of a year.
	///
	/// 49 months contain 1447 days, for a mean month of 29.530612 days. 334 years contain 4131 months, 123 of which are
	/// leap months, for a mean year of 365.242392 days.
	///
	/// Months are counted from the first month of a year on which the calendar is aligned. The regular months are
	/// counted separately, without the leap months, so 4131 months contain 4008 regular months.
	private struct MeanCalendar {
		/// The calendar repeats after 49 cycles of 334 years, or 4131 cycles of 49 months.
		private static let recurrenceCycle = (years: 16366, days: 5977557)

		/// The recurrence cycle containing the first day and the day of the cycle.
		private let dayOrigin: (cycle: Int, day: Int)

		/// The recurrence cycle containing the first year and the year of the cycle.
		private let yearOrigin: (cycle: Int, year: Int)

		/// The position of the first month in the cycle of leap months in the half-open interval `[0, 4008)`.
		private let monthPhase: Int

		/// The position of the first month in the cycle of month lengths in the half-open interval `[0, 49)`.
		private let dayPhase: Int

		/// Creates a calendar aligned on a year.
		///
		/// - Parameters:
		///   - firstDay: The Julian day number of the first day of the year.
		///   - year: The year number.
		///   - monthPhase: The position of the first month in the cycle of leap months.
		///   - dayPhase: The position of the first month in the cycle of month lengths.
		init(firstDay: JulianDayNumber, year: Year, monthPhase: Int, dayPhase: Int) {
			let (dayCycle, day) = firstDay.flooredQuotientAndRemainder(dividingBy: Self.recurrenceCycle.days)
			let (yearCycle, yearOfCycle) = year.flooredQuotientAndRemainder(dividingBy: Self.recurrenceCycle.years)
			self.dayOrigin = (dayCycle, day)
			self.yearOrigin = (yearCycle, yearOfCycle)
			self.monthPhase = monthPhase
			self.dayPhase = dayPhase
		}

		/// Returns the number of regular months in the cycle preceding a month, or the month it follows for a leap
		/// month.
		///
		/// - Parameter n: The number of months in the cycle preceding the month.
		///
		/// - Returns: The number of regular months.
		private func regularMonths(precedingMonth n: Int) -> Int {
			(4008 * n + monthPhase) / 4131
		}

		/// Returns the number of months in the cycle preceding a regular month.
		///
		/// - Parameter r: The number of regular months in the cycle preceding the month.
		///
		/// - Returns: The number of months, including leap months.
		private func months(precedingRegularMonth r: Int) -> Int {
			(4131 * r - monthPhase + 4007) / 4008
		}

		/// Returns the number of days in the cycle preceding a month.
		///
		/// - Parameter n: The number of months in the cycle preceding the month.
		///
		/// - Returns: The number of days.
		private func days(precedingMonth n: Int) -> Int {
			(1447 * n + dayPhase) / 49
		}

		/// Returns the recurrence cycle containing a year and the number of regular months in the cycle preceding the
		/// year.
		///
		/// - Parameter Y: A year number.
		///
		/// - Returns: The cycle, counted from the first year, and the number of regular months.
		private func cycleAndRegularMonths(precedingYear Y: Year) -> (cycle: Int, regularMonths: Int) {
			var (cycle, year) = Y.flooredQuotientAndRemainder(dividingBy: Self.recurrenceCycle.years)
			cycle -= yearOrigin.cycle
			year -= yearOrigin.year
			if year < 0 {
				cycle -= 1
				year += Self.recurrenceCycle.years
			}
			return (cycle, 12 * year)
		}

		/// Returns the number of months in the cycle preceding a month.
		///
		/// - Parameters:
		///   - r: The number of regular months in the cycle preceding the month.
		///   - isLeapMonth: Whether the month is a leap month. This is ignored if the leap month does not exist.
		///
		/// - Returns: The number of months, including leap months.
		private func months(precedingRegularMonth r: Int, isLeapMonth: Bool) -> Int {
			let n = months(precedingRegularMonth: r)
			return isLeapMonth && regularMonths(precedingMonth: n + 1) == r ? n + 1 : n
		}

		func julianDayNumberFrom(year Y: Year, month M: Month, day D: Day) -> JulianDayNumber {
			var (cycle, r) = cycleAndRegularMonths(precedingYear: Y)
			r += M.number - 1

			let J = dayOrigin.day + days(precedingMonth: months(precedingRegularMonth: r, isLeapMonth: M.isLeap)) + D - 1
			let (carry, day) = J.flooredQuotientAndRemainder(dividingBy: Self.recurrenceCycle.days)
			cycle += dayOrigin.cycle + carry

			// For negative cycles avoid overflow in the product when the result is representable
			return cycle < 0 ? (cycle + 1) * Self.recurrenceCycle.days + (day - Self.recurrenceCycle.days) : cycle * Self.recurrenceCycle.days + day
		}

		func date(fromJulianDayNumber J: JulianDayNumber) -> DateType {
			var (cycle, day) = J.flooredQuotientAndRemainder(dividingBy: Self.recurrenceCycle.days)
			cycle -= dayOrigin.cycle
			day -= dayOrigin.day
			if day < 0 {
				cycle -= 1
				day += Self.recurrenceCycle.days
			}

			// The last month beginning on or before the day
			let n = (49 * day + 48 - dayPhase) / 1447
			let r = regularMonths(precedingMonth: n)
			let (year, month) = r.quotientAndRemainder(dividingBy: 12)

			let Y = (yearOrigin.cycle + cycle) * Self.recurrenceCycle.years + yearOrigin.year + year
			return (Y, Month(month + 1, isLeap: months(precedingRegularMonth: r) < n), day - days(precedingMonth: n) + 1)
		}

		func leapMonth(inYear Y: Year) -> Month? {
			let r = cycleAndRegularMonths(precedingYear: Y).regularMonths
			guard months(precedingRegularMonth: r + 12) - months(precedingRegularMonth: r) == 13 else {
				return nil
			}
			return (1...12).first { months(precedingRegularMonth: r + $0) - months(precedingRegularMonth: r + $0 - 1) == 2 }.map(Month.leap)
		}

		func numberOfDays(inYear Y: Year) -> Int {
			let r = cycleAndRegularMonths(precedingYear: Y).regularMonths
			return days(precedingMonth: months(precedingRegularMonth: r + 12)) - days(precedingMonth: months(precedingRegularMonth: r))
		}

		func numberOfDaysIn(month M: Month, year Y: Year) -> Int {
			let r = cycleAndRegularMonths(precedingYear: Y).regularMonths + M.number - 1
			let n = months(precedingRegularMonth: r, isLeapMonth: M.isLeap)
			return days(precedingMonth: n + 1) - days(precedingMonth: n)
		}
	}
}

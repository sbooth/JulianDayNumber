//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

/// The Calendar Round used by the Maya.
///
/// A Calendar Round is a repeating cycle of 18,980 days and consists of the combination of a Tzolkʼin date and a Haabʼ
/// date.
///
/// Because the cycle repeats, a Calendar Round date corresponds to many Julian day numbers. Converting a date to
/// a Julian day number requires another Julian day number to anchor the search.
///
/// The Tzolkʼin is a 260-day calendar used for religious purposes.
///
/// A Tzolkʼin date is composed of a number from one to thirteen and a day name.
///
/// | Sequence | Tzolkʼin Day Name |
/// | ---: | --- |
/// | 1 | Imix |
/// | 2 | Ikʼ |
/// | 3 | Akʼbʼal |
/// | 4 | Kʼan |
/// | 5 | Chikchan |
/// | 6 | Kimi |
/// | 7 | Manikʼ |
/// | 8 | Lamat |
/// | 9 | Muluk |
/// | 10 | Ok |
/// | 11 | Chuwen |
/// | 12 | Ebʼ |
/// | 13 | Bʼen |
/// | 14 | Ix |
/// | 15 | Men |
/// | 16 | Kibʼ |
/// | 17 | Kabʼan |
/// | 18 | Etzʼnabʼ |
/// | 19 | Kawak |
/// | 20 | Ajaw |
///
/// The Haabʼ is a 365-day calendar used for civil purposes.
///
/// A Haabʼ date is composed of a day from zero to nineteen and a month.
///
/// | Sequence | Haabʼ Month |
/// | ---: | --- |
/// | 1 | Pop |
/// | 2 | Woʼ |
/// | 3 | Sip |
/// | 4 | Sotzʼ |
/// | 5 | Sek |
/// | 6 | Xul |
/// | 7 | Yaxkʼin |
/// | 8 | Mol |
/// | 9 | Chʼen |
/// | 10 | Yax |
/// | 11 | Sakʼ |
/// | 12 | Keh |
/// | 13 | Mak |
/// | 14 | Kʼankʼin |
/// | 15 | Muwan |
/// | 16 | Pax |
/// | 17 | Kʼayabʼ |
/// | 18 | Kumkʼu |
/// | 19 | Five unlucky days called Wayebʼ |
///
/// - SeeAlso: ``MayaLongCountCalendar``
/// - SeeAlso: [Maya calendar](https://en.wikipedia.org/wiki/Maya_calendar)
/// - SeeAlso: [Tzolkʼin](https://en.wikipedia.org/wiki/Tzolkʼin)
/// - SeeAlso: [Haabʼ](https://en.wikipedia.org/wiki/Haabʼ)
public struct MayaCalendarRound {
	/// The Julian day number of the start of the Tzolk’in cycle of the Maya calendar.
	///
	/// The Tzolk’in cycle began 159 days before the long count epoch.
	/// The Tzolk’in date at the long count epoch was 4 Ajaw.
	public static let tzolkinEpoch = MayaLongCountCalendar.epoch - 159

	/// The Julian day number of the start of the Haabʼ cycle of the Maya calendar.
	///
	/// The Haabʼ cycle began 348 days before the long count epoch.
	/// The Haabʼ date at the long count epoch was 8 Kumkʼu.
	public static let haabEpoch = MayaLongCountCalendar.epoch - 348

	/// The number of days in the cycle.
	static let numberOfDaysInCycle = 18980

	/// A Tzolk’in number from `1` to `13`.
	public typealias TzolkinNumber = Int
	/// A Tzolk’in day name from `1` to `20`.
	public typealias TzolkinDayName = Int

	/// A Haabʼ day from `0` to `19`.
	public typealias HaabDay = Int
	/// A Haabʼ month from `1` to `19`.
	public typealias HaabMonth = Int

	/// A Calendar Round date consisting of a Tzolkʼin number and day name and a Haabʼ day and month.
	public typealias DateType = (number: TzolkinNumber, name: TzolkinDayName, day: HaabDay, month: HaabMonth)

	/// Converts a Julian day number to a date and returns the result.
	///
	/// - Note: The same date recurs every 18,980 days.
	///
	/// - Parameter J: A Julian day number.
	///
	/// - Returns: The date corresponding to the specified Julian day number.
	public static func date(fromJulianDayNumber J: JulianDayNumber) -> DateType {
		// Reduce `J` before subtracting the epochs to avoid overflow
		let R = J.flooredRemainder(dividingBy: numberOfDaysInCycle)
		let T = (R - tzolkinEpoch).flooredRemainder(dividingBy: 260)
		let H = (R - haabEpoch).flooredRemainder(dividingBy: 365)

		let (number, name) = (T % 13 + 1, T % 20)
		let (month, day) = H.quotientAndRemainder(dividingBy: 20)

		return (number, name + 1, day, month + 1)
	}

	/// Returns the most recent Julian day number before the specified Julian day number having the specified date.
	///
	/// - Parameters:
	///   - date: A Calendar Round date.
	///   - J0: A Julian day number to anchor the search.
	///
	/// - Returns: The most recent Julian day number before the specified Julian day number having the specified date or
	///   `nil` if the date is invalid or the result is not representable.
	public static func julianDayNumber(from date: DateType, before J0: JulianDayNumber) -> JulianDayNumber? {
		guard let J = dayOfCycle(for: date) else {
			return nil
		}
		let R = J0.flooredRemainder(dividingBy: numberOfDaysInCycle)
		// The number of days before `J0`, from `1` to `numberOfDaysInCycle`
		let distance = numberOfDaysInCycle - (J - R).flooredRemainder(dividingBy: numberOfDaysInCycle)
		let (result, overflow) = J0.subtractingReportingOverflow(distance)
		return overflow ? nil : result
	}

	/// Returns the first Julian day number on or after the specified Julian day number having the specified date.
	///
	/// - Parameters:
	///   - date: A Calendar Round date.
	///   - J0: A Julian day number to anchor the search.
	///
	/// - Returns: The first Julian day number on or after the specified Julian day number having the specified date or
	///   `nil` if the date is invalid or the result is not representable.
	public static func julianDayNumber(from date: DateType, onOrAfter J0: JulianDayNumber) -> JulianDayNumber? {
		guard let J = dayOfCycle(for: date) else {
			return nil
		}
		let R = J0.flooredRemainder(dividingBy: numberOfDaysInCycle)
		// The number of days after `J0`, from `0` to `numberOfDaysInCycle - 1`
		let distance = (J - R).flooredRemainder(dividingBy: numberOfDaysInCycle)
		let (result, overflow) = J0.addingReportingOverflow(distance)
		return overflow ? nil : result
	}

	/// Returns `true` if the specified date is valid.
	///
	/// - Important: Not all combinations of Tzolkʼin and Haabʼ dates are valid.
	///
	/// - Parameter date: A date to check.
	///
	/// - Returns: `true` if the specified date is valid.
	public static func isValidDate(_ date: DateType) -> Bool {
		dayOfCycle(for: date) != nil
	}

	/// Returns the first nonnegative Julian day number having the specified date.
	///
	/// - Parameter date: A Calendar Round date.
	///
	/// - Returns: The first nonnegative Julian day number having the specified date or `nil` if the date is invalid.
	private static func dayOfCycle(for date: DateType) -> JulianDayNumber? {
		// The last Haabʼ month, Wayebʼ, has only five days
		guard (1...13).contains(date.number), (1...20).contains(date.name), (1...19).contains(date.month), (0..<(date.month == 19 ? 5 : 20)).contains(date.day) else {
			return nil
		}

		// The number of days into the Tzolkʼin cycle
		let T = (40 * date.number + 221 * date.name - 1).flooredRemainder(dividingBy: 260)

		// The number of days into the Haabʼ cycle
		let H = 20 * (date.month - 1) + date.day

		// Not all combinations of H and T are valid
		guard (H - T).flooredRemainder(dividingBy: 5) == 4 else {
			return nil
		}

		return (365 * T - 364 * H + 7600).flooredRemainder(dividingBy: numberOfDaysInCycle)
	}
}

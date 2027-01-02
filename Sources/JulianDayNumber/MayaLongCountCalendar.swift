//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

/// The Long Count calendar used by the Maya.
///
/// The Long Count is the principal Maya calendar for historical purposes.
///
/// A long count consists of a hierarchy of cycles.
///
/// | Cycle | Composition | Total Days | Approx. Years |
/// | --- | --- | --- | --- |
/// | Kin | | 1 | |
/// | Uinal | 20 Kin | 20 | |
/// | Tun | 18 Uinal | 360 | 0.986 |
/// | Katun | 20 Tun | 7,200 | 19.7 |
/// | Baktun | 20 Katun | 144,000 | 394.3 |
///
/// Long counts are typically written as *baktun* . *katun* . *tun* . *uinal* . *kin* with each value starting at zero.
///
/// The epoch in the Julian calendar is September 6, 3114 BCE.
///
/// - SeeAlso: ``MayaCalendarRound``
/// - SeeAlso: [Maya calendar](https://en.wikipedia.org/wiki/Maya_calendar)
/// - SeeAlso: [Mesoamerican Long Count calendar](https://en.wikipedia.org/wiki/Mesoamerican_Long_Count_calendar)
public struct MayaLongCountCalendar: ArithmeticCalendar {
	/// The Julian day number of the Goodman-Martinez-Thompson correlation constant for the Long Count.
	///
	/// This JDN corresponds to September 6, 3114 BCE in the Julian calendar.
	public static let epoch: JulianDayNumber = 584283

	/// The earliest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.min`.
	public static let earliestDate: DateType = date(fromJulianDayNumber: .min)

	/// The latest date that can be converted to a Julian day number.
	///
	/// This is the date corresponding to JDN `Int.max`.
	public static let latestDate: DateType = date(fromJulianDayNumber: .max)

	/// A kin is one day and is numbered from `0` to `19`.
	public typealias Kin = Int
	/// A uinal is 20 kin and is numbered from `0` to `17`.
	public typealias Uinal = Int
	/// A tun is 18 uinal and is numbered from `0` to `19`.
	public typealias Tun = Int
	/// A katun is 20 tun and is numbered from `0` to `19`.
	public typealias Katun = Int
	/// A baktun is 20 katun and is numbered from `0` to `19`.
	public typealias Baktun = Int

	/// A long count consisting of a baktun, katun, tun, uinal, and kin.
	public typealias DateType = (baktun: Baktun, katun: Katun, tun: Tun, uinal: Uinal, kin: Kin)

	/// The long count of the epoch when JDN 0 is treated as the epoch.
	static let longCountAtTrueEpoch: DateType = (4, 1, 3, 0, 3)

	public static func julianDayNumber(from date: DateType) -> JulianDayNumber {
		var baktun = date.baktun + longCountAtTrueEpoch.baktun
		var katun = date.katun + longCountAtTrueEpoch.katun
		var tun = date.tun + longCountAtTrueEpoch.tun
		var uinal = date.uinal + longCountAtTrueEpoch.uinal
		var kin = date.kin + longCountAtTrueEpoch.kin

		// "Denormalize" the long count cycle values to avoid overflow (when possible)
		if baktun < 0 {
			baktun += 1
			katun -= katunPerBaktun
		}
		if katun < 0 {
			katun += 1
			tun -= tunPerKatun
		}
		if tun < 0 {
			tun += 1
			uinal -= uinalPerTun
		}
		if uinal < 0 {
			uinal += 1
			kin -= kinPerUinal
		}

		return (((baktun * katunPerBaktun + katun) * tunPerKatun + tun) * uinalPerTun + uinal) * kinPerUinal + kin
	}

	public static func date(fromJulianDayNumber J: JulianDayNumber) -> DateType {
		var baktun, katun, tun, uinal, kin: Int

		// Compute the long count cycle values
		(uinal, kin) = J.flooredQuotientAndRemainder(dividingBy: kinPerUinal)
		(tun, uinal) = uinal.flooredQuotientAndRemainder(dividingBy: uinalPerTun)
		(katun, tun) = tun.flooredQuotientAndRemainder(dividingBy: tunPerKatun)
		(baktun, katun) = katun.flooredQuotientAndRemainder(dividingBy: katunPerBaktun)

		// Correct for the epoch
		kin -= longCountAtTrueEpoch.kin
		uinal -= longCountAtTrueEpoch.uinal
		tun -= longCountAtTrueEpoch.tun
		katun -= longCountAtTrueEpoch.katun
		baktun -= longCountAtTrueEpoch.baktun

		// "Normalize" the cycle values
		if kin < 0 {
			kin += kinPerUinal
			uinal -= 1
		}
		if uinal < 0 {
			uinal += uinalPerTun
			tun -= 1
		}
		if tun < 0 {
			tun += tunPerKatun
			katun -= 1
		}
		if katun < 0 {
			katun += katunPerBaktun
			baktun -= 1
		}

		return (baktun, katun, tun, uinal, kin)
	}

	public static func isValidDate(_ date: DateType) -> Bool {
		// TODO: Determine the acceptable range of Baktun
		/*abs(date.baktun) <= X &&*/ date.katun >= 0 && date.katun <= 19 && date.tun >= 0 && date.tun <= 19 && date.uinal >= 0 && date.uinal <= 17 && date.kin >= 0 && date.kin <= 19
	}
}

// Maya long count cycle lengths

/// One uinal is composed of 20 kin.
private let kinPerUinal = 20
/// One tun is composed of 18 uinal.
private let uinalPerTun = 18
/// One katun is composed of 20 tun.
private let tunPerKatun = 20
/// One baktun is composed of 20 katun.
private let katunPerBaktun = 20

extension MayaLongCountCalendar {
	/// Returns the Lord of the Night for a given uinal and kin.
	///
	/// The Lord of the Night is a nine-day cycle conventionally labeled G1 through G9.
	///
	/// The Lord of the Night at the long count epoch was G9.
	///
	/// - Parameters:
	///   - uinal: A uinal number.
	///   - kin: A kin number.
	///
	/// - Returns: The Lord of the Night corresponding to the specified uinal and kin.
	public static func lordOfTheNightFrom(uinal: Uinal, kin: Kin) -> Int {
		(20 * uinal + kin + 8) % 9 + 1
	}
}

//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Testing
@testable import JulianDayNumber

@Suite struct MayaLongCountCalendarTests {
	@Test func epoch() {
		#expect(MayaLongCountCalendar.julianDayNumber(from: (0, 0, 0, 0, 0)) == MayaLongCountCalendar.epoch)
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: MayaLongCountCalendar.epoch) == (0, 0, 0, 0, 0))
	}

	@Test func dateValidation() {
		#expect(MayaLongCountCalendar.isValidDate((0, 0, 0, 0, 19)))
		#expect(!MayaLongCountCalendar.isValidDate((0, 0, 0, 0, 20)))
		#expect(MayaLongCountCalendar.isValidDate((0, 0, 0, 17, 0)))
		#expect(!MayaLongCountCalendar.isValidDate((0, 0, 0, 18, 0)))
		#expect(MayaLongCountCalendar.isValidDate((0, 0, 19, 0, 0)))
		#expect(!MayaLongCountCalendar.isValidDate((0, 0, 20, 0, 0)))
		#expect(MayaLongCountCalendar.isValidDate((0, 19, 0, 0, 0)))
		#expect(!MayaLongCountCalendar.isValidDate((0, 20, 0, 0, 0)))
		#expect(MayaLongCountCalendar.isValidDate((-1, 0, 0, 0, 0)))

		// December 20, 2012, the last day of the twelfth baktun
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: 2456282) == (12, 19, 19, 17, 19))
		#expect(MayaLongCountCalendar.isValidDate((12, 19, 19, 17, 19)))
	}

	@Test func longCountsAreValid() {
		for J in -200_000...800_000 {
			let date = MayaLongCountCalendar.date(fromJulianDayNumber: J)
			if !MayaLongCountCalendar.isValidDate(date) || MayaLongCountCalendar.julianDayNumber(from: date) != J {
				Issue.record("Invalid long count \(date) for JDN \(J)")
			}
		}
	}

	@Test func longCount() {
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: 584286) == (0, 0, 0, 0, 3))
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: 584285) == (0, 0, 0, 0, 2))
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: 584284) == (0, 0, 0, 0, 1))
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: 584283) == (0, 0, 0, 0, 0))
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: 584282) == (-1, 19, 19, 17, 19))
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: 584281) == (-1, 19, 19, 17, 18))
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: 584280) == (-1, 19, 19, 17, 17))

		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: 300) == (-5, 18, 17, 14, 17))
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: 3) == (-5, 18, 17, 0, 0))
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: 2) == (-5, 18, 16, 17, 19))
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: 1) == (-5, 18, 16, 17, 18))
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: 0) == (-5, 18, 16, 17, 17))
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: -1) == (-5, 18, 16, 17, 16))
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: -2) == (-5, 18, 16, 17, 15))
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: -3) == (-5, 18, 16, 17, 14))
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: -300) == (-5, 18, 16, 2, 17))

		#expect(MayaLongCountCalendar.julianDayNumber(from: (0, 0, 0, 0, 0)) == 584283)

		#expect(MayaLongCountCalendar.julianDayNumber(from: (0, 0, 0, -1, 19)) == MayaLongCountCalendar.julianDayNumber(from: (0, 0, -1, 17, 19)))
	}

	@Test func lordOfTheNight() {
		#expect(MayaLongCountCalendar.lordOfTheNightFrom(uinal: 0, kin: 0) == 9)
		#expect(MayaLongCountCalendar.lordOfTheNightFrom(uinal: 0, kin: 7) == 7)
		#expect(MayaLongCountCalendar.lordOfTheNightFrom(uinal: 17, kin: 19) == 8)
	}

	@Test func limits() {
		#expect(MayaLongCountCalendar.julianDayNumber(from: (-2535, 5, 12, 2, 5)) == -364415352)
		#expect(MayaLongCountCalendar.julianDayNumber(from: (-254, 10, 12, 2, 5)) == -35915352)
		#expect(MayaLongCountCalendar.julianDayNumber(from: (0, 0, 0, 0, -3649635)) == -3065352)
		#expect(MayaLongCountCalendar.julianDayNumber(from: (0, 0, 0, 0, 3649635)) == 4233918)
		#expect(MayaLongCountCalendar.julianDayNumber(from: (253, 9, 7, 15, 15)) == 37083918)
		#expect(MayaLongCountCalendar.julianDayNumber(from: (2534, 14, 7, 15, 15)) == 365583918)

		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: -364415352) == (-2535, 5, 12, 2, 5))
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: -35915352) == (-254, 10, 12, 2, 5))
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: -3065352) == (-26, 13, 2, 2, 5))
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: 4233918) == (25, 6, 17, 15, 15))
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: 37083918) == (253, 9, 7, 15, 15))
		#expect(MayaLongCountCalendar.date(fromJulianDayNumber: 365583918) == (2534, 14, 7, 15, 15))
	}

	@Test func arithmeticLimits() {
		for offset in 0..<1000 {
			for J in [.min + offset, .max - offset] {
				let date = MayaLongCountCalendar.date(fromJulianDayNumber: J)
				if MayaLongCountCalendar.julianDayNumber(from: date) != J || !MayaLongCountCalendar.isValidDate(date) {
					Issue.record("Incorrect date \(date) for JDN \(J)")
				}
			}
		}
	}
}

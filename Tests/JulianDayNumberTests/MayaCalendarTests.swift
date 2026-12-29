//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Testing
@testable import JulianDayNumber

@Suite struct MayaCalendarTests {
	@Test func epoch() {
		#expect(MayaCalendar.julianDayNumberFromLongCount(baktun: 0, katun: 0, tun: 0, uinal: 0, kin: 0) == MayaCalendar.epoch)
		#expect(MayaCalendar.date(fromJulianDayNumber: MayaCalendar.epoch) == (0, 0, 0, 0, 0))
	}

	@Test func dateValidation() {
		#expect(MayaCalendar.isValidLongCount(baktun: 0, katun: 0, tun: 0, uinal: 0, kin: 19))
		#expect(!MayaCalendar.isValidLongCount(baktun: 0, katun: 0, tun: 0, uinal: 0, kin: 20))
		#expect(MayaCalendar.isValidLongCount(baktun: 0, katun: 0, tun: 0, uinal: 17, kin: 0))
		#expect(!MayaCalendar.isValidLongCount(baktun: 0, katun: 0, tun: 0, uinal: 18, kin: 0))
		#expect(MayaCalendar.isValidLongCount(baktun: 0, katun: 0, tun: 19, uinal: 0, kin: 0))
		#expect(!MayaCalendar.isValidLongCount(baktun: 0, katun: 0, tun: 20, uinal: 0, kin: 0))
		#expect(MayaCalendar.isValidLongCount(baktun: 0, katun: 19, tun: 0, uinal: 0, kin: 0))
		#expect(!MayaCalendar.isValidLongCount(baktun: 0, katun: 20, tun: 0, uinal: 0, kin: 0))
		#expect(MayaCalendar.isValidLongCount(baktun: -1, katun: 0, tun: 0, uinal: 0, kin: 0))

		// December 20, 2012, the last day of the twelfth baktun
		#expect(MayaCalendar.date(fromJulianDayNumber: 2456282) == (12, 19, 19, 17, 19))
		#expect(MayaCalendar.isValidLongCount(baktun: 12, katun: 19, tun: 19, uinal: 17, kin: 19))
	}

	@Test func longCountsAreValid() {
		for J in -200_000...800_000 {
			let date = MayaCalendar.date(fromJulianDayNumber: J)
			if !MayaCalendar.isValidDate(date) || MayaCalendar.julianDayNumber(from: date) != J {
				Issue.record("Invalid long count \(date) for JDN \(J)")
			}
		}
	}

	@Test func longCount() {
		#expect(MayaCalendar.longCountFromJulianDayNumber(584286) == (0, 0, 0, 0, 3))
		#expect(MayaCalendar.longCountFromJulianDayNumber(584285) == (0, 0, 0, 0, 2))
		#expect(MayaCalendar.longCountFromJulianDayNumber(584284) == (0, 0, 0, 0, 1))
		#expect(MayaCalendar.longCountFromJulianDayNumber(584283) == (0, 0, 0, 0, 0))
		#expect(MayaCalendar.longCountFromJulianDayNumber(584282) == (-1, 19, 19, 17, 19))
		#expect(MayaCalendar.longCountFromJulianDayNumber(584281) == (-1, 19, 19, 17, 18))
		#expect(MayaCalendar.longCountFromJulianDayNumber(584280) == (-1, 19, 19, 17, 17))

		#expect(MayaCalendar.longCountFromJulianDayNumber(300) == (-5, 18, 17, 14, 17))
		#expect(MayaCalendar.longCountFromJulianDayNumber(3) == (-5, 18, 17, 0, 0))
		#expect(MayaCalendar.longCountFromJulianDayNumber(2) == (-5, 18, 16, 17, 19))
		#expect(MayaCalendar.longCountFromJulianDayNumber(1) == (-5, 18, 16, 17, 18))
		#expect(MayaCalendar.longCountFromJulianDayNumber(0) == (-5, 18, 16, 17, 17))
		#expect(MayaCalendar.longCountFromJulianDayNumber(-1) == (-5, 18, 16, 17, 16))
		#expect(MayaCalendar.longCountFromJulianDayNumber(-2) == (-5, 18, 16, 17, 15))
		#expect(MayaCalendar.longCountFromJulianDayNumber(-3) == (-5, 18, 16, 17, 14))
		#expect(MayaCalendar.longCountFromJulianDayNumber(-300) == (-5, 18, 16, 2, 17))

		#expect(MayaCalendar.julianDayNumberFromLongCount(baktun: 0, katun: 0, tun: 0, uinal: 0, kin: 0) == 584283)

		#expect(MayaCalendar.julianDayNumberFromLongCount(baktun: 0, katun: 0, tun: 0, uinal: -1, kin: 19) == MayaCalendar.julianDayNumberFromLongCount(baktun: 0, katun: 0, tun: -1, uinal: 17, kin: 19))
	}

	@Test func calendarRound() {
		#expect(MayaCalendar.calendarRoundFromJulianDayNumber(MayaCalendar.longCountEpoch) == (4, 20, 8, 18))
		#expect(MayaCalendar.calendarRoundFromJulianDayNumber(2460260) == (3, 17, 5, 12))

		#expect(MayaCalendar.julianDayNumberFromCalendarRound(number: 4, name: 20, day: 8, month: 18, onOrAfter: MayaCalendar.longCountEpoch) == MayaCalendar.longCountEpoch)
		#expect(MayaCalendar.julianDayNumberFromCalendarRound(number: 4, name: 20, day: 8, month: 18, before: MayaCalendar.longCountEpoch) == MayaCalendar.longCountEpoch - 18980)

		#expect(MayaCalendar.julianDayNumberFromCalendarRound(number: 1, name: 11, day: 10, month: 11) == nil)
	}

	@Test(arguments: [-5000, 0, 584283, 2400000, 2456283])
	func calendarRoundSearch(anchor: JulianDayNumber) {
		for J in anchor..<(anchor + 18980) {
			let (number, name, day, month) = MayaCalendar.calendarRoundFromJulianDayNumber(J)
			let next = MayaCalendar.julianDayNumberFromCalendarRound(number: number, name: name, day: day, month: month, onOrAfter: anchor)
			let previous = MayaCalendar.julianDayNumberFromCalendarRound(number: number, name: name, day: day, month: month, before: anchor)
			if next != J || previous != J - 18980 {
				Issue.record("Incorrect search results for JDN \(J)")
			}
		}
	}

	@Test func calendarRoundSearchLimits() {
		func before(_ round: MayaCalendar.CalendarRound, _ J0: JulianDayNumber) -> JulianDayNumber? {
			MayaCalendar.julianDayNumberFromCalendarRound(number: round.number, name: round.name, day: round.day, month: round.month, before: J0)
		}
		func onOrAfter(_ round: MayaCalendar.CalendarRound, _ J0: JulianDayNumber) -> JulianDayNumber? {
			MayaCalendar.julianDayNumberFromCalendarRound(number: round.number, name: round.name, day: round.day, month: round.month, onOrAfter: J0)
		}

		let first = MayaCalendar.calendarRoundFromJulianDayNumber(.min)
		#expect(before(first, .min + 1) == .min)
		#expect(before(first, .min) == nil)
		#expect(onOrAfter(first, .min) == .min)

		let last = MayaCalendar.calendarRoundFromJulianDayNumber(.max)
		#expect(onOrAfter(last, .max) == .max)
		#expect(before(last, .max) == .max - 18980)
		#expect(onOrAfter(MayaCalendar.calendarRoundFromJulianDayNumber(.max - 1), .max) == nil)
	}

	@Test func calendarRoundValidation() {
		// Each valid Calendar Round occurs once per cycle and all other combinations are rejected
		var count = 0
		for number in -1...15 {
			for name in -1...22 {
				for month in -1...21 {
					for day in -1...21 {
						let next = MayaCalendar.julianDayNumberFromCalendarRound(number: number, name: name, day: day, month: month, onOrAfter: 584283)
						let previous = MayaCalendar.julianDayNumberFromCalendarRound(number: number, name: name, day: day, month: month, before: 584283)
						if (next == nil) != (previous == nil) {
							Issue.record("Inconsistent results for \((number, name, day, month))")
						}
						guard let next else {
							continue
						}
						count += 1
						if MayaCalendar.calendarRoundFromJulianDayNumber(next) != (number, name, day, month) {
							Issue.record("Incorrect result for \((number, name, day, month))")
						}
					}
				}
			}
		}
		#expect(count == 18980)

		#expect(MayaCalendar.julianDayNumberFromCalendarRound(number: 14, name: 2, day: 0, month: 12) == nil)
		#expect(MayaCalendar.julianDayNumberFromCalendarRound(number: .max, name: .max, day: .max, month: .max) == nil)
	}

	@Test func calendarRoundRange() {
		#expect(MayaCalendar.calendarRoundFromJulianDayNumber(584282) == (3, 19, 7, 18))

		for J in -20_000...600_000 {
			let (number, name, day, month) = MayaCalendar.calendarRoundFromJulianDayNumber(J)
			if !(1...13).contains(number) || !(1...20).contains(name) || !(0...19).contains(day) || !(1...19).contains(month) {
				Issue.record("Calendar Round out of range for JDN \(J)")
			}
		}

		_ = MayaCalendar.calendarRoundFromJulianDayNumber(.min)
		_ = MayaCalendar.calendarRoundFromJulianDayNumber(.max)
	}

	@Test func lordOfTheNight() {
		#expect(MayaCalendar.lordOfTheNightFrom(uinal: 0, kin: 0) == 9)
		#expect(MayaCalendar.lordOfTheNightFrom(uinal: 0, kin: 7) == 7)
		#expect(MayaCalendar.lordOfTheNightFrom(uinal: 17, kin: 19) == 8)
	}

	@Test func limits() {
		#expect(MayaCalendar.julianDayNumberFromLongCount(baktun: -2535, katun: 5, tun: 12, uinal: 2, kin: 5) == -364415352)
		#expect(MayaCalendar.julianDayNumberFromLongCount(baktun: -254, katun: 10, tun: 12, uinal: 2, kin: 5) == -35915352)
		#expect(MayaCalendar.julianDayNumberFromLongCount(baktun: 0, katun: 0, tun: 0, uinal: 0, kin: -3649635) == -3065352)
		#expect(MayaCalendar.julianDayNumberFromLongCount(baktun: 0, katun: 0, tun: 0, uinal: 0, kin: 3649635) == 4233918)
		#expect(MayaCalendar.julianDayNumberFromLongCount(baktun: 253, katun: 9, tun: 7, uinal: 15, kin: 15) == 37083918)
		#expect(MayaCalendar.julianDayNumberFromLongCount(baktun: 2534, katun: 14, tun: 7, uinal: 15, kin: 15) == 365583918)

		#expect(MayaCalendar.longCountFromJulianDayNumber(-364415352) == (-2535, 5, 12, 2, 5))
		#expect(MayaCalendar.longCountFromJulianDayNumber(-35915352) == (-254, 10, 12, 2, 5))
		#expect(MayaCalendar.longCountFromJulianDayNumber(-3065352) == (-26, 13, 2, 2, 5))
		#expect(MayaCalendar.longCountFromJulianDayNumber(4233918) == (25, 6, 17, 15, 15))
		#expect(MayaCalendar.longCountFromJulianDayNumber(37083918) == (253, 9, 7, 15, 15))
		#expect(MayaCalendar.longCountFromJulianDayNumber(365583918) == (2534, 14, 7, 15, 15))
	}

	@Test func arithmeticLimits() {
		for offset in 0..<1000 {
			for J in [.min + offset, .max - offset] {
				let date = MayaCalendar.date(fromJulianDayNumber: J)
				if MayaCalendar.julianDayNumber(from: date) != J || !MayaCalendar.isValidDate(date) {
					Issue.record("Incorrect date \(date) for JDN \(J)")
				}
			}
		}
	}
}

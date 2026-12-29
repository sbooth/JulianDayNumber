//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Testing
@testable import JulianDayNumber

@Suite struct MayaCalendarRoundTests {
	@Test func conversion() {
		#expect(MayaCalendarRound.date(fromJulianDayNumber: MayaLongCountCalendar.epoch) == (4, 20, 8, 18))
		#expect(MayaCalendarRound.date(fromJulianDayNumber: 2460260) == (3, 17, 5, 12))

		#expect(MayaCalendarRound.julianDayNumber(from: (4, 20, 8, 18), onOrAfter: MayaLongCountCalendar.epoch) == MayaLongCountCalendar.epoch)
		#expect(MayaCalendarRound.julianDayNumber(from: (4, 20, 8, 18), before: MayaLongCountCalendar.epoch) == MayaLongCountCalendar.epoch - 18980)

		#expect(MayaCalendarRound.julianDayNumber(from: (1, 11, 10, 11), onOrAfter: MayaLongCountCalendar.epoch) == nil)
	}

	@Test(arguments: [-5000, 0, 584283, 2400000, 2456283])
	func search(anchor: JulianDayNumber) {
		for J in anchor..<(anchor + 18980) {
			let (number, name, day, month) = MayaCalendarRound.date(fromJulianDayNumber: J)
			let next = MayaCalendarRound.julianDayNumber(from: (number, name, day, month), onOrAfter: anchor)
			let previous = MayaCalendarRound.julianDayNumber(from: (number, name, day, month), before: anchor)
			if next != J || previous != J - 18980 {
				Issue.record("Incorrect search results for JDN \(J)")
			}
		}
	}

	@Test func searchLimits() {
		func before(_ round: MayaCalendarRound.DateType, _ J0: JulianDayNumber) -> JulianDayNumber? {
			MayaCalendarRound.julianDayNumber(from: round, before: J0)
		}
		func onOrAfter(_ round: MayaCalendarRound.DateType, _ J0: JulianDayNumber) -> JulianDayNumber? {
			MayaCalendarRound.julianDayNumber(from: round, onOrAfter: J0)
		}

		let first = MayaCalendarRound.date(fromJulianDayNumber: .min)
		#expect(before(first, .min + 1) == .min)
		#expect(before(first, .min) == nil)
		#expect(onOrAfter(first, .min) == .min)

		let last = MayaCalendarRound.date(fromJulianDayNumber: .max)
		#expect(onOrAfter(last, .max) == .max)
		#expect(before(last, .max) == .max - 18980)
		#expect(onOrAfter(MayaCalendarRound.date(fromJulianDayNumber: .max - 1), .max) == nil)
	}

	@Test func dateValidation() {
		// Each valid Calendar Round occurs once per cycle and all other combinations are rejected
		var count = 0
		for number in -1...15 {
			for name in -1...22 {
				for month in -1...21 {
					for day in -1...21 {
						let next = MayaCalendarRound.julianDayNumber(from: (number, name, day, month), onOrAfter: 584283)
						let previous = MayaCalendarRound.julianDayNumber(from: (number, name, day, month), before: 584283)
						if (next == nil) != (previous == nil) || (next != nil) != MayaCalendarRound.isValidDate((number, name, day, month)) {
							Issue.record("Inconsistent results for \((number, name, day, month))")
						}
						guard let next else {
							continue
						}
						count += 1
						if MayaCalendarRound.date(fromJulianDayNumber: next) != (number, name, day, month) {
							Issue.record("Incorrect result for \((number, name, day, month))")
						}
					}
				}
			}
		}
		#expect(count == 18980)

		#expect(MayaCalendarRound.julianDayNumber(from: (14, 2, 0, 12), onOrAfter: MayaLongCountCalendar.epoch) == nil)
		#expect(MayaCalendarRound.julianDayNumber(from: (.max, .max, .max, .max), onOrAfter: MayaLongCountCalendar.epoch) == nil)
	}

	@Test func dateRange() {
		#expect(MayaCalendarRound.date(fromJulianDayNumber: 584282) == (3, 19, 7, 18))

		for J in -20_000...600_000 {
			let (number, name, day, month) = MayaCalendarRound.date(fromJulianDayNumber: J)
			if !(1...13).contains(number) || !(1...20).contains(name) || !(0...19).contains(day) || !(1...19).contains(month) {
				Issue.record("Calendar Round out of range for JDN \(J)")
			}
		}

		_ = MayaCalendarRound.date(fromJulianDayNumber: .min)
		_ = MayaCalendarRound.date(fromJulianDayNumber: .max)
	}
}

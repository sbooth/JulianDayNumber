//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Testing
@testable import JulianDayNumber

@Suite struct BabylonianCalendarTests {
	@Test func julianDayNumber() {
		#expect(BabylonianCalendar.julianDayNumberFrom(year: 3, month: 9, day: 27) == 1608923)
		#expect(BabylonianCalendar.date(fromJulianDayNumber: 1608923) == (3, 9, 27))
	}

	@Test func epoch() {
		#expect(BabylonianCalendar.julianDayNumberFrom(year: 1, month: 1, day: 1) == BabylonianCalendar.epoch)
		#expect(BabylonianCalendar.date(fromJulianDayNumber: BabylonianCalendar.epoch) == (1, 1, 1))
	}

	@Test func lunarEclipse() {
		// The Astronomical Diaries record a lunar eclipse on 13 Ulūlu before the battle of Gaugamela, September 20, 331 BCE
		#expect(JulianCalendar.convert(year: -330, month: 9, day: 20, to: BabylonianCalendar.self) == (-19, 6, 13))
	}

	@Test func leapYear() {
		let leapYears = (1...38).filter { BabylonianCalendar.isLeapYear($0) }
		#expect(leapYears == [1, 4, 7, 9, 12, 15, 18, 20, 23, 26, 28, 31, 34, 37])
	}

	@Test func dateValidation() {
		#expect(!BabylonianCalendar.isValidDate(year: 1, month: 0, day: 1))
		#expect(!BabylonianCalendar.isValidDate(year: 1, month: 1, day: 0))
		#expect(BabylonianCalendar.isValidDate(year: 1, month: 13, day: 29))
		#expect(!BabylonianCalendar.isValidDate(year: 1, month: 14, day: 1))
		#expect(!BabylonianCalendar.isValidDate(year: 1, month: 1, day: 31))
		#expect(!BabylonianCalendar.isValidDate(year: 2, month: 13, day: 1))
	}

	@Test func consecutiveDates() {
		// Compare dates from the arithmetic with dates from counting days for more than one recurrence cycle
		var J = BabylonianCalendar.julianDayNumberFrom(year: -500, month: 1, day: 1)
		for Y in -500...3500 {
			let firstDay = J
			for M in 1...BabylonianCalendar.numberOfMonths(inYear: Y) {
				let days = BabylonianCalendar.numberOfDaysIn(month: M, year: Y)
				if days != 29 && days != 30 {
					Issue.record("Incorrect length \(days) for month \(M) of year \(Y)")
				}
				for D in 1...days {
					if BabylonianCalendar.date(fromJulianDayNumber: J) != (Y, M, D) || BabylonianCalendar.julianDayNumberFrom(year: Y, month: M, day: D) != J {
						Issue.record("Incorrect conversion for \((Y, M, D))")
					}
					J += 1
				}
			}
			if BabylonianCalendar.numberOfDays(inYear: Y) != J - firstDay {
				Issue.record("Incorrect length for year \(Y)")
			}
		}
	}

	@Test func arithmeticLimits() {
		for offset in 0..<1000 {
			for J in [.min + offset, .max - offset] {
				let date = BabylonianCalendar.date(fromJulianDayNumber: J)
				if BabylonianCalendar.julianDayNumber(from: date) != J || !BabylonianCalendar.isValidDate(date) {
					Issue.record("Incorrect date \(date) for JDN \(J)")
				}
			}
		}

		_ = BabylonianCalendar.isLeapYear(.min)
		_ = BabylonianCalendar.isLeapYear(.max)
	}
}

//
// SPDX-FileCopyrightText: 2026 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Testing
@testable import JulianDayNumber

@Suite struct RevisedJulianCalendarTests {
	@Test func epoch() {
		#expect(RevisedJulianCalendar.julianDayNumberFrom(year: 1, month: 1, day: 1) == RevisedJulianCalendar.epoch)
		#expect(JulianCalendar.julianDayNumberFrom(year: 1, month: 1, day: 3) == RevisedJulianCalendar.epoch)
	}

	@Test func leapYear() {
		// The centurial leap years from 1 to 3600
		let leapYears = stride(from: 100, through: 3600, by: 100).filter { RevisedJulianCalendar.isLeapYear($0) }
		#expect(leapYears == [200, 600, 1100, 1500, 2000, 2400, 2900, 3300])

		#expect(RevisedJulianCalendar.isLeapYear(2024))
		#expect(!RevisedJulianCalendar.isLeapYear(2026))
		#expect(!RevisedJulianCalendar.isLeapYear(0))
		#expect(RevisedJulianCalendar.isLeapYear(-300))
		#expect(RevisedJulianCalendar.isLeapYear(-700))
		#expect((1...900).filter { RevisedJulianCalendar.isLeapYear($0) }.count == 218)
	}

	@Test func gregorianAgreement() {
		// The calendars agree from March 1, 1600 to February 28, 2800
		let first = GregorianCalendar.julianDayNumberFrom(year: 1600, month: 3, day: 1)
		let last = GregorianCalendar.julianDayNumberFrom(year: 2800, month: 2, day: 28)
		for J in first...last {
			if RevisedJulianCalendar.date(fromJulianDayNumber: J) != GregorianCalendar.date(fromJulianDayNumber: J) {
				Issue.record("Calendars disagree for JDN \(J)")
			}
		}

		#expect(GregorianCalendar.convert(year: 1600, month: 2, day: 29, to: RevisedJulianCalendar.self) == (1600, 2, 28))
		#expect(GregorianCalendar.convert(year: 2800, month: 2, day: 29, to: RevisedJulianCalendar.self) == (2800, 3, 1))
	}

	@Test func consecutiveDates() {
		// Compare dates from the arithmetic with dates from counting days for two complete cycles
		var J = RevisedJulianCalendar.julianDayNumberFrom(year: -900, month: 1, day: 1)
		for Y in -900..<900 {
			for M in 1...RevisedJulianCalendar.numberOfMonths(inYear: Y) {
				for D in 1...RevisedJulianCalendar.numberOfDaysIn(month: M, year: Y) {
					if RevisedJulianCalendar.date(fromJulianDayNumber: J) != (Y, M, D) || RevisedJulianCalendar.julianDayNumberFrom(year: Y, month: M, day: D) != J {
						Issue.record("Incorrect conversion for \((Y, M, D))")
					}
					J += 1
				}
			}
		}
		#expect(J == RevisedJulianCalendar.julianDayNumberFrom(year: 900, month: 1, day: 1))
	}

	@Test func dayOfWeek() {
		// Tuesday
		#expect(RevisedJulianCalendar.dayOfWeek(forJulianDayNumber: RevisedJulianCalendar.julianDayNumberFrom(year: 2026, month: 12, day: 29)) == 3)
	}

	@Test func arithmeticLimits() {
		for offset in 0..<1000 {
			for J in [.min + offset, .max - offset] {
				let date = RevisedJulianCalendar.date(fromJulianDayNumber: J)
				if RevisedJulianCalendar.julianDayNumber(from: date) != J || !RevisedJulianCalendar.isValidDate(date) {
					Issue.record("Incorrect date \(date) for JDN \(J)")
				}
			}
		}

		_ = RevisedJulianCalendar.isLeapYear(.min)
		_ = RevisedJulianCalendar.isLeapYear(.max)
	}
}

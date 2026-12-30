//
// SPDX-FileCopyrightText: 2026 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Testing
@testable import JulianDayNumber

@Suite struct SolarHijriCalendarTests {
	@Test func epoch() {
		#expect(SolarHijriCalendar.julianDayNumberFrom(year: 1, month: 1, day: 1) == SolarHijriCalendar.epoch)
		#expect(JulianCalendar.julianDayNumberFrom(year: 622, month: 3, day: 19) == SolarHijriCalendar.epoch)
	}

	@Test func leapYear() {
		let leapYears = (1370...1412).filter { SolarHijriCalendar.isLeapYear($0) }
		#expect(leapYears == [1370, 1375, 1379, 1383, 1387, 1391, 1395, 1399, 1403, 1408, 1412])
	}

	@Test func newYear() {
		// The first day of Farvardin in the Gregorian calendar
		for (year, date) in [(1304, (1925, 3, 21)), (1357, (1978, 3, 21)), (1399, (2020, 3, 20)), (1400, (2021, 3, 21)), (1403, (2024, 3, 20)), (1404, (2025, 3, 21)), (1405, (2026, 3, 21))] {
			#expect(SolarHijriCalendar.convert(year: year, month: 1, day: 1, to: GregorianCalendar.self) == date)
		}
		#expect(GregorianCalendar.convert(year: 2026, month: 12, day: 29, to: SolarHijriCalendar.self) == (1405, 10, 8))
	}

	@Test func corrections() {
		let lateNewYears = SolarHijriCalendar.lateNewYears
		let earlyNewYears = SolarHijriCalendar.earlyNewYears
		#expect(lateNewYears == lateNewYears.sorted())
		#expect(earlyNewYears == earlyNewYears.sorted())
		// A late new year moves a leap day to the preceding year
		for Y in lateNewYears {
			#expect(SolarHijriCalendar.isLeapYear(Y - 1))
			#expect(!SolarHijriCalendar.isLeapYear(Y))
		}
		// An early new year moves a leap day from the preceding year
		for Y in earlyNewYears {
			#expect(!SolarHijriCalendar.isLeapYear(Y - 1))
			#expect(SolarHijriCalendar.isLeapYear(Y))
		}
	}

	@Test func consecutiveDates() {
		// Compare dates from the arithmetic with dates from counting days
		var J = SolarHijriCalendar.julianDayNumberFrom(year: -100, month: 1, day: 1)
		for Y in -100...3100 {
			for M in 1...SolarHijriCalendar.numberOfMonths(inYear: Y) {
				for D in 1...SolarHijriCalendar.numberOfDaysIn(month: M, year: Y) {
					if SolarHijriCalendar.date(fromJulianDayNumber: J) != (Y, M, D) || SolarHijriCalendar.julianDayNumberFrom(year: Y, month: M, day: D) != J {
						Issue.record("Incorrect conversion for \((Y, M, D))")
					}
					J += 1
				}
			}
		}
		#expect(J == SolarHijriCalendar.julianDayNumberFrom(year: 3101, month: 1, day: 1))
	}

	@Test func arithmeticLimits() {
		for offset in 0..<1000 {
			for J in [.min + offset, .max - offset] {
				let date = SolarHijriCalendar.date(fromJulianDayNumber: J)
				if SolarHijriCalendar.julianDayNumber(from: date) != J || !SolarHijriCalendar.isValidDate(date) {
					Issue.record("Incorrect date \(date) for JDN \(J)")
				}
			}
		}

		_ = SolarHijriCalendar.isLeapYear(.min)
		_ = SolarHijriCalendar.isLeapYear(.max)
	}
}

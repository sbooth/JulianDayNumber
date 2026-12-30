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

	@Test func dateValidation() {
		#expect(SolarHijriCalendar.isValidDate(year: 1400, month: 1, day: 1))
		#expect(!SolarHijriCalendar.isValidDate(year: 1400, month: 0, day: 1))
		#expect(!SolarHijriCalendar.isValidDate(year: 1400, month: 13, day: 1))
		#expect(!SolarHijriCalendar.isValidDate(year: 1400, month: 1, day: 0))
		#expect(SolarHijriCalendar.isValidDate(year: 1400, month: 6, day: 31))
		#expect(!SolarHijriCalendar.isValidDate(year: 1400, month: 6, day: 32))
		#expect(SolarHijriCalendar.isValidDate(year: 1400, month: 7, day: 30))
		#expect(!SolarHijriCalendar.isValidDate(year: 1400, month: 7, day: 31))
		// 1399 is a leap year and 1400 is a common year
		#expect(SolarHijriCalendar.isValidDate(year: 1399, month: 12, day: 30))
		#expect(!SolarHijriCalendar.isValidDate(year: 1399, month: 12, day: 31))
		#expect(SolarHijriCalendar.isValidDate(year: 1400, month: 12, day: 29))
		#expect(!SolarHijriCalendar.isValidDate(year: 1400, month: 12, day: 30))
	}

	@Test func yearLength() {
		#expect(SolarHijriCalendar.numberOfDays(inYear: 1399) == 366)
		#expect(SolarHijriCalendar.numberOfDays(inYear: 1400) == 365)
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

	@Test func correctedNewYears() {
		// The first day of Farvardin in the Gregorian calendar from persiantools 6.3.0 (https://github.com/majiidd/persiantools)
		// for years with a late or early new year and the years before and after
		let newYears = [
			// Late
			(1, (622, 3, 22)), (2, (623, 3, 22)),
			(21, (642, 3, 21)), (22, (643, 3, 22)), (23, (644, 3, 21)),
			(132, (753, 3, 21)), (133, (754, 3, 22)), (134, (755, 3, 22)),
			(293, (914, 3, 21)), (294, (915, 3, 22)), (295, (916, 3, 21)),
			(487, (1108, 3, 21)), (488, (1109, 3, 22)), (489, (1110, 3, 22)),
			(648, (1269, 3, 20)), (649, (1270, 3, 21)), (650, (1271, 3, 21)),
			(813, (1434, 3, 21)), (814, (1435, 3, 22)), (815, (1436, 3, 21)),
			(945, (1566, 3, 21)), (946, (1567, 3, 22)), (947, (1568, 3, 21)),
			// Early
			(1502, (2123, 3, 21)), (1503, (2124, 3, 20)), (1504, (2125, 3, 21)),
			(1601, (2222, 3, 21)), (1602, (2223, 3, 21)), (1603, (2224, 3, 21)),
			(1931, (2552, 3, 20)), (1932, (2553, 3, 20)), (1933, (2554, 3, 21)),
			(2059, (2680, 3, 20)), (2060, (2681, 3, 20)), (2061, (2682, 3, 21)),
			(2422, (3043, 3, 21)), (2423, (3044, 3, 20)), (2424, (3045, 3, 21)),
			(2756, (3377, 3, 20)), (2757, (3378, 3, 20)), (2758, (3379, 3, 21)),
			(2987, (3608, 3, 20)), (2988, (3609, 3, 20)), (2989, (3610, 3, 21)),
		]
		for (year, date) in newYears {
			#expect(SolarHijriCalendar.convert(year: year, month: 1, day: 1, to: GregorianCalendar.self) == date)
			#expect(GregorianCalendar.convert(year: date.0, month: date.1, day: date.2, to: SolarHijriCalendar.self) == (year, 1, 1))
		}
		// A missing correction changes only the dates in one year, so check that none are missing
		#expect(SolarHijriCalendar.lateNewYears.count == 71)
		#expect(SolarHijriCalendar.earlyNewYears.count == 78)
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

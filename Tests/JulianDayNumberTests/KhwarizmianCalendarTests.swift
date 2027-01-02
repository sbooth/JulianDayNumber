//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Testing
@testable import JulianDayNumber

@Suite struct KhwarizmianCalendarTests {
	@Test func epoch() {
		#expect(KhwarizmianCalendar.julianDayNumberFrom(year: 1, month: 1, day: 1) == KhwarizmianCalendar.epoch)
		#expect(KhwarizmianCalendar.date(fromJulianDayNumber: KhwarizmianCalendar.epoch) == (1, 1, 1))
	}

	@Test func monthLength() {
		for month in 1...12 {
			#expect(KhwarizmianCalendar.numberOfDays(inMonth: month) == 30)
		}
		#expect(KhwarizmianCalendar.numberOfDays(inMonth: 13) == 5)
	}

	@Test func yearLength() {
		#expect(KhwarizmianCalendar.numberOfDaysInYear == 365)
	}

	@Test func julianDayNumber() {
		#expect(KhwarizmianCalendar.julianDayNumberFrom(year: 1, month: 1, day: 1) == 1952068)
		#expect(KhwarizmianCalendar.date(fromJulianDayNumber: 1952068) == (1, 1, 1))
	}

	@Test func limits() {
		#expect(KhwarizmianCalendar.julianDateFrom(year: -999999, month: 1, day: 1) == -363047932.5)
		#expect(KhwarizmianCalendar.julianDateFrom(year: -99999, month: 1, day: 1) == -34547932.5)
		#expect(KhwarizmianCalendar.julianDateFrom(year: -9999, month: 1, day: 1) == -1697932.5)
		#expect(KhwarizmianCalendar.julianDateFrom(year: 9999, month: 13, day: 5) == 5601701.5)
		#expect(KhwarizmianCalendar.julianDateFrom(year: 99999, month: 13, day: 5) == 38451701.5)
		#expect(KhwarizmianCalendar.julianDateFrom(year: 999999, month: 13, day: 5) == 366951701.5)

		#expect(KhwarizmianCalendar.dateAndTime(fromJulianDate: -363047932.5) == (-999999, 1, 1, 0, 0, 0))
		#expect(KhwarizmianCalendar.dateAndTime(fromJulianDate: -34547932.5) == (-99999, 1, 1, 0, 0, 0))
		#expect(KhwarizmianCalendar.dateAndTime(fromJulianDate: -1697932.5) == (-9999, 1, 1, 0, 0, 0))
		#expect(KhwarizmianCalendar.dateAndTime(fromJulianDate: 5601701.5) == (9999, 13, 5, 0, 0, 0))
		#expect(KhwarizmianCalendar.dateAndTime(fromJulianDate: 38451701.5) == (99999, 13, 5, 0, 0, 0))
		#expect(KhwarizmianCalendar.dateAndTime(fromJulianDate: 366951701.5) == (999999, 13, 5, 0, 0, 0))
	}

	@Test func arithmeticLimits() {
		for offset in 0..<1000 {
			for J in [.min + offset, .max - offset] {
				let date = KhwarizmianCalendar.date(fromJulianDayNumber: J)
				if KhwarizmianCalendar.julianDayNumber(from: date) != J || !KhwarizmianCalendar.isValidDate(date) {
					Issue.record("Incorrect date \(date) for JDN \(J)")
				}
			}
		}
	}
}

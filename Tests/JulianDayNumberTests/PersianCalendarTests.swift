//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Testing
@testable import JulianDayNumber

@Suite struct PersianCalendarTests {
	@Test func epoch() {
		#expect(PersianCalendar.julianDayNumberFrom(year: 1, month: 1, day: 1) == PersianCalendar.epoch)
		#expect(PersianCalendar.date(fromJulianDayNumber: PersianCalendar.epoch) == (1, 1, 1))
	}

	@Test func monthLength() {
		for month in 1...8 {
			#expect(PersianCalendar.numberOfDays(inMonth: month) == 30)
		}
		#expect(PersianCalendar.numberOfDays(inMonth: 9) == 5)
		for month in 10...13 {
			#expect(PersianCalendar.numberOfDays(inMonth: month) == 30)
		}
	}

	@Test func yearLength() {
		#expect(PersianCalendar.numberOfDaysInYear == 365)
	}

	@Test func julianDayNumber() {
		#expect(PersianCalendar.julianDayNumberFrom(year: 1, month: 1, day: 1) == 1952063)
		#expect(PersianCalendar.date(fromJulianDayNumber: 1952063) == (1, 1, 1))
	}

	@Test func limits() {
		#expect(PersianCalendar.julianDateFrom(year: -999999, month: 1, day: 1) == -363047937.5)
		#expect(PersianCalendar.julianDateFrom(year: -99999, month: 1, day: 1) == -34547937.5)
		#expect(PersianCalendar.julianDateFrom(year: -9999, month: 1, day: 1) == -1697937.5)
		#expect(PersianCalendar.julianDateFrom(year: 9999, month: 13, day: 30) == 5601696.5)
		#expect(PersianCalendar.julianDateFrom(year: 99999, month: 13, day: 30) == 38451696.5)
		#expect(PersianCalendar.julianDateFrom(year: 999999, month: 13, day: 30) == 366951696.5)

		#expect(PersianCalendar.dateAndTime(fromJulianDate: -363047937.5) == (-999999, 1, 1, 0, 0, 0))
		#expect(PersianCalendar.dateAndTime(fromJulianDate: -34547937.5) == (-99999, 1, 1, 0, 0, 0))
		#expect(PersianCalendar.dateAndTime(fromJulianDate: -1697937.5) == (-9999, 1, 1, 0, 0, 0))
		#expect(PersianCalendar.dateAndTime(fromJulianDate: 5601696.5) == (9999, 13, 30, 0, 0, 0))
		#expect(PersianCalendar.dateAndTime(fromJulianDate: 38451696.5) == (99999, 13, 30, 0, 0, 0))
		#expect(PersianCalendar.dateAndTime(fromJulianDate: 366951696.5) == (999999, 13, 30, 0, 0, 0))
	}

	@Test func arithmeticLimits() {
		for offset in 0..<1000 {
			for J in [.min + offset, .max - offset] {
				let date = PersianCalendar.date(fromJulianDayNumber: J)
				if PersianCalendar.julianDayNumber(from: date) != J || !PersianCalendar.isValidDate(date) {
					Issue.record("Incorrect date \(date) for JDN \(J)")
				}
			}
		}
	}
}

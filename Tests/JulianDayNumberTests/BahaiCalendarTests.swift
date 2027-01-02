//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Testing
@testable import JulianDayNumber

@Suite struct BahaiCalendarTests {
	@Test func epoch() {
		#expect(BahaiCalendar.julianDayNumberFrom(year: 1, month: 1, day: 1) == BahaiCalendar.epoch)
		#expect(BahaiCalendar.date(fromJulianDayNumber: BahaiCalendar.epoch) == (1, 1, 1))
	}

	@Test func dateValidation() {
		#expect(BahaiCalendar.isValidDate(year: 1, month: 1, day: 1))
		#expect(!BahaiCalendar.isValidDate(year: 3, month: 19, day: 5))
		#expect(BahaiCalendar.isValidDate(year: 4, month: 19, day: 5))
	}

	@Test func leapYear() {
		#expect(!BahaiCalendar.isLeapYear(1))
		#expect(BahaiCalendar.isLeapYear(4))
		#expect(BahaiCalendar.isLeapYear(100))
		#expect(!BahaiCalendar.isLeapYear(750))
		#expect(BahaiCalendar.isLeapYear(900))
		#expect(BahaiCalendar.isLeapYear(1236))
		#expect(!BahaiCalendar.isLeapYear(1429))
		#expect(!BahaiCalendar.isLeapYear(-3))
		#expect(BahaiCalendar.isLeapYear(-4))
		#expect(BahaiCalendar.isLeapYear(-8))
		#expect(BahaiCalendar.isLeapYear(-100))

		for y in -500...500 {
			let isLeap = BahaiCalendar.isLeapYear(y)
			let j = BahaiCalendar.julianDayNumberFrom(year: y, month: 19, day: isLeap ? 5 : 4)
			let d = BahaiCalendar.date(fromJulianDayNumber: j)
			#expect(d.month == 19)
			#expect(d.day == (isLeap ? 5 : 4))
		}
	}

	@Test func monthCount() {
		#expect(BahaiCalendar.numberOfMonthsInYear == 20)
	}

	@Test func monthLength() {
		for month in 1...18 {
			#expect(BahaiCalendar.numberOfDaysIn(month: month, year: 1) == 19)
		}
		#expect(BahaiCalendar.numberOfDaysIn(month: 19, year: 1) == 4)
		#expect(BahaiCalendar.numberOfDaysIn(month: 20, year: 1) == 19)
		#expect(BahaiCalendar.numberOfDaysIn(month: 19, year: 2) == 4)
		#expect(BahaiCalendar.numberOfDaysIn(month: 19, year: 3) == 4)
		#expect(BahaiCalendar.numberOfDaysIn(month: 19, year: 4) == 5)
	}

	@Test func yearLength() {
		#expect(BahaiCalendar.numberOfDays(inYear: 1) == 365)
		#expect(BahaiCalendar.numberOfDays(inYear:4) == 366)
		#expect(BahaiCalendar.numberOfDays(inYear:750) == 365)
		#expect(BahaiCalendar.numberOfDays(inYear:1236) == 366)
		#expect(BahaiCalendar.numberOfDays(inYear:1600) == 366)
	}

	@Test func julianDayNumber() {
		#expect(BahaiCalendar.julianDayNumberFrom(year: 1, month: 1, day: 1) == 2394647)
	}

	@Test func limits() {
		#expect(BahaiCalendar.julianDateFrom(year: -999999, month: 1, day: 1) == -362847853.5)
		#expect(BahaiCalendar.julianDateFrom(year: -99999, month: 1, day: 1) == -34129603.5)
		#expect(BahaiCalendar.julianDateFrom(year: -9999, month: 1, day: 1) == -1257778.5)
		#expect(BahaiCalendar.julianDateFrom(year: 9999, month: 20, day: 19) == 6046704.5)
		#expect(BahaiCalendar.julianDateFrom(year: 99999, month: 20, day: 19) == 38918529.5)
		#expect(BahaiCalendar.julianDateFrom(year: 999999, month: 20, day: 19) == 367636779.5)

		#expect(BahaiCalendar.dateAndTime(fromJulianDate: -362847853.5) == (-999999, 1, 1, 0, 0, 0))
		#expect(BahaiCalendar.dateAndTime(fromJulianDate: -34129603.5) == (-99999, 1, 1, 0, 0, 0))
		#expect(BahaiCalendar.dateAndTime(fromJulianDate: -1257778.5) == (-9999, 1, 1, 0, 0, 0))
		#expect(BahaiCalendar.dateAndTime(fromJulianDate: 6046704.5) == (9999, 20, 19, 0, 0, 0))
		#expect(BahaiCalendar.dateAndTime(fromJulianDate: 38918529.5) == (99999, 20, 19, 0, 0, 0))
		#expect(BahaiCalendar.dateAndTime(fromJulianDate: 367636779.5) == (999999, 20, 19, 0, 0, 0))
	}

	@Test func arithmeticLimits() {
		for offset in 0..<1000 {
			for J in [.min + offset, .max - offset] {
				let date = BahaiCalendar.date(fromJulianDayNumber: J)
				if BahaiCalendar.julianDayNumber(from: date) != J || !BahaiCalendar.isValidDate(date) {
					Issue.record("Incorrect date \(date) for JDN \(J)")
				}
			}
		}

		_ = BahaiCalendar.isLeapYear(.min)
		_ = BahaiCalendar.isLeapYear(.max)
	}
}

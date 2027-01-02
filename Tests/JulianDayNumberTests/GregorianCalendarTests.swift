//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Testing
@testable import JulianDayNumber

@Suite struct GregorianCalendarTests {
	@Test func epoch() {
		#expect(GregorianCalendar.julianDayNumberFrom(year: 1, month: 1, day: 1) == GregorianCalendar.epoch)
		#expect(GregorianCalendar.date(fromJulianDayNumber: GregorianCalendar.epoch) == (1, 1, 1))
	}

	@Test func dateValidation() {
		#expect(GregorianCalendar.isValidDate(year: 1600, month: 2, day: 29))
		#expect(!GregorianCalendar.isValidDate(year: 1700, month: 2, day: 29))
	}

	@Test func leapYear() {
		#expect(GregorianCalendar.isLeapYear(4))
		#expect(!GregorianCalendar.isLeapYear(100))
		#expect(GregorianCalendar.isLeapYear(1600))
		#expect(!GregorianCalendar.isLeapYear(1700))
		#expect(!GregorianCalendar.isLeapYear(1800))
		#expect(!GregorianCalendar.isLeapYear(1900))
		#expect(GregorianCalendar.isLeapYear(2000))
		#expect(!GregorianCalendar.isLeapYear(2100))
		#expect(GregorianCalendar.isLeapYear(2400))
		#expect(!GregorianCalendar.isLeapYear(-3))
		#expect(GregorianCalendar.isLeapYear(-4))
		#expect(GregorianCalendar.isLeapYear(-8))
		#expect(!GregorianCalendar.isLeapYear(-100))

		for y in 1583...2500 {
			let isLeap = GregorianCalendar.isLeapYear(y)
			let j = GregorianCalendar.julianDayNumberFrom(year: y, month: 2, day: isLeap ? 29 : 28)
			let d = GregorianCalendar.date(fromJulianDayNumber: j)
			#expect(d.month == 2)
			#expect(d.day == (isLeap ? 29 : 28))
		}
	}

	@Test func monthCount() {
		#expect(GregorianCalendar.numberOfMonthsInYear == 12)
	}

	@Test func monthLength() {
		#expect(GregorianCalendar.numberOfDaysIn(month: 2, year: 1600) == 29)
		#expect(GregorianCalendar.numberOfDaysIn(month: 2, year: 1700) == 28)
	}

	@Test func yearLength() {
		#expect(GregorianCalendar.numberOfDays(inYear: 4) == 366)
		#expect(GregorianCalendar.numberOfDays(inYear: 1581) == 365)
		#expect(GregorianCalendar.numberOfDays(inYear: 1582) == 365)
		#expect(GregorianCalendar.numberOfDays(inYear: 1583) == 365)
		#expect(GregorianCalendar.numberOfDays(inYear: 1600) == 366)

		var sum = 0
		for m in 1 ... 12 {
			sum += GregorianCalendar.numberOfDaysIn(month: m, year: 1961)
		}

		let jan1 = GregorianCalendar.julianDayNumberFrom(year: 1961, month: 1, day: 1)
		let dec31 = GregorianCalendar.julianDayNumberFrom(year: 1961, month: 12, day: 31)

		#expect(GregorianCalendar.numberOfDays(inYear: 1961) == sum)
		#expect(sum == (dec31 - jan1 + 1))
	}

	@Test func dayOfWeek() {
		#expect(GregorianCalendar.dayOfWeek(forJulianDayNumber: GregorianCalendar.epoch) == 2)
		#expect(GregorianCalendar.dayOfWeek(forJulianDayNumber: GregorianCalendar.epoch) == GregorianCalendar.dayOfWeekFrom(year: 1, month: 1, day: 1))
		#expect(GregorianCalendar.dayOfWeekFrom(year: -1, month: 1, day: 1) == 6)
		#expect(GregorianCalendar.dayOfWeekFrom(year: -1, month: 12, day: 31) == 6)
		#expect(GregorianCalendar.dayOfWeekFrom(year: 0, month: 1, day: 1) == 7)
		#expect(GregorianCalendar.dayOfWeekFrom(year: 0, month: 12, day: 31) == 1)
		#expect(GregorianCalendar.dayOfWeekFrom(year: 1, month: 1, day: 1) == 2)
		#expect(GregorianCalendar.dayOfWeekFrom(year: 1, month: 12, day: 31) == 2)
		#expect(GregorianCalendar.dayOfWeek(forJulianDayNumber: -1) == GregorianCalendar.dayOfWeekFrom(year: -4713, month: 11, day: 23))
		#expect(GregorianCalendar.dayOfWeek(forJulianDayNumber: 0) == GregorianCalendar.dayOfWeekFrom(year: -4713, month: 11, day: 24))
		#expect(GregorianCalendar.dayOfWeek(forJulianDayNumber: 1) == GregorianCalendar.dayOfWeekFrom(year: -4713, month: 11, day: 25))
		// Date from Meeus (1998)
		#expect(GregorianCalendar.dayOfWeek(forJulianDayNumber: GregorianCalendar.julianDayNumberFrom(year: 1954, month: 6, day: 30)) == 4)
		#expect(GregorianCalendar.dayOfWeek(forJulianDayNumber: 2434924) == GregorianCalendar.dayOfWeekFrom(year: 1954, month: 6, day: 30))
	}

	@Test func easter() {
		// Dates from Meeus (1998)
		#expect(GregorianCalendar.easter(year: 1991) == (3, 31))
		#expect(GregorianCalendar.easter(year: 1992) == (4, 19))
		#expect(GregorianCalendar.easter(year: 1993) == (4, 11))
		#expect(GregorianCalendar.easter(year: 1954) == (4, 18))
		#expect(GregorianCalendar.easter(year: 2000) == (4, 23))
		#expect(GregorianCalendar.easter(year: 1818) == (3, 22))
	}

	@Test func julianDayNumber() {
		#expect(GregorianCalendar.julianDayNumberFrom(year: -999999, month: 1, day: 1) == -363521074)
		#expect(GregorianCalendar.julianDayNumberFrom(year: -99999, month: 1, day: 1) == -34802824)
		#expect(GregorianCalendar.julianDayNumberFrom(year: -9999, month: 1, day: 1) == -1930999)
		#expect(GregorianCalendar.julianDayNumberFrom(year: 9999, month: 12, day: 31) == 5373484)
		#expect(GregorianCalendar.julianDayNumberFrom(year: 99999, month: 12, day: 31) == 38245309)
		#expect(GregorianCalendar.julianDayNumberFrom(year: 999999, month: 12, day: 31) == 366963559)
		#expect(GregorianCalendar.julianDayNumberFrom(year: -4712, month: 1, day: 1) == 38)
		#expect(GregorianCalendar.julianDayNumberFrom(year: -4713, month: 11, day: 23) == -1)
		#expect(GregorianCalendar.julianDayNumberFrom(year: -4713, month: 11, day: 24) == 0)
		#expect(GregorianCalendar.julianDayNumberFrom(year: -4713, month: 11, day: 25) == 1)
		#expect(GregorianCalendar.julianDayNumberFrom(year: 1582, month: 10, day: 4) == 2299150)
		#expect(GregorianCalendar.julianDayNumberFrom(year: 1582, month: 10, day: 15) == 2299161)
		#expect(GregorianCalendar.julianDayNumberFrom(year: 2000, month: 1, day: 1) == 2451545)
		#expect(GregorianCalendar.julianDayNumberFrom(year: -5000, month: 1, day: 1) == -105152)

		#expect(GregorianCalendar.date(fromJulianDayNumber: -363521074) == (-999999, 1, 1))
		#expect(GregorianCalendar.date(fromJulianDayNumber: -34802824) == (-99999, 1, 1))
		#expect(GregorianCalendar.date(fromJulianDayNumber: -1930999) == (-9999, 1, 1))
		#expect(GregorianCalendar.date(fromJulianDayNumber: 5373484) == (9999, 12, 31))
		#expect(GregorianCalendar.date(fromJulianDayNumber: 38245309) == (99999, 12, 31))
		#expect(GregorianCalendar.date(fromJulianDayNumber: 366963559) == (999999, 12, 31))
		#expect(GregorianCalendar.date(fromJulianDayNumber: 38) == (-4712, 1, 1))
		#expect(GregorianCalendar.date(fromJulianDayNumber: -1) == (-4713, 11, 23))
		#expect(GregorianCalendar.date(fromJulianDayNumber: 0) == (-4713, 11, 24))
		#expect(GregorianCalendar.date(fromJulianDayNumber: 1) == (-4713, 11, 25))
		#expect(GregorianCalendar.date(fromJulianDayNumber: 2299150) == (1582, 10, 4))
		#expect(GregorianCalendar.date(fromJulianDayNumber: 2299161) == (1582, 10, 15))
		#expect(GregorianCalendar.date(fromJulianDayNumber: 2451545) == (2000, 1, 1))
		#expect(GregorianCalendar.date(fromJulianDayNumber: -105152) == (-5000, 1, 1))
	}

	@Test func limits() {
		#expect(GregorianCalendar.julianDateFrom(year: -999999, month: 1, day: 1) == -363521074.5)
		#expect(GregorianCalendar.julianDateFrom(year: -99999, month: 1, day: 1) == -34802824.5)
		#expect(GregorianCalendar.julianDateFrom(year: -9999, month: 1, day: 1) == -1930999.5)
		#expect(GregorianCalendar.julianDateFrom(year: 9999, month: 12, day: 31) == 5373483.5)
		#expect(GregorianCalendar.julianDateFrom(year: 99999, month: 12, day: 31) == 38245308.5)
		#expect(GregorianCalendar.julianDateFrom(year: 999999, month: 12, day: 31) == 366963558.5)

		#expect(GregorianCalendar.dateAndTime(fromJulianDate: -363521074.5) == (-999999, 1, 1, 0, 0, 0))
		#expect(GregorianCalendar.dateAndTime(fromJulianDate: -34802824.5) == (-99999, 1, 1, 0, 0, 0))
		#expect(GregorianCalendar.dateAndTime(fromJulianDate: -1930999.5) == (-9999, 1, 1, 0, 0, 0))
		#expect(GregorianCalendar.dateAndTime(fromJulianDate: 5373483.5) == (9999, 12, 31, 0, 0, 0))
		#expect(GregorianCalendar.dateAndTime(fromJulianDate: 38245308.5) == (99999, 12, 31, 0, 0, 0))
		#expect(GregorianCalendar.dateAndTime(fromJulianDate: 366963558.5) == (999999, 12, 31, 0, 0, 0))
	}

	@Test func arithmeticLimits() {
		for offset in 0..<1000 {
			for J in [.min + offset, .max - offset] {
				let date = GregorianCalendar.date(fromJulianDayNumber: J)
				if GregorianCalendar.julianDayNumber(from: date) != J || !GregorianCalendar.isValidDate(date) {
					Issue.record("Incorrect date \(date) for JDN \(J)")
				}
			}
		}

		// Values between Int.max / 4 and Int.max
		for J in [.max / 4 - 68568, .max / 4, .max / 2, .max - 68570] {
			#expect(GregorianCalendar.julianDayNumber(from: GregorianCalendar.date(fromJulianDayNumber: J)) == J)
		}

		_ = GregorianCalendar.isLeapYear(.min)
		_ = GregorianCalendar.isLeapYear(.max)

		_ = GregorianCalendar.dayOfWeek(forJulianDayNumber: .min)
		_ = GregorianCalendar.dayOfWeek(forJulianDayNumber: .max)
	}

	@Test func easterProleptic() {
		#expect(GregorianCalendar.easter(year: 216) == (4, 21))
		#expect(GregorianCalendar.easter(year: 222) == (4, 14))

		for Y in -1000...1600 {
			let (M, D) = GregorianCalendar.easter(year: Y)
			#expect(GregorianCalendar.dayOfWeek(forJulianDayNumber: GregorianCalendar.julianDayNumberFrom(year: Y, month: M, day: D)) == 1)
			#expect((M, D) == GregorianCalendar.easter(year: Y + 5700000))
		}
	}
}

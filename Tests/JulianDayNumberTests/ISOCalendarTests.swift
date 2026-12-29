//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Testing
@testable import JulianDayNumber

@Suite struct ISOCalendarTests {
	@Test func weeksInYear() {
		#expect(ISOCalendar.isoWeeksInYear(2023) == 52)
		#expect(ISOCalendar.isoWeeksInYear(2020) == 53)
		#expect(ISOCalendar.isoWeeksInYear(2026) == 53)
	}

	@Test func dayOfWeek() {
		#expect(ISOCalendar.isoWeekdayFrom(year: 2023, month: 11, day: 13) == 1)
		#expect(ISOCalendar.isoWeekdayFrom(year: 2023, month: 11, day: 14) == 2)
		#expect(ISOCalendar.isoWeekdayFrom(year: 2023, month: 11, day: 15) == 3)
		#expect(ISOCalendar.isoWeekdayFrom(year: 2023, month: 11, day: 16) == 4)
		#expect(ISOCalendar.isoWeekdayFrom(year: 2023, month: 11, day: 17) == 5)
		#expect(ISOCalendar.isoWeekdayFrom(year: 2023, month: 11, day: 18) == 6)
		#expect(ISOCalendar.isoWeekdayFrom(year: 2023, month: 11, day: 19) == 7)
	}

	@Test func dateFrom() {
		#expect(ISOCalendar.isoDateFrom(year: 2023, month: 11, day: 16) == (2023, 46, 4))
		#expect(ISOCalendar.dateFromISO(year: 2023, week: 46, weekday: 4) == (2023, 11, 16))

		#expect(ISOCalendar.isoDateFrom(year: 2020, month: 12, day: 27) == (2020, 52, 7))
		#expect(ISOCalendar.isoDateFrom(year: 2020, month: 12, day: 28) == (2020, 53, 1))
		#expect(ISOCalendar.isoDateFrom(year: 2020, month: 12, day: 29) == (2020, 53, 2))
		#expect(ISOCalendar.isoDateFrom(year: 2020, month: 12, day: 30) == (2020, 53, 3))
		#expect(ISOCalendar.isoDateFrom(year: 2020, month: 12, day: 31) == (2020, 53, 4))
		#expect(ISOCalendar.isoDateFrom(year: 2021, month: 1, day: 1) == (2020, 53, 5))
		#expect(ISOCalendar.isoDateFrom(year: 2021, month: 1, day: 2) == (2020, 53, 6))
		#expect(ISOCalendar.isoDateFrom(year: 2021, month: 1, day: 3) == (2020, 53, 7))
		#expect(ISOCalendar.isoDateFrom(year: 2021, month: 1, day: 4) == (2021, 1, 1))

		#expect(ISOCalendar.dateFromISO(year: 2020, week: 52, weekday: 7) == (2020, 12, 27))
		#expect(ISOCalendar.dateFromISO(year: 2020, week: 53, weekday: 1) == (2020, 12, 28))
		#expect(ISOCalendar.dateFromISO(year: 2020, week: 53, weekday: 2) == (2020, 12, 29))
		#expect(ISOCalendar.dateFromISO(year: 2020, week: 53, weekday: 3) == (2020, 12, 30))
		#expect(ISOCalendar.dateFromISO(year: 2020, week: 53, weekday: 4) == (2020, 12, 31))
		#expect(ISOCalendar.dateFromISO(year: 2020, week: 53, weekday: 5) == (2021, 1, 1))
		#expect(ISOCalendar.dateFromISO(year: 2020, week: 53, weekday: 6) == (2021, 1, 2))
		#expect(ISOCalendar.dateFromISO(year: 2020, week: 53, weekday: 7) == (2021, 1, 3))
		#expect(ISOCalendar.dateFromISO(year: 2021, week: 1, weekday: 1) == (2021, 1, 4))
	}

	@Test func julianDayNumber() {
		#expect(ISOCalendar.julianDayNumber(from: (2023, 46, 4)) == 2460265)
		#expect(ISOCalendar.date(fromJulianDayNumber: 2460265) == (2023, 46, 4))
	}

	@Test func thursdayRule() {
		// An ISO week belongs to the year containing its Thursday
		for J in 1_400_000...2_000_000 {
			let weekday = J % 7 + 1
			let thursday = J - weekday + 4
			let year = GregorianCalendar.date(fromJulianDayNumber: thursday).year
			let week = (thursday - GregorianCalendar.julianDayNumberFrom(year: year, month: 1, day: 1)) / 7 + 1

			let date = ISOCalendar.date(fromJulianDayNumber: J)
			if date != (year, week, weekday) || !ISOCalendar.isValidDate(date) || ISOCalendar.julianDayNumber(from: date) != J {
				Issue.record("Incorrect ISO date \(date) for JDN \(J)")
			}
		}
	}

	@Test func arithmeticLimits() {
		for offset in 0..<1000 {
			for J in [.min + offset, .max - offset] {
				let date = ISOCalendar.date(fromJulianDayNumber: J)
				if ISOCalendar.julianDayNumber(from: date) != J || !ISOCalendar.isValidDate(date) {
					Issue.record("Incorrect date \(date) for JDN \(J)")
				}
			}
		}
	}
}

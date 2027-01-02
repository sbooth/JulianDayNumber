//
// SPDX-FileCopyrightText: 2027 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Testing
@testable import JulianDayNumber

@Suite struct ArithmeticCalendarJulianDateTests {
	@Test func iso() {
		// January 1, 2027 is a Friday
		#expect(ISOCalendar.julianDate(from: (2026, 53, 5)) == 2461406.5)
		#expect(ISOCalendar.julianDate(from: (2026, 53, 5), dayFraction: 0.75) == 2461407.25)
		#expect(ISOCalendar.dateAndDayFraction(fromJulianDate: 2461407.25).date == (2026, 53, 5))
		#expect(ISOCalendar.dateAndDayFraction(fromJulianDate: 2461407.25).dayFraction == 0.75)
	}

	@Test func mayaLongCount() {
		let epoch = MayaLongCountCalendar.julianDate(from: (0, 0, 0, 0, 0))
		#expect(epoch == JulianDate(MayaLongCountCalendar.epoch) - 0.5)
		#expect(MayaLongCountCalendar.dateAndDayFraction(fromJulianDate: epoch).date == (0, 0, 0, 0, 0))
		#expect(MayaLongCountCalendar.dateAndDayFraction(fromJulianDate: epoch + 1.75).date == (0, 0, 0, 0, 1))
		#expect(MayaLongCountCalendar.dateAndDayFraction(fromJulianDate: epoch + 1.75).dayFraction == 0.75)
	}

	@Test func negativeJulianDates() {
		for (julianDate, J, dayFraction) in [(0.0, 0, 0.5), (-0.5, 0, 0), (-0.75, -1, 0.75), (-1.5, -1, 0), (-1.625, -2, 0.875)] {
			let result = GregorianCalendar.dateAndDayFraction(fromJulianDate: julianDate)
			#expect(result.date == GregorianCalendar.date(fromJulianDayNumber: J))
			#expect(result.dayFraction == dayFraction)
			#expect(GregorianCalendar.julianDate(from: result.date, dayFraction: result.dayFraction) == julianDate)
		}
	}

	@Test func midnight() {
		// The Julian dates immediately before, at, and after midnight
		for J in [-2_451_911, -2, -1, 0, 1, 2, 3, 4, 2_451_911] {
			let midnight = JulianDate(J) - 0.5

			let before = GregorianCalendar.dateAndDayFraction(fromJulianDate: midnight.nextDown)
			#expect(before.date == GregorianCalendar.date(fromJulianDayNumber: J - 1))
			#expect(before.dayFraction > 0.999999 && before.dayFraction < 1)

			let at = GregorianCalendar.dateAndDayFraction(fromJulianDate: midnight)
			#expect(at.date == GregorianCalendar.date(fromJulianDayNumber: J))
			#expect(at.dayFraction == 0)

			let after = GregorianCalendar.dateAndDayFraction(fromJulianDate: midnight.nextUp)
			#expect(after.date == GregorianCalendar.date(fromJulianDayNumber: J))
			#expect(after.dayFraction >= 0 && after.dayFraction < 0.000001)
		}

		// Adding 0.5 to this Julian date rounds to 1
		let (Y, M, D, h, m, s) = GregorianCalendar.dateAndTime(fromJulianDate: 0.5.nextDown)
		#expect((Y, M, D) == GregorianCalendar.date(fromJulianDayNumber: 0))
		#expect((h, m) == (23, 59))
		#expect(s > 59.999 && s < 60)
	}

	@Test func largeJulianDates() {
		// Julian dates this large are whole numbers, and adding or subtracting 0.5 rounds to another day when they are odd
		for julianDate in [0x1p52 + 1, -0x1p52 - 1] {
			guard let J = Int(exactly: julianDate) else { continue }
			let (date, dayFraction) = GregorianCalendar.dateAndDayFraction(fromJulianDate: julianDate)
			#expect(date == GregorianCalendar.date(fromJulianDayNumber: J))
			#expect(dayFraction == 0.5)
			#expect(GregorianCalendar.julianDate(from: date, dayFraction: dayFraction) == julianDate)

			let (Y, M, D, h, m, s) = GregorianCalendar.dateAndTime(fromJulianDate: julianDate)
			#expect((Y, M, D, h, m, s) == (date.year, date.month, date.day, 12, 0, 0))
			#expect(GregorianCalendar.julianDateFrom(year: Y, month: M, day: D, hour: h, minute: m, second: s) == julianDate)
			#expect(GregorianCalendar.julianDateFrom(year: Y, month: M, day: Double(D) + 0.5) == julianDate)
		}
	}

	@Test func yearMonthDay() {
		for julianDate in stride(from: -2_000_000.3, through: 4_000_000, by: 997.13) {
			let (date, dayFraction) = GregorianCalendar.dateAndDayFraction(fromJulianDate: julianDate)
			let (Y, M, D, h, m, s) = GregorianCalendar.dateAndTime(fromJulianDate: julianDate)
			#expect(date == (Y, M, D))
			#expect(abs(dayFraction * 86400 - (Double(h * 3600 + m * 60) + s)) < 1e-6)
			#expect(GregorianCalendar.julianDate(from: date, dayFraction: dayFraction) == julianDate)
		}
	}
}

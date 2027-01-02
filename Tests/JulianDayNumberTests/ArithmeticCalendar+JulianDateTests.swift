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
		// The latest time before midnight
		#expect(GregorianCalendar.dateAndDayFraction(fromJulianDate: (-0.5).nextDown).dayFraction < 1)
	}

	@Test func yearMonthDay() {
		for julianDate in stride(from: -2_000_000.3, through: 4_000_000, by: 997.13) {
			let (date, dayFraction) = GregorianCalendar.dateAndDayFraction(fromJulianDate: julianDate)
			let (Y, M, D, h, m, s) = GregorianCalendar.dateAndTimeFromJulianDate(julianDate)
			#expect(date == (Y, M, D))
			#expect(abs(dayFraction * 86400 - (Double(h * 3600 + m * 60) + s)) < 1e-6)
			#expect(GregorianCalendar.julianDate(from: date, dayFraction: dayFraction) == julianDate)
		}
	}
}

//
// SPDX-FileCopyrightText: 2026 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Testing
@testable import JulianDayNumber

@Suite struct DateRolloverTests {
	/// Returns the Julian day number for a date by carrying one year of months at a time.
	func reference<C>(_ calendar: C.Type, year: Int, month: Int, day: Int) -> JulianDayNumber where C: YearMonthDayCalendar {
		var year = year
		var month = month
		while month < 1 {
			year -= 1
			month += C.numberOfMonths(inYear: year)
		}
		while month > C.numberOfMonths(inYear: year) {
			month -= C.numberOfMonths(inYear: year)
			year += 1
		}
		return C.julianDayNumberFrom(year: year, month: month, day: 1) + day - 1
	}

	func testRollover<C>(_ calendar: C.Type) where C: YearMonthDayCalendar {
		for year in Array(-60...60) + Array(1500...1505) + Array(1570...1590) + Array(5700...5800) {
			for month in -40...40 {
				#expect(C.julianDayNumberFrom(year: year, month: month, day: 1) == reference(C.self, year: year, month: month, day: 1))
			}
			for month in 1...C.numberOfMonths(inYear: year) {
				for day in [-1000, 0, 32, 1000] {
					let isChangeover = C.self == JulianGregorianCalendar.self && (1579...1585).contains(year)
					if !isChangeover, C.julianDayNumberFrom(year: year, month: month, day: day) != reference(C.self, year: year, month: month, day: day) {
						Issue.record("Incorrect Julian day number for \((year, month, day)) in \(C.self)")
					}
				}
			}
		}
	}

	/// Tests that out-of-range components don't overflow when the result is representable.
	func testLimits<C>(_ calendar: C.Type) where C: YearMonthDayCalendar {
		let (minY, minM, minD) = C.earliestDate
		let (maxY, maxM, maxD) = C.latestDate

		// The same dates using a different year
		#expect(C.julianDayNumberFrom(year: minY, month: minM + 1, day: minD - C.numberOfDaysIn(month: minM, year: minY)) == .min)
		#expect(C.julianDayNumberFrom(year: maxY + 1, month: maxM - C.numberOfMonths(inYear: maxY), day: maxD) == .max)
	}

	// The documentation guarantees that dates with components in this range can be converted
	@Test(.enabled(if: Int.bitWidth == 64)) func componentRange() throws {
		let limit = try #require(Int(exactly: 1e12))
		let values = [-limit, -1, 0, 1, limit]

		func testComponents<C>(_ calendar: C.Type) where C: YearMonthDayCalendar {
			for year in values {
				for month in values {
					for day in values {
						let J = C.julianDayNumberFrom(year: year, month: month, day: day)
						#expect(C.julianDayNumber(from: C.date(fromJulianDayNumber: J)) == J)
					}
				}
			}
		}

		testComponents(ArmenianCalendar.self)
		testComponents(BabylonianCalendar.self)
		testComponents(BahaiCalendar.self)
		testComponents(CopticCalendar.self)
		testComponents(EgyptianCalendar.self)
		testComponents(EthiopianCalendar.self)
		testComponents(FrenchRepublicanCalendar.self)
		testComponents(GregorianCalendar.self)
		testComponents(HebrewCalendar.self)
		testComponents(IslamicCalendar.self)
		testComponents(JulianCalendar.self)
		testComponents(JulianGregorianCalendar.self)
		testComponents(KhwarizmianCalendar.self)
		testComponents(MacedonianCalendar.self)
		testComponents(PersianCalendar.self)
		testComponents(RevisedJulianCalendar.self)
		testComponents(SakaCalendar.self)
		testComponents(SolarHijriCalendar.self)
		testComponents(SyrianCalendar.self)

		for a in values {
			for b in values {
				for c in values {
					let J = ISOCalendar.julianDayNumber(from: (a, b, c))
					#expect(ISOCalendar.julianDayNumber(from: ISOCalendar.date(fromJulianDayNumber: J)) == J)
					for isLeap in [false, true] {
						let J = ChineseCalendar.julianDayNumber(from: (a, ChineseCalendar.Month(b, isLeap: isLeap), c))
						#expect(ChineseCalendar.julianDayNumber(from: ChineseCalendar.date(fromJulianDayNumber: J)) == J)
					}
				}
			}
			let J = MayaLongCountCalendar.julianDayNumber(from: (a, a, a, a, a))
			#expect(MayaLongCountCalendar.julianDayNumber(from: MayaLongCountCalendar.date(fromJulianDayNumber: J)) == J)
		}
	}

	@Test func rollover() {
		testRollover(ArmenianCalendar.self)
		testRollover(BabylonianCalendar.self)
		testRollover(BahaiCalendar.self)
		testRollover(CopticCalendar.self)
		testRollover(EgyptianCalendar.self)
		testRollover(EthiopianCalendar.self)
		testRollover(FrenchRepublicanCalendar.self)
		testRollover(GregorianCalendar.self)
		testRollover(HebrewCalendar.self)
		testRollover(IslamicCalendar.self)
		testRollover(JulianCalendar.self)
		testRollover(JulianGregorianCalendar.self)
		testRollover(KhwarizmianCalendar.self)
		testRollover(MacedonianCalendar.self)
		testRollover(PersianCalendar.self)
		testRollover(RevisedJulianCalendar.self)
		testRollover(SakaCalendar.self)
		testRollover(SolarHijriCalendar.self)
		testRollover(SyrianCalendar.self)
	}

	@Test func limits() {
		testLimits(ArmenianCalendar.self)
		testLimits(BabylonianCalendar.self)
		testLimits(BahaiCalendar.self)
		testLimits(CopticCalendar.self)
		testLimits(EgyptianCalendar.self)
		testLimits(EthiopianCalendar.self)
		testLimits(FrenchRepublicanCalendar.self)
		testLimits(GregorianCalendar.self)
		testLimits(HebrewCalendar.self)
		testLimits(IslamicCalendar.self)
		testLimits(JulianCalendar.self)
		testLimits(JulianGregorianCalendar.self)
		testLimits(KhwarizmianCalendar.self)
		testLimits(MacedonianCalendar.self)
		testLimits(PersianCalendar.self)
		testLimits(RevisedJulianCalendar.self)
		testLimits(SakaCalendar.self)
		testLimits(SolarHijriCalendar.self)
		testLimits(SyrianCalendar.self)
	}

	@Test func examples() {
		#expect(GregorianCalendar.julianDayNumber(from: (2026, 2, 30)) == GregorianCalendar.julianDayNumber(from: (2026, 3, 2)))
		#expect(CopticCalendar.julianDayNumber(from: (1743, 14, 1)) == CopticCalendar.julianDayNumber(from: (1744, 1, 1)))
		#expect(IslamicCalendar.julianDayNumber(from: (1448, 14, 1)) == IslamicCalendar.julianDayNumber(from: (1449, 2, 1)))
		#expect(HebrewCalendar.julianDayNumber(from: (5785, 13, 1)) == HebrewCalendar.julianDayNumber(from: (5786, 1, 1)))
		#expect(HebrewCalendar.julianDayNumber(from: (5785, 0, 1)) == HebrewCalendar.julianDayNumber(from: (5784, 13, 1)))
		#expect(SolarHijriCalendar.julianDayNumber(from: (1405, 13, 1)) == SolarHijriCalendar.julianDayNumber(from: (1406, 1, 1)))
		#expect(SolarHijriCalendar.julianDayNumber(from: (1405, 12, 30)) == SolarHijriCalendar.julianDayNumber(from: (1406, 1, 1)))
		#expect(JulianGregorianCalendar.julianDayNumber(from: (1583, -3, 1)) == JulianCalendar.julianDayNumber(from: (1582, 9, 1)))
	}

	@Test func gregorian() {
		#expect(GregorianCalendar.dayOfWeekFrom(year: 1990, month: 13, day: 1) == GregorianCalendar.dayOfWeekFrom(year: 1991, month: 1, day: 1))
		#expect(GregorianCalendar.dayOfWeekFrom(year: 1990, month: 0, day: 1) == GregorianCalendar.dayOfWeekFrom(year: 1989, month: 12, day: 1))
		#expect(GregorianCalendar.dayOfWeekFrom(year: 1, month: 1, day: -1000) == 2)
	}

	@Test func iso() {
		#expect(ISOCalendar.julianDayNumber(from: (2026, 54, 1)) == ISOCalendar.julianDayNumber(from: (2027, 1, 1)))
		#expect(ISOCalendar.julianDayNumber(from: (2026, 0, 7)) == ISOCalendar.julianDayNumber(from: (2025, 52, 7)))
		#expect(ISOCalendar.julianDayNumber(from: (2026, 1, 8)) == ISOCalendar.julianDayNumber(from: (2026, 2, 1)))

		let (year, week, weekday) = ISOCalendar.latestDate
		#expect(ISOCalendar.julianDayNumber(from: (year, week - 1, weekday + 7)) == .max)
		#expect(ISOCalendar.julianDayNumber(from: (year + 1, week - ISOCalendar.isoWeeksInYear(year), weekday)) == .max)
	}

	@Test func chinese() {
		#expect(ChineseCalendar.julianDayNumber(from: (2026, 13, 1)) == ChineseCalendar.julianDayNumber(from: (2027, 1, 1)))
		#expect(ChineseCalendar.julianDayNumber(from: (2027, 0, 1)) == ChineseCalendar.julianDayNumber(from: (2026, 12, 1)))
		#expect(ChineseCalendar.julianDayNumber(from: (2027, 1, 0)) == ChineseCalendar.julianDayNumber(from: (2026, 12, 29)))
		#expect(ChineseCalendar.julianDayNumber(from: (2024, .leap(18), 1)) == ChineseCalendar.julianDayNumber(from: (2025, .leap(6), 1)))
		// From the last year in the table to the first year after it and from the first year to the last year before it
		#expect(ChineseCalendar.julianDayNumber(from: (2300, 13, 1)) == ChineseCalendar.julianDayNumber(from: (2301, 1, 1)))
		#expect(ChineseCalendar.julianDayNumber(from: (1901, 0, 1)) == ChineseCalendar.julianDayNumber(from: (1900, 12, 1)))
	}

	@Test func mayaLongCount() {
		#expect(MayaLongCountCalendar.julianDayNumber(from: (12, 19, 19, 17, 20)) == MayaLongCountCalendar.julianDayNumber(from: (13, 0, 0, 0, 0)))
		#expect(MayaLongCountCalendar.julianDayNumber(from: (13, 0, 0, 0, -1)) == MayaLongCountCalendar.julianDayNumber(from: (12, 19, 19, 17, 19)))
	}
}

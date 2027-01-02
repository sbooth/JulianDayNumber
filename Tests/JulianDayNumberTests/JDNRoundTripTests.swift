//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Testing
@testable import JulianDayNumber

@Suite struct JDNRoundTripTests {
#if LONG_ROUND_TRIP_TEST
	let minYear = -999999
	let maxYear = 999999
#elseif MEDIUM_ROUND_TRIP_TEST
	let minYear = -99999
	let maxYear = 99999
#else
	let minYear = -9999
	let maxYear = 9999
#endif

	// `#expect` is slow when evaluated for millions of dates so only mismatches are recorded
	func testCalendar<C>(_ calendar: C.Type) where C: YearMonthDayCalendar {
		for year in minYear...maxYear {
			for month in 1...calendar.numberOfMonths(inYear: year) {
				for day in 1...calendar.numberOfDaysIn(month: month, year: year) {
					let jdn = calendar.julianDayNumberFrom(year: year, month: month, day: day)
					let (Y, M, D) = calendar.date(fromJulianDayNumber: jdn)
					if (year, month, day) != (Y, M, D) {
						Issue.record("Expected \((year, month, day)) for JDN \(jdn), got \((Y, M, D))")
						return
					}
				}
			}
		}
	}

	@Test func armenian() {
		testCalendar(ArmenianCalendar.self)
	}

	@Test func astronomical() {
		for year in minYear...maxYear {
			for month in 1...JulianGregorianCalendar.numberOfMonths(inYear: year) {
				for day in 1...JulianGregorianCalendar.numberOfDaysIn(month: month, year: year) {
					let jdn = JulianGregorianCalendar.julianDayNumberFrom(year: year, month: month, day: day)
					let (Y, M, D) = JulianGregorianCalendar.date(fromJulianDayNumber: jdn)
					// Handle Julian to Gregorian calendar changeover by ignoring the day of "nonexistent" dates
					let isNonexistent = year == 1582 && month == 10 && day > 4 && day < 15
					if year != Y || month != M || (day != D && !isNonexistent) {
						Issue.record("Expected \((year, month, day)) for JDN \(jdn), got \((Y, M, D))")
						return
					}
				}
			}
		}
	}

	@Test func babylonian() {
		testCalendar(BabylonianCalendar.self)
	}

	@Test func bahai() {
		testCalendar(BahaiCalendar.self)
	}

	@Test func chinese() {
		for year in minYear...maxYear {
			for month in ChineseCalendarTests.months(inYear: year) {
				for day in 1...ChineseCalendar.numberOfDaysIn(month: month, year: year) {
					let jdn = ChineseCalendar.julianDayNumber(from: (year, month, day))
					let date = ChineseCalendar.date(fromJulianDayNumber: jdn)
					if date != (year, month, day) {
						Issue.record("Expected \((year, month, day)), got \(date) for JDN \(jdn)")
						return
					}
				}
			}
		}
	}

	@Test func coptic() {
		testCalendar(CopticCalendar.self)
	}

	@Test func egyptian() {
		testCalendar(EgyptianCalendar.self)
	}

	@Test func ethiopian() {
		testCalendar(EthiopianCalendar.self)
	}

	@Test func frenchRepublican() {
		testCalendar(FrenchRepublicanCalendar.self)
	}

	@Test func gregorian() {
		testCalendar(GregorianCalendar.self)
	}

	@Test func hebrew() {
		testCalendar(HebrewCalendar.self)
	}

	@Test func islamic() {
		testCalendar(IslamicCalendar.self)
	}

	@Test func julian() {
		testCalendar(JulianCalendar.self)
	}

	@Test func khwarizmian() {
		testCalendar(KhwarizmianCalendar.self)
	}

	@Test func macedonian() {
		testCalendar(MacedonianCalendar.self)
	}

	@Test func maya() {
		let minJ = MayaLongCountCalendar.epoch + JulianDayNumber(minYear) * 365
		let maxJ = MayaLongCountCalendar.epoch + JulianDayNumber(maxYear) * 365
		for J in minJ...maxJ {
			let (b, k, t, u, d) = MayaLongCountCalendar.date(fromJulianDayNumber: J)
			let jdn = MayaLongCountCalendar.julianDayNumber(from: (b, k, t, u, d))
			if J != jdn {
				Issue.record("Expected JDN \(J), got \(jdn)")
				return
			}
		}
	}

	@Test func persian() {
		testCalendar(PersianCalendar.self)
	}

	@Test func revisedJulian() {
		testCalendar(RevisedJulianCalendar.self)
	}

	@Test func saka() {
		testCalendar(SakaCalendar.self)
	}

	@Test func solarHijri() {
		testCalendar(SolarHijriCalendar.self)
	}

	@Test func syrian() {
		testCalendar(SyrianCalendar.self)
	}
}

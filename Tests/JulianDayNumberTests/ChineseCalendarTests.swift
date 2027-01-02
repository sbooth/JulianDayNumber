//
// SPDX-FileCopyrightText: 2027 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Testing
@testable import JulianDayNumber

@Suite struct ChineseCalendarTests {
	/// Returns the months in a year in order.
	static func months(inYear year: ChineseCalendar.Year) -> [ChineseCalendar.Month] {
		var months = (1...12).map { ChineseCalendar.Month($0) }
		if let leapMonth = ChineseCalendar.leapMonth(inYear: year) {
			months.insert(leapMonth, at: leapMonth.number)
		}
		return months
	}

	func expect(_ date: ChineseCalendar.DateType, is gregorian: GregorianCalendar.DateType, sourceLocation: SourceLocation = #_sourceLocation) {
		let J = GregorianCalendar.julianDayNumber(from: gregorian)
		#expect(ChineseCalendar.julianDayNumber(from: date) == J, sourceLocation: sourceLocation)
		#expect(ChineseCalendar.date(fromJulianDayNumber: J) == date, sourceLocation: sourceLocation)
		#expect(ChineseCalendar.isValidDate(date), sourceLocation: sourceLocation)
	}

	@Test func epoch() {
		#expect(ChineseCalendar.julianDayNumber(from: (1, 1, 1)) == ChineseCalendar.epoch)
		#expect(ChineseCalendar.date(fromJulianDayNumber: ChineseCalendar.epoch) == (1, 1, 1))
	}

	@Test func newYear() {
		expect((1901, 1, 1), is: (1901, 2, 19))
		expect((1912, 1, 1), is: (1912, 2, 18))
		expect((1949, 1, 1), is: (1949, 1, 29))
		expect((1966, 1, 1), is: (1966, 1, 21))
		expect((1985, 1, 1), is: (1985, 2, 20))
		expect((2000, 1, 1), is: (2000, 2, 5))
		expect((2024, 1, 1), is: (2024, 2, 10))
		expect((2025, 1, 1), is: (2025, 1, 29))
		expect((2026, 1, 1), is: (2026, 2, 17))
		expect((2027, 1, 1), is: (2027, 2, 6))
		expect((2033, 1, 1), is: (2033, 1, 31))
		expect((2034, 1, 1), is: (2034, 2, 19))
		expect((2100, 1, 1), is: (2100, 2, 9))
		expect((2101, 1, 1), is: (2101, 1, 29))
		expect((2200, 1, 1), is: (2200, 2, 15))
		expect((2300, 1, 1), is: (2300, 1, 22))
		expect((2301, 1, 1), is: (2301, 2, 10))
	}

	@Test func dates() {
		// The fourth month of 1906 began one day later than calculated
		expect((1906, 3, 30), is: (1906, 4, 23))
		expect((1906, 4, 1), is: (1906, 4, 24))
		// Mid-Autumn Festival
		expect((2025, 8, 15), is: (2025, 10, 6))
		// The first leap eleventh month since 1901
		expect((2033, 11, 1), is: (2033, 11, 22))
		expect((2033, .leap(11), 1), is: (2033, 12, 22))
		expect((2033, 12, 1), is: (2034, 1, 20))
		// Months beginning close to midnight
		expect((2057, 9, 1), is: (2057, 9, 28))
		expect((2089, 8, 1), is: (2089, 9, 4))
		expect((2097, 7, 1), is: (2097, 8, 7))
	}

	@Test func leapMonths() {
		let leapMonths = [
			1903: 5, 1906: 4, 1909: 2, 1911: 6, 1914: 5, 1917: 2, 1919: 7, 1922: 5, 1925: 4, 1928: 2,
			1930: 6, 1933: 5, 1936: 3, 1938: 7, 1941: 6, 1944: 4, 1947: 2, 1949: 7, 1952: 5, 1955: 3,
			1957: 8, 1960: 6, 1963: 4, 1966: 3, 1968: 7, 1971: 5, 1974: 4, 1976: 8, 1979: 6, 1982: 4,
			1984: 10, 1987: 6, 1990: 5, 1993: 3, 1995: 8, 1998: 5, 2001: 4, 2004: 2, 2006: 7, 2009: 5,
			2012: 4, 2014: 9, 2017: 6, 2020: 4, 2023: 2, 2025: 6, 2028: 5, 2031: 3, 2033: 11, 2036: 6,
			2039: 5, 2042: 2, 2044: 7, 2047: 5, 2050: 3, 2052: 8, 2055: 6, 2058: 4, 2061: 3, 2063: 7,
			2066: 5, 2069: 4, 2071: 8, 2074: 6, 2077: 4, 2080: 3, 2082: 7, 2085: 5, 2088: 4, 2090: 8,
			2093: 6, 2096: 4, 2099: 2, 2101: 7, 2104: 5, 2107: 4, 2109: 9, 2112: 6, 2115: 4, 2118: 3,
			2120: 7, 2123: 5, 2126: 4, 2128: 11, 2131: 6, 2134: 5, 2137: 2, 2139: 7, 2142: 5, 2145: 4,
			2147: 11, 2150: 6, 2153: 5, 2156: 3, 2158: 7, 2161: 6, 2164: 4, 2166: 10, 2169: 6, 2172: 5,
			2175: 3, 2177: 7, 2180: 6, 2183: 4, 2186: 2, 2188: 6, 2191: 5, 2194: 3, 2196: 7, 2199: 6,
			2202: 4, 2204: 9, 2207: 6, 2210: 4, 2213: 3, 2215: 7, 2218: 5, 2221: 4, 2223: 9, 2226: 7,
			2229: 5, 2232: 3, 2234: 8, 2237: 5, 2240: 4, 2242: 11, 2245: 6, 2248: 5, 2251: 3, 2253: 7,
			2256: 6, 2259: 5, 2262: 1, 2264: 7, 2267: 5, 2270: 3, 2272: 8, 2275: 6, 2278: 4, 2281: 2,
			2283: 6, 2286: 5, 2289: 3, 2291: 7, 2294: 6, 2297: 4, 2300: 2,
		]
		for year in 1901...2300 {
			#expect(ChineseCalendar.leapMonth(inYear: year) == leapMonths[year].map { .leap($0) })
			#expect(ChineseCalendar.numberOfMonths(inYear: year) == (leapMonths[year] == nil ? 12 : 13))
		}
	}

	@Test func comparison() {
		#expect(ChineseCalendar.Month(6) < .leap(6))
		#expect(ChineseCalendar.Month.leap(6) < 7)
		#expect(ChineseCalendar.Month.leap(6) != 6)

		let dates: [ChineseCalendar.DateType] = [(2025, 6, 1), (2025, 6, 30), (2025, .leap(6), 1), (2025, .leap(6), 29), (2025, 7, 1), (2026, 1, 1)]
		for (earlier, later) in zip(dates, dates.dropFirst()) {
			#expect(earlier < later)
			#expect(ChineseCalendar.julianDayNumber(from: earlier) < ChineseCalendar.julianDayNumber(from: later))
		}
		#expect(ChineseCalendar.earliestDate < (1, 1, 1))
		#expect(ChineseCalendar.latestDate > (1, 1, 1))
	}

	@Test func validDates() {
		#expect(ChineseCalendar.isValidDate((2025, .leap(6), 1)))
		#expect(!ChineseCalendar.isValidDate((2025, .leap(7), 1)))
		#expect(!ChineseCalendar.isValidDate((2026, .leap(6), 1)))
		#expect(!ChineseCalendar.isValidDate((2026, 0, 1)))
		#expect(!ChineseCalendar.isValidDate((2026, 13, 1)))
		#expect(!ChineseCalendar.isValidDate((2026, 1, 0)))
		#expect(!ChineseCalendar.isValidDate((2026, 1, 31)))
		#expect(ChineseCalendar.isValidDate((2026, 1, 30)))
		#expect(ChineseCalendar.numberOfDaysIn(month: 12, year: 2026) == 29)
		#expect(!ChineseCalendar.isValidDate((2026, 12, 30)))
	}

	@Test func missingLeapMonth() {
		// A leap month that does not exist is converted as the month with the same number
		for year in [1800, 2026, 2400] {
			for month in 1...12 where ChineseCalendar.leapMonth(inYear: year) != .leap(month) {
				#expect(ChineseCalendar.julianDayNumber(from: (year, .leap(month), 5)) == ChineseCalendar.julianDayNumber(from: (year, ChineseCalendar.Month(month), 5)))
			}
		}
	}

	/// Checks that consecutive days are consecutive dates in the years in the table and the approximate years around it.
	@Test func consecutiveDays() {
		var J = ChineseCalendar.julianDayNumber(from: (1500, 1, 1))
		for year in 1500...2500 {
			let firstDay = J
			for month in Self.months(inYear: year) {
				let days = ChineseCalendar.numberOfDaysIn(month: month, year: year)
				#expect(days == 29 || days == 30)
				for day in 1...days {
					if ChineseCalendar.date(fromJulianDayNumber: J) != (year, month, day) {
						Issue.record("Expected \((year, month, day)) for JDN \(J)")
						return
					}
					J += 1
				}
			}
			#expect(ChineseCalendar.numberOfDays(inYear: year) == J - firstDay)
		}
	}

	@Test func limits() {
		for offset in 0..<1000 {
			for J in [Int.min + offset, Int.max - offset] {
				let date = ChineseCalendar.date(fromJulianDayNumber: J)
				#expect(ChineseCalendar.isValidDate(date))
				#expect(ChineseCalendar.julianDayNumber(from: date) == J)
			}
		}
	}
}

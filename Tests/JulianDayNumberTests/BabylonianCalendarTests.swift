//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Testing
@testable import JulianDayNumber

@Suite struct BabylonianCalendarTests {
	@Test func julianDayNumber() {
		#expect(BabylonianCalendar.julianDayNumberFrom(year: 1, month: 1, day: 1) == 1607558)
		#expect(BabylonianCalendar.julianDayNumberFrom(year: 3, month: 9, day: 27) == 1608529)
		#expect(BabylonianCalendar.date(fromJulianDayNumber: 1607558) == (1, 1, 1))
		#expect(BabylonianCalendar.date(fromJulianDayNumber: 1608529) == (3, 9, 27))
	}
}

//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Testing
import Foundation
@testable import JulianDayNumber

@Suite struct DateJulianDateTests {
	@Test func referenceDate() {
		#expect(Date(timeIntervalSinceReferenceDate: 0).julianDate == 2451910.5)
		#expect(Date(julianDate: 2451910.5) == Date(timeIntervalSinceReferenceDate: 0))
		#expect(Date(timeIntervalSince1970: 0).julianDate == 2440587.5)
	}

	@Test func j2000() {
		#expect(Date.j2000.timeIntervalSinceJ2000 == 0)
		#expect(Date(timeIntervalSinceReferenceDate: 0).timeIntervalSinceJ2000 == 31579264.184)
		#expect(Date(timeIntervalSinceJ2000: 31579264.184) == Date(timeIntervalSinceReferenceDate: 0))

		#expect(Date.j2000.julianDate == 2451544.9992571296)
		#expect(Date.j2000.daysSinceJ2000 == 0)
		#expect(Date(daysSinceJ2000: 0) == Date.j2000)

		// 2000-01-01 11:58:55.816 UTC
		let midnight = Date(timeIntervalSince1970: 946684800)
		#expect(abs(Date.j2000.timeIntervalSince(midnight) - 43135.816) < 1e-6)
	}

	@Test func daysSinceJ2000() {
		#expect(Date(timeInterval: 86400, since: .j2000).daysSinceJ2000 == 1)

		for days in stride(from: -36525.0, through: 36525.0, by: 97.3) {
			let date = Date(daysSinceJ2000: days)
			#expect(abs(date.daysSinceJ2000 - days) * 86400 < 1e-6)
			// The Julian date has a lower resolution
			#expect(abs(date.julianDate - 2451544.9992571296 - days) * 86400 < 1e-4)
		}
	}
}

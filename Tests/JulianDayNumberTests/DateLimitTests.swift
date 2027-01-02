//
// SPDX-FileCopyrightText: 2021 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Testing
@testable import JulianDayNumber

@Suite struct DateLimitTests {
	/// A calendar using the default implementations of `earliestDate` and `latestDate`.
	struct DayCountCalendar: ArithmeticCalendar {
		static let epoch: JulianDayNumber = 0

		static func julianDayNumber(from date: Int) -> JulianDayNumber {
			date
		}

		static func date(fromJulianDayNumber J: JulianDayNumber) -> Int {
			J
		}

		static func isValidDate(_ date: Int) -> Bool {
			true
		}
	}

	func testLimits<C>(_ calendar: C.Type) where C: ArithmeticCalendar {
		#expect(C.isValidDate(C.earliestDate))
		#expect(C.julianDayNumber(from: C.earliestDate) == .min)

		#expect(C.isValidDate(C.latestDate))
		#expect(C.julianDayNumber(from: C.latestDate) == .max)
	}

	@Test func limits() {
		testLimits(ArmenianCalendar.self)
		testLimits(JulianGregorianCalendar.self)
		testLimits(BabylonianCalendar.self)
		testLimits(BahaiCalendar.self)
		testLimits(ChineseCalendar.self)
		testLimits(CopticCalendar.self)
		testLimits(EgyptianCalendar.self)
		testLimits(EthiopianCalendar.self)
		testLimits(FrenchRepublicanCalendar.self)
		testLimits(GregorianCalendar.self)
		testLimits(HebrewCalendar.self)
		testLimits(ISOCalendar.self)
		testLimits(IslamicCalendar.self)
		testLimits(JulianCalendar.self)
		testLimits(KhwarizmianCalendar.self)
		testLimits(MacedonianCalendar.self)
		testLimits(MayaLongCountCalendar.self)
		testLimits(PersianCalendar.self)
		testLimits(RevisedJulianCalendar.self)
		testLimits(SakaCalendar.self)
		testLimits(SolarHijriCalendar.self)
		testLimits(SyrianCalendar.self)
	}

	@Test func defaultImplementation() {
		testLimits(DayCountCalendar.self)
	}

	@Test func knownLimits() {
#if _pointerBitWidth(_64)
		#expect(GregorianCalendar.earliestDate == (-25252734927771267, 4, 30))
		#expect(GregorianCalendar.latestDate == (25252734927761842, 6, 20))
		#expect(JulianCalendar.earliestDate == (-25252216391119773, 8, 11))
		#expect(JulianCalendar.latestDate == (25252216391110348, 5, 22))
#elseif _pointerBitWidth(_32)
		#expect(GregorianCalendar.earliestDate == (-5884323, 5, 15))
		#expect(GregorianCalendar.latestDate == (5874898, 6, 3))
		#expect(JulianCalendar.earliestDate == (-5884202, 3, 16))
		#expect(JulianCalendar.latestDate == (5874777, 10, 17))
#endif
	}
}

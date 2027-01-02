//
// SPDX-FileCopyrightText: 2027 Stephen F. Booth <contact@sbooth.dev>
// SPDX-License-Identifier: MIT
//
// Part of https://github.com/sbooth/JulianDayNumber
//

import Testing
import Foundation
@testable import JulianDayNumber

@Suite struct DateJulianDayNumberTests {
	@Test func julianDayNumber() {
		#expect(Date(timeIntervalSinceReferenceDate: 0).julianDayNumber == 2451911)
		#expect(Date(julianDayNumber: 2451911) == Date(timeIntervalSinceReferenceDate: 0))
		#expect(Date(timeIntervalSince1970: 0).julianDayNumber == GregorianCalendar.julianDayNumberFrom(year: 1970, month: 1, day: 1))

		// The Julian day number changes at midnight and not at noon
		#expect(Date(julianDate: 2451910.5).julianDayNumber == 2451911)
		#expect(Date(julianDate: 2451911).julianDayNumber == 2451911)
		#expect(Date(julianDate: 2451911.25).julianDayNumber == 2451911)
		#expect(Date(julianDate: 2451911.5).julianDayNumber == 2451912)
		#expect(Date(julianDayNumber: 2451911).addingTimeInterval(43200) == Date(julianDate: 2451911))

		for J in stride(from: -10_000_000, through: 10_000_000, by: 9973) {
			let midnight = Date(julianDayNumber: J)
			#expect(midnight.julianDayNumber == J)
			#expect(midnight.addingTimeInterval(86399).julianDayNumber == J)
			#expect(midnight.addingTimeInterval(-1).julianDayNumber == J - 1)
			#expect(midnight.julianDate == JulianDate(J) - 0.5)
			// The last representable time before midnight
			let beforeMidnight = Date(timeIntervalSinceReferenceDate: midnight.timeIntervalSinceReferenceDate.nextDown)
			#expect(beforeMidnight.julianDayNumber == J - 1)
		}
	}

	@Test func exactInterval() throws {
		let beijing = try #require(TimeZone(secondsFromGMT: 8 * 3600))
		let newYork = try #require(TimeZone(secondsFromGMT: -5 * 3600))

		// Every Julian day number is in the interval on platforms where `Int` is 32 bits
		let limit = Int(exactly: 1e11) ?? .max
		for J in [-limit, 1 - limit, limit - 1, limit] {
			let midnight = Date(julianDayNumber: J)
			#expect(midnight.julianDayNumber == J)
			#expect(midnight.addingTimeInterval(86399).julianDayNumber == J)
			#expect(midnight.addingTimeInterval(-1).julianDayNumber == J - 1)

			// Midnight and the preceding second in each time zone
			#expect(midnight.addingTimeInterval(-8 * 3600).julianDayNumber(in: beijing) == J)
			#expect(midnight.addingTimeInterval(-8 * 3600 - 1).julianDayNumber(in: beijing) == J - 1)
			#expect(midnight.addingTimeInterval(5 * 3600).julianDayNumber(in: newYork) == J)
			#expect(midnight.addingTimeInterval(5 * 3600 - 1).julianDayNumber(in: newYork) == J - 1)
		}
	}

	@Test func lowerLimit() {
		// The number of days from the reference date to these days is less than `Int.min`
		#expect(Date(julianDayNumber: .min).julianDayNumber == .min)
		#expect(Date(julianDayNumber: .min + 1_048_576).julianDayNumber == .min + 1_048_576)
	}

	@Test func julianDayNumberInTimeZone() throws {
		// 2027-02-05 23:00:00 UTC is 2027-02-06 07:00:00 in Beijing
		let date = Date(julianDayNumber: GregorianCalendar.julianDayNumberFrom(year: 2027, month: 2, day: 5)).addingTimeInterval(23 * 3600)
		let beijing = try #require(TimeZone(secondsFromGMT: 8 * 3600))
		let newYork = try #require(TimeZone(secondsFromGMT: -5 * 3600))
		let utc = try #require(TimeZone(secondsFromGMT: 0))

		#expect(GregorianCalendar.date(fromJulianDayNumber: date.julianDayNumber) == (2027, 2, 5))
		#expect(date.julianDayNumber(in: utc) == date.julianDayNumber)
		#expect(date.julianDayNumber(in: newYork) == date.julianDayNumber)
		#expect(GregorianCalendar.date(fromJulianDayNumber: date.julianDayNumber(in: beijing)) == (2027, 2, 6))
		#expect(date.addingTimeInterval(5 * 3600).julianDayNumber(in: newYork) == date.julianDayNumber)
		#expect(date.addingTimeInterval(6 * 3600).julianDayNumber(in: newYork) == date.julianDayNumber + 1)
	}

	@Test func julianDayNumberDaylightSavingTime() throws {
		let losAngeles = try #require(TimeZone(identifier: "America/Los_Angeles"))
		// 23:30:00 PST on 2026-01-15 and 23:30:00 PDT on 2026-07-15
		for (month, hours) in [(1, 31.5), (7, 30.5)] {
			let J = GregorianCalendar.julianDayNumberFrom(year: 2026, month: month, day: 15)
			let date = Date(julianDayNumber: J).addingTimeInterval(hours * 3600)
			#expect(date.julianDayNumber(in: losAngeles) == J)
			#expect(date.addingTimeInterval(1800).julianDayNumber(in: losAngeles) == J + 1)
			#expect(date.julianDayNumber == J + 1)
		}
	}
}

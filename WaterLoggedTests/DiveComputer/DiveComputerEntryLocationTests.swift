//
//  DiveComputerEntryLocationTests.swift
//  WaterLoggedTests
//
//  Created by John Meyer on 12/2/26.
//
//  Copyright © 2026 John Meyer.
//
//  This file is part of WaterLogged, a scuba dive logging application written by John Meyer.
//
//  WaterLogged is free software: you can redistribute it and/or modify it under the terms of the GNU
//  General Public License as published by the Free Software Foundation, either version 3 of the License,
//  or (at your option) any later version.
//
//  WaterLogged is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without
//  even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU
//  General Public License for more details.
//
//  You should have received a copy of the GNU General Public License along with WaterLogged. If not,
//  see <https://www.gnu.org/licenses/>.

import Foundation
import SwiftData
import Testing
@testable import WaterLogged

/// The entry GPS position a dive computer logs (libdivecomputer's
/// `DC_FIELD_LOCATION`) lands on the dive's start coordinate.
@MainActor
@Suite(.tags(.importExport))
struct DiveComputerEntryLocationTests {

	@Test("An entry position becomes the dive's start coordinate")
	func entryPositionMapsToStart() throws {
		let container = try TestModelContainer.make()
		let context = container.mainContext

		var parsed = ParsedDiveData.fixture()
		parsed.entryLatitude = 20.50652
		parsed.entryLongitude = -86.95543

		try DiveComputerImporter.importDives([parsed], into: context)

		let dive = try #require(try context.fetch(FetchDescriptor<Dive>()).first)
		#expect(dive.startLatitude == 20.50652)
		#expect(dive.startLongitude == -86.95543)
		#expect(dive.endLatitude == nil)
		#expect(dive.endLongitude == nil)
	}

	@Test("A dive without a fix has no start coordinate")
	func missingPositionLeavesStartEmpty() throws {
		let container = try TestModelContainer.make()
		let context = container.mainContext

		try DiveComputerImporter.importDives([.fixture()], into: context)

		let dive = try #require(try context.fetch(FetchDescriptor<Dive>()).first)
		#expect(dive.startLatitude == nil)
		#expect(dive.startLongitude == nil)
	}

	@Test("A real fix passes validation")
	func validCoordinatePasses() throws {
		let coordinate = try #require(
			LibDCDeviceHandler.validCoordinate(latitude: -33.8, longitude: 151.25)
		)
		#expect(coordinate.latitude == -33.8)
		#expect(coordinate.longitude == 151.25)
	}

	@Test(
		"Out-of-range, non-finite and 0/0 positions are rejected",
		.tags(.malformedInput),
		arguments: [
			(0.0, 0.0),
			(91.0, 10.0),
			(-91.0, 10.0),
			(10.0, 181.0),
			(10.0, -181.0),
			(Double.nan, 10.0),
			(10.0, Double.infinity)
		]
	)
	func invalidCoordinateRejected(latitude: Double, longitude: Double) {
		#expect(LibDCDeviceHandler.validCoordinate(latitude: latitude, longitude: longitude) == nil)
	}
}

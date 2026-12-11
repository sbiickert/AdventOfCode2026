//
//  Day10.swift
//  AoC2026
//

import Foundation

class Day10: AoCSolution {
	override init() {
		super.init()
		day = 10
		self.name = "Icy Expanse"
		self.emptyLinesIndicateMultipleInputs = true
	}
	
	override func solve(_ input: AoCInput) -> AoCResult {
		super.solve(input)
		
		let regions = input.allInputGroups.map({
			let region = AoCDictionaryGrid(defaultValue: "#", rule: .rook)
			region.load(data: $0)
			return region
		})
		
		let p1 = solvePartOne(regions)
		
		return AoCResult(part1: "The product of the minimum instructions is \(p1)",
						 part2: "sync")
	}
	
	func solvePartOne(_ regions: [AoCGrid2D]) -> Int {
		let counts = regions.map({navigateRobots(in: $0)})
		let totals = counts.map({$0.reduce(0,+)})
		return totals.reduce(1, *)
	}
	
	func navigateRobots(in region: AoCGrid2D) -> [Int] {
		var robots = region.getCoords(withValue: "@")
		let shelters = Set(region.getCoords(withValue: "S"))
		var moveCounts = [Int]()
		
		while !robots.isEmpty {
			let robot = robots.popLast()!
			var locations = [robot]
			var move = 0
		FOUND:
			while !locations.isEmpty {
				move += 1
				var nextLocations = Set<AoCCoord2D>()
				for location in locations {
					region.setValue("@", at: location)
					let shelterLocations = region.neighbourCoords(at: location, withValue: "S")
					if !shelterLocations.isEmpty {
						break FOUND
					}
					nextLocations = nextLocations.union(region.neighbourCoords(at: location, withValue: "."))
				}
				locations = Array(nextLocations)
			}
			moveCounts.append(move)
		}
		
		return moveCounts
	}
}


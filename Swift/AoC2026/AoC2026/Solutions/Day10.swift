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
		
		let allRobotsAndShelters = regions.map({robotsAndShelters(in: $0)} )
		
		// Encode all moveable locations in regions with their distance from their shelter
		for (i, region) in regions.enumerated() {
			for coord in region.coords {
				let v = region.stringValue(at: coord)
				if v != "#" && v != "S" {
					let distanceToShelter = getShortestDistance(from: coord, toValue: "S", in: region)
					region.setValue(distanceToShelter, at: coord)
				}
			}
			for shelter in allRobotsAndShelters[i].compactMap({$0.shelter}) {
				region.setValue(0, at: shelter)
			}
		}
		
		let p1 = solvePartOne(regions, rsPairs: allRobotsAndShelters)
		let p2 = solvePartTwo(regions, rsPairs: allRobotsAndShelters)
		
		return AoCResult(part1: "The product of the minimum instructions is \(p1)",
						 part2: "The product of the broadcast instruction counts is \(p2)")
	}
	
	func solvePartOne(_ regions: [AoCGrid2D], rsPairs: [[(robot: AoCCoord2D, shelter: AoCCoord2D)]]) -> Int {
		let counts = regions.enumerated().map({ index, region in
			rsPairs[index].map({ region.value(at: $0.robot) as! Int })
		})
		let totals = counts.map({$0.reduce(0,+)})
		return totals.reduce(1, *)
	}
	
	func solvePartTwo(_ regions: [AoCGrid2D], rsPairs: [[(robot: AoCCoord2D, shelter: AoCCoord2D)]]) -> Int {
		let counts = regions.enumerated().map({index,region in
			let robots = rsPairs[index].map { $0.robot }
			let shelters = rsPairs[index].map { $0.shelter }
			return fewestMoves(in: region, robots: robots, shelters: shelters)
		})
		return counts.reduce(1, *)
	}
	
	func fewestMoves(in region: AoCGrid2D, robots: [AoCCoord2D], shelters: [AoCCoord2D]) -> Int {
		// Precompute each open cell's distance to its shelter and where each direction leads,
		// so the search never touches the grid's Any/String values.
		var distance = [AoCCoord2D: Int]()
		var moveTable = [AoCCoord2D: [AoCCoord2D]]()
		for coord in region.coords where region.stringValue(at: coord) != "#" {
			distance[coord] = region.value(at: coord) as? Int ?? 0
			moveTable[coord] = AoCDir.rookCases.map { robotCanMove(coord, dir: $0, in: region) ? coord.offset(direction: $0) : coord }
		}
		// Every move changes each robot's distance by at most 1, so the farthest robot's
		// distance is a lower bound on the remaining moves.
		func estimate(_ state: [AoCCoord2D]) -> Int {
			state.map { distance[$0] ?? 0 }.max() ?? 0
		}
		// A* using buckets indexed by (moves + estimate); that value never decreases.
		var best: [[AoCCoord2D]: Int] = [robots: 0]
		var buckets = [[(state: [AoCCoord2D], moves: Int)]]()
		func push(_ state: [AoCCoord2D], _ moves: Int) {
			let f = moves + estimate(state)
			while buckets.count <= f { buckets.append([]) }
			buckets[f].append((state, moves))
		}
		push(robots, 0)
		var f = 0
		while f < buckets.count {
			while let (state, moves) = buckets[f].popLast() {
				if moves > best[state, default: .max] { continue }
				if state == shelters { return moves }
				for d in AoCDir.rookCases.indices {
					let moved = state.map { moveTable[$0]?[d] ?? $0 }
					if moves + 1 < best[moved, default: .max] {
						best[moved] = moves + 1
						push(moved, moves + 1)
					}
				}
			}
			f += 1
		}
		return -1
	}
	
	func robotCanMove(_ robot: AoCCoord2D, dir: AoCDir, in region: AoCGrid2D) -> Bool {
		return region.stringValue(at: robot.offset(direction: dir)) != "#"
	}
	
	func robotsAndShelters(in region: AoCGrid2D) -> [(robot:AoCCoord2D, shelter:AoCCoord2D)] {
		let robots = region.getCoords(withValue: "@").sorted(by: {$0.x < $1.x})
		let shelters = region.getCoords(withValue: "S").sorted(by: {$0.x < $1.x})
		var result = [(robot:AoCCoord2D, shelter:AoCCoord2D)]()
		for (index, robot) in robots.enumerated() {
			result.append((robot: robot, shelter: shelters[index]))
		}
		return result
	}
	
	func getShortestDistance(from start: AoCCoord2D, toValue: String, in grid: AoCGrid2D) -> Int {
		// BFS
		var locations = Set([start])
		var move = 0
		var visited = Set<AoCCoord2D>()
		while !locations.isEmpty {
			var nextLocations = Set<AoCCoord2D>()
			for location in locations {
				if visited.contains(location) { continue }
				let v = grid.stringValue(at: location)
				if v == toValue { return move }
				if v != "#" {
					visited.insert(location)
					nextLocations = nextLocations.union(grid.neighbourCoords(at: location))
				}
			}
			locations = nextLocations
			move += 1
		}
		return -1
	}
}


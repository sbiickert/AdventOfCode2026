//
//  Day12.swift
//  AoC2026
//

import Foundation
import Algorithms

class Day12: AoCSolution {
	override init() {
		super.init()
		day = 12
		self.name = "Unfathomable Workshop"
		self.emptyLinesIndicateMultipleInputs = true
	}
	
	override func solve(_ input: AoCInput) -> AoCResult {
		super.solve(input)
		
		let rooms = parseRooms(input: input.allInputGroups)
		
		let p1 = solvePartOne(rooms: rooms)
		
		return AoCResult(part1: "The fewest steps from left to right is \(p1)",
						 part2: "Merry Christmas!")
	}
	
	func solvePartOne(rooms: [Room]) -> Int {
		return 0
	}
	
	func parseRooms(input: [[String]]) -> [Room] {
		var rooms = [Room]()
		for i in (0..<input.count).striding(by: 4) {
			let m = input[i][0].firstMatch(of: /"(\w+)"/)!
			let id = String(m.1)
			let rec = AoCDictionaryGrid()
			rec.load(data: input[i+1])
			let mun = AoCDictionaryGrid()
			mun.load(data: input[i+2])
			let room = Room(id: id, recursive: rec, mundane: mun)
//			room.draw()
			rooms.append(room)
		}
		return rooms
	}
}

struct Room {
	let id: String
	let recursive: AoCGrid2D
	let mundane: AoCGrid2D
	
	func draw() {
		print("id: '\(id)'")
		recursive.draw()
		mundane.draw()
	}
}

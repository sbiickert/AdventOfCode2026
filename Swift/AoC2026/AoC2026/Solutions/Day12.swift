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
		
		parseRooms(input: input.allInputGroups)
		
		let p1 = solvePartOne(recursionDepth: 2)
		
		return AoCResult(part1: "The fewest steps from left to right is \(p1)",
						 part2: "Merry Christmas!")
	}
	
	func solvePartOne(recursionDepth r: Int) -> Int {
		// Start along the left side, trying to find a path through the Room
		let room = Room.all["T"]!
		
		var shortest = Int.max
		var row = 0
		let R = 10
		var successCount = 0
		
		while row < room.recursiveSize(R) {
			let pos = AoCCoord2D(x: 0, y: row)
			let mundaneValue = room.stringAt(x: 0, y: row, recursionDepth: R, depth: 1)
			if mundaneValue == "." {
				// Map out a path to the right edge if possible
				//print(pos)
				if let length = navigateRoomBFS(room, start: pos, recursions: R,  shortest: shortest) {
					shortest = length
					print(shortest)
					successCount += 1
				}
			}
			row += 1
			if successCount > 0 { break }
		}
		
		return shortest
	}
	
	func navigateRoomBFS(_ room: Room, start: AoCCoord2D, recursions: Int, shortest: Int) -> Int? {
		var work = Set([start])
		var visited = Set<AoCCoord2D>()
		var length = 0
		while !work.isEmpty {
			var nextWork = Set<AoCCoord2D>()
			
			for pos in work {
				let value = room.stringAt(x: pos.x, y: pos.y, recursionDepth: recursions, depth: 1)
				if value != "." { continue }
				visited.insert(pos)
				let distanceToRightEdge = (room.recursiveSize(recursions) - 1) - pos.x
				if distanceToRightEdge == 0  {
					return length
				}
				// if you can't get to the edge in a straight line shorter than shortest, return nil
				if pos.x + distanceToRightEdge > shortest { continue }
				
				for neighborCoord in pos.getAdjacentCoords(rule: .rook) {
					if visited.contains(neighborCoord) { continue }
					nextWork.insert(neighborCoord)
				}
			}

			length += 1
			work = nextWork
		}
		return nil
	}
	
	func parseRooms(input: [[String]]) {
		Room.all = Dictionary<String,Room>()
		var size: Int?
		for i in (0..<input.count).striding(by: 4) {
			let m = input[i][0].firstMatch(of: /"(\w+)"/)!
			let id = String(m.1)
			let rec = AoCSimpleGrid(defaultValue: ".", rule: .rook)
			rec.load(data: input[i+1])
			let mun = AoCSimpleGrid(defaultValue: "#", rule: .rook)
			mun.load(data: input[i+2])
			let room = Room(id: id, recursive: rec, mundane: mun, size: mun.extent!.width)
			Room.all[room.id] = room
			size = room.size
		}
		for i in 0...10 {
			Room.pow.append(AoCUtil.powerOf(base: size!, toExponent: i))
		}
	}
}

struct Room {
	static var all = Dictionary<String, Room>()
	static var pow = [Int]()
	
	let id: String
	let recursive: AoCSimpleGrid
	let mundane: AoCSimpleGrid
	let size: Int
	
	func recursiveSize(_ depth: Int) -> Int {
		return Room.pow[depth]
	}
	
	func stringAt(x: Int, y: Int, recursionDepth r: Int, depth: Int) -> String {
		if r == depth {
			return mundane.stringValue(at: AoCCoord2D(x: x % size, y: y % size))
		}
		let rPow = Room.pow[r-depth]
		let rX = x / rPow
		let rY = y / rPow
		let room = Room.all[recursive.stringValue(at: AoCCoord2D(x: rX, y: rY))]!
		return room.stringAt(x: x % rPow, y: y % rPow, recursionDepth: r, depth: depth + 1)
	}
	
	func draw() {
		print("id: '\(id)'")
		recursive.draw()
		mundane.draw()
	}
	
	// Proof of recursion working
	func drawAt(recursionDepth r: Int) {
		let size = AoCUtil.powerOf(base: mundane.extent!.width, toExponent: r)
		for row in 0 ..< size {
			var rowStr = ""
			for col in 0 ..< size {
				rowStr.append(stringAt(x: col, y: row, recursionDepth: r, depth: 1))
			}
			print(rowStr)
		}
	}
}

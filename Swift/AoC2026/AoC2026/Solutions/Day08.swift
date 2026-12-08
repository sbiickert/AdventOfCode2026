//
//  Day08.swift
//  AoC2026
//

import Foundation

class Day08: AoCSolution {
	override init() {
		super.init()
		day = 08
		self.name = "Word Pass"
		self.emptyLinesIndicateMultipleInputs = true
	}
	
	override func solve(_ input: AoCInput) -> AoCResult {
		super.solve(input)
		
		let (seed, start, length) = parseInput(input: input.textLines)
		
		let p1 = solvePartOne(seed: seed, start: start, length: length)
		let p2 = solvePartTwo(seed: seed, start: start+100000000000000, length: length)

		return AoCResult(part1: "The password is \(p1)", part2: "The password is \(p2)")
	}
	
	func solvePartOne(seed: String, start: Int, length: Int) -> String {
		var step = 1
		var extendedSeed = seed
		
		while extendedSeed.count < start + length {
			let copiedChars = extendedSeed.copySubstring(from: step-1, length: step)!
			let revChars = String(copiedChars.reversed())
			extendedSeed = extendedSeed.appending(revChars)
			step += 1
		}
		
		let password = extendedSeed.copySubstring(from: start-1, length: length)!
		return password
	}

	func solvePartTwo(seed: String, start: Int, length: Int) -> String {
		return "bob"
	}
	
	func parseInput(input: [String]) -> (String, Int, Int) {
		let info = input.map({ line in
			let parts = line.split(separator: ": ")
			return String(parts[1])
		})
		return (info[0], Int(info[1])!, Int(info[2])!)
	}
}


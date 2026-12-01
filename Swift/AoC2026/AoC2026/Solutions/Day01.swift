//
//  Day01.swift
//  AoC2026 
//

import Foundation
import Algorithms

class Day01: AoCSolution {
	override init() {
		super.init()
		day = 1
		self.name = "Dusty Shed"
		self.emptyLinesIndicateMultipleInputs = true
	}
	
	override func solve(_ input: AoCInput) -> AoCResult {
		super.solve(input)
		
		let ids = input.textLines.compactMap { Int($0) }
		
		let p1 = solvePartOne(ids);
		let p2 = solvePartTwo(ids);

		
		return AoCResult(part1: "The product of the three most common ids is \(p1)",
						 part2: "The product of the three least common ids is \(p2)")
	}
	
	func solvePartOne(_ ids: [Int]) -> Int {
		let fPairs = frequencyPairs(from: ids)
		let sorted = fPairs.sorted(by: { a, b in
			return a.1 > b.1
		})[0..<3]
		
		return sorted.map({$0.0}).reduce(1, *)
	}
	
	func solvePartTwo(_ ids: [Int]) -> Int {
		let fPairs = frequencyPairs(from: ids)
		let sorted = fPairs.sorted(by: { a, b in
			return a.1 < b.1
		})[0..<3]
		
		return sorted.map({$0.0}).reduce(1, *)
	}

	func frequencyPairs(from ids:[Int]) -> [(Int,Int)] {
		var freq = Dictionary<Int, Int>()
		
		for id in ids {
			freq[id] = freq[id, default: 0] + 1;
		}
		
		return freq.map { ($0, $1) }
	}
}



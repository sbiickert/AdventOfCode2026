//
//  Day02.swift
//  AoC2026
//

import Foundation
import Algorithms

class Day02: AoCSolution {
	override init() {
		super.init()
		day = 02
		self.name = "Fulminating Farmland"
		self.emptyLinesIndicateMultipleInputs = true
	}
	
	override func solve(_ input: AoCInput) -> AoCResult {
		super.solve(input)
		
		let program1 = input.textLines.first!.map(String.init)
		let p1 = solvePart(program1)
		
		var program2 = program1
		if input.fileName.contains("test") {
			program2 = input.allInputGroups[input.index + 4].first!.map(String.init)
		}
		program2 = sortProgram(program2)
		let p2 = solvePart(program2)

		return AoCResult(part1: "The distance is \(p1)", part2: "The distance is \(p2)")
	}
	
	lazy var pattern: [String] = {
		return "roygbv".map(String.init)
	}()
	
	lazy var jumpMap: Dictionary<String, Dictionary<String, Int> > = {
		var map = Dictionary<String, Dictionary<String, Int> >()
		for i in 0..<pattern.count {
			map[pattern[i]] = Dictionary<String, Int>()
			for j in 0..<pattern.count {
				var jump = j - i
				if jump <= 0 { jump += pattern.count }
				map[pattern[i]]![pattern[j]] = jump
			}
		}
		return map
	}()
	
	func solvePart(_ program:[String]) -> Int {
		var current = "r"
		var distance = 0
		
		for color in program {
			distance += jumpMap[current]![color]!
			current = color
		}
		
		return distance
	}
	
	func sortProgram(_ program:[String]) -> [String] {
		var colorCounts = Dictionary(uniqueKeysWithValues: program.uniqued().map({color in
			(color, program.count(where: {$0 == color}))
		}))
		var current = "r"
		var sorted = [String]()
		while !colorCounts.isEmpty {
			let color = longestJumpColor(fromColor: current, in: Array(colorCounts.keys))
			sorted.append(contentsOf: Array(repeating: color, count: colorCounts[color]!))
			current = color
			colorCounts.removeValue(forKey: color)
		}
		return sorted
	}
	
	func longestJumpColor(fromColor: String, in colors:[String]) -> String {
		var maxColor:String?
		var maxLength:Int?
		for color in colors {
			let jump = jumpMap[fromColor]![color]!
			if maxLength == nil || jump > maxLength! {
				maxLength = jump
				maxColor = color
			}
		}
		return maxColor!
	}
}


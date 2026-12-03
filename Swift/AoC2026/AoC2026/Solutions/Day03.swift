//
//  Day03.swift
//  AoC2026
//

import Foundation
import Algorithms

class Day03: AoCSolution {
	override init() {
		super.init()
		day = 03
		self.name = "Foggy Forest"
		self.emptyLinesIndicateMultipleInputs = true
	}
	
	override func solve(_ input: AoCInput) -> AoCResult {
		super.solve(input)
		
		let map = AoCArrayGrid(defaultValue: ".", rule: .rook)
		map.load(data: input.textLines)
		map.draw(markers: nil, drawExtent: nil)
		
		let p1 = countSquares(in: map)
		
		return AoCResult(part1: "There are \(p1) squares", part2: "sync")
	}
	
	func countSquares(in map:AoCArrayGrid) -> Int {
		let ext = map.extent!
		var count = 0
		
		for row in ext.min.y..<ext.max.y {
			var cols = [Int]()
			for col in ext.min.x...ext.max.x {
				if map.stringValue(x: col, y: row) == "#" { cols.append(col) }
			}
			for combo in cols.combinations(ofCount: 2) {
				let delta = combo.last! - combo.first!
				if map.stringValue(x: combo.first!, y: row+delta) == "#" &&
					map.stringValue(x: combo.last!, y:row+delta) == "#" {
					count += 1
				}
			}
		}
		return count
	}
}


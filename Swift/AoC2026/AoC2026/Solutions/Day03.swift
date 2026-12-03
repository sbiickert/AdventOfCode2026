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
		
		let p1 = countGridAlignedSquares(in: map)
		let p2 = countSquares(in: map)
		
		return AoCResult(part1: "There are \(p1) grid-aligned squares",
						 part2: "There are \(p2) total squares")
	}
	
	func countGridAlignedSquares(in map:AoCArrayGrid) -> Int {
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
	
	func countSquares(in map:AoCGrid2D) -> Int {
		var count = 0
		
		let allTrees = Set(map.getCoords(withValue: "#"))
		for tree1 in allTrees {
			let potentialTree2 = allTrees.filter({ $0.x > tree1.x && $0.y >= tree1.y })
			for tree2 in potentialTree2 {
				let d = tree2 - tree1
				let tree3 = AoCCoord2D(x: tree1.x - d.y, y: tree1.y + d.x)
				let tree4 = tree3 + d
				if allTrees.contains(tree3) && allTrees.contains(tree4) {
					count += 1
				}
			}
		}
		
		return count
	}
}


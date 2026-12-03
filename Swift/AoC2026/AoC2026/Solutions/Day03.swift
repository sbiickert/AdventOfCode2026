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
		
		let p1 = countSquares(in: map, gridAligned: true)
		let p2 = countSquares(in: map, gridAligned: false)
		
		return AoCResult(part1: "There are \(p1) grid-aligned squares",
						 part2: "There are \(p2) total squares")
	}
	
	func countSquares(in map:AoCGrid2D, gridAligned: Bool) -> Int {
		var count = 0
		
		let allTrees = Set(map.getCoords(withValue: "#"))
		for tree1 in allTrees {
			let potentialTree2: [AoCCoord2D]
			if gridAligned {
				potentialTree2 = allTrees.filter({ $0.x > tree1.x && $0.y == tree1.y })
			}
			else {
				potentialTree2 = allTrees.filter({ $0.x > tree1.x && $0.y >= tree1.y })
			}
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


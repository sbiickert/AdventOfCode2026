//
//  Day09.swift
//  AoC2026
//

import Foundation

class Day09: AoCSolution {
	override init() {
		super.init()
		day = 09
		self.name = "Peaceful Parlor"
		self.emptyLinesIndicateMultipleInputs = true
	}
	
	override func solve(_ input: AoCInput) -> AoCResult {
		super.solve(input)
		
		let board = AoCArrayGrid(defaultValue: "#", rule: .rook)
		board.load(data: input.textLines)
		for coord in board.coords {
			let s = board.stringValue(at: coord)
			board.setValue(TraceTile(str: s), at: coord)
		}
		
		board.draw()
		
		let p1 = solvePartOne(board)
		
		return AoCResult(part1: "The printing time is \(p1)",
						 part2: "sync")
	}
	
	func solvePartOne(_ board: AoCArrayGrid) -> Int {
		var changedTileCount = -1
		while changedTileCount != 0 {
			changedTileCount = 0
			for damagedCoord in board.getCoords(withValue: ".") {
				if let shape = shapeThatFits(at: damagedCoord, in: board) {
					board.setValue(TraceTile(str: shape.rawValue), at: damagedCoord)
					changedTileCount += 1
				}
			}
		}
		board.draw()
		return calcPrintingTime(board)
	}
	
	func shapeThatFits(at coord: AoCCoord2D, in board: AoCArrayGrid) -> TraceShape? {
		let directions = [AoCDir.north, .east, .south, .west]
		let openTraceDirs = Set(directions.filter({ dir in
			let n = coord.offset(direction: dir)
			if let tile = board.value(at: n) as? TraceTile {
				if let shape = tile.shape {
					return shape.openDirections.contains(dir.opposite)
				}
			}
			return false
		}))
		let damageDirs = Set(directions.filter({ dir in
			let n = coord.offset(direction: dir)
			if let tile = board.value(at: n) as? TraceTile {
				if tile.isDamaged { return true }
			}
			return false
		}))
		if openTraceDirs.count == 2 {
			let shapes = TraceShape.allCases.filter({ openTraceDirs == $0.openDirections })
			return shapes.first
		}
		else if damageDirs.count + openTraceDirs.count == 2 {
			let shapes = TraceShape.allCases.filter({ damageDirs.union(openTraceDirs) == $0.openDirections })
			return shapes.first
		}
		return nil
	}
	
	func calcPrintingTime(_ board: AoCGrid2D) -> Int {
		return board.coords.map({coord in
			let tile = board.value(at: coord) as! TraceTile
			return tile.printCost(at: coord)
		}).reduce(0, +)
	}
}

enum TraceShape: String, CaseIterable {
	case ul = "F"
	case ur = "7"
	case ll = "L"
	case lr = "J"
	case h = "-"
	case v = "|"
	
	var basePrintTime: Int {
		switch self {
		case .v:
			return 2
		case .h:
			return 3
		case .ul:
			return 5
		case .ur:
			return 7
		case .ll:
			return 11
		case .lr:
			return 13
		}
	}
	
	var openDirections: Set<AoCDir> {
		switch self {
		case .v:
			return Set([.north, .south])
		case .h:
			return Set([.west, .east])
		case .ul:
			return Set([.south, .east])
		case .ur:
			return Set([.south, .west])
		case .ll:
			return Set([.north, .east])
		case .lr:
			return Set([.north, .west])
		}
	}
}

struct TraceTile: AoCGridRenderable {
	let shape: TraceShape?
	let isDamaged: Bool
	let isObstruction: Bool
	
	init(str: String) {
		if TraceShape.allCases.map({$0.rawValue}).contains(str) {
			shape = TraceShape(rawValue: str)!
			isDamaged = false
			isObstruction = false
		}
		else {
			shape = nil
			if str == "#" { isObstruction = true; isDamaged = false }
			else { isObstruction = false; isDamaged = true }
		}
	}
	
	var glyph: String {
		if isDamaged { return "." }
		if isObstruction { return "#" }
		if let shape {
			return shape.rawValue
		}
		return "?"
	}
	
	func printCost(at coord: AoCCoord2D) -> Int {
		if let shape {
			return shape.basePrintTime * (1 + coord.y + (1000 * coord.x))
		}
		return 0
	}
}


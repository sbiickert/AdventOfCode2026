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
		
		let board = AoCDictionaryGrid(defaultValue: "#", rule: .rook)
		board.load(data: input.textLines)
		for coord in board.coords {
			let s = board.stringValue(at: coord)
			board.setValue(TraceTile(str: s), at: coord)
		}
		
		//board.draw()
		
		let p1 = solvePartOne(board)
		let p2 = solvePartTwo(board) // Is "filled in" as much as possible in part one
		
		return AoCResult(part1: "The printing time is \(p1)",
						 part2: "The full printing time is \(p2)")
	}
	
	func solvePartOne(_ board: AoCGrid2D) -> Int {
		var changedTileCount = -1
		while changedTileCount != 0 {
			changedTileCount = 0
			for damagedCoord in board.getCoords(withValue: ".") {
				if let shape = shapeThatFits(at: damagedCoord, in: board) {
					board.setValue(TraceTile(str: shape.rawValue), at: damagedCoord)
					changedTileCount += 1
					//print(damagedCoord)
					//board.draw()
				}
			}
		}
		return calcPrintingTime(board)
	}
	
	func solvePartTwo(_ board: AoCGrid2D) -> Int {
		// Arbitrary starting point
		let start = board.getCoords(withValue: "F").first!
		let startPos = AoCPos2D(location: start, direction: .south)
		let goal = AoCPos2D(location: start.offset(direction: .east), direction: .west)
		
		let sBoard = AoCSwappableDictionaryGrid(from: board)
		var trail = Set([AoCCoord2D]())
		let data = findClosedLoop(board: sBoard, pos: startPos, goal: goal, trail: &trail)!
		
		sBoard.data = data
		
		//sBoard.draw()

		return calcPrintingTime(sBoard)
	}
	
	// The board and trail are mutated in place and restored on backtrack.
	// On success, the board is left in its solved state.
	// Existing traces are followed in a loop; recursion only happens when a shape is guessed,
	// which keeps the stack depth manageable on large boards.
	func findClosedLoop(board: AoCSwappableDictionaryGrid,
						pos startPos: AoCPos2D,
						goal: AoCPos2D,
						trail: inout Set<AoCCoord2D>) -> Dictionary<AoCCoord2D, Any>? {
		var pos = startPos
		var walked = [AoCCoord2D]() // Trail entries added by this call, removed on return
		defer {
			for coord in walked { trail.remove(coord) }
		}

		while true {
			if (pos == goal) {
				// Check if all traces are connected and every damaged trace was repaired. Otherwise, return nil
				if let _ = findUnconnectedTrace(in: board) {
					return nil
				}
				if !board.getCoords(withValue: ".").isEmpty {
					return nil
				}
				// Forced shapes can be placed away from the path, so make sure they didn't
				// form a separate closed loop: every trace must be on the walked loop
				let offLoop = board.coords.contains { coord in
					coord != pos.location && !trail.contains(coord) && (board.value(at: coord) as? TraceTile)?.shape != nil
				}
				if offLoop {
					return nil
				}
				return board.data
			}
			guard !trail.contains(pos.location) else {
				return nil
			}

//			print(pos)
//			board.draw()

			trail.insert(pos.location)
			walked.append(pos.location)
			let newPos = pos.movedForward()

			guard let tile = board.value(at: newPos.location) as? TraceTile else { return nil }
			if let shape = tile.shape {
				// Arriving from a side this shape doesn't connect to is a dead end
				guard shape.entryDirections.contains(newPos.direction!) else { return nil }
				pos = AoCPos2D(location: newPos.location, direction: shape.turned(direction: newPos.direction!))
				continue
			}
			guard tile.isDamaged else { return nil }

			guard damagedCellIsViable(newPos.location, in: board) else { return nil }
			let shapes = shapesThatFit(at: newPos, in: board)
			for shape in shapes {
				let turnedPos = AoCPos2D(location: newPos.location, direction: shape.turned(direction: newPos.direction!))
				board.setValue(TraceTile(str: shape.rawValue), at: newPos.location)
				// Placing a shape changes the options for its damaged neighbours.
				// Fill in any shapes that are now forced, failing on a contradiction.
				var forced = [AoCCoord2D]()
				let seeds = AoCDir.rookCases.map { newPos.location.offset(direction: $0) }
				if fillForcedShapes(from: seeds, in: board, trail: trail, placed: &forced),
				   allRemainingTilesReachable(from: turnedPos.movedForward().location, in: board,
											  excluding: trail.union([newPos.location])),
				   let data = findClosedLoop(board: board, pos: turnedPos, goal: goal, trail: &trail) {
					return data
				}
				// Backtrack: undo the forced shapes from this guess
				for coord in forced {
					board.setValue(tile, at: coord)
				}
			}
			// Backtrack: restore the damaged tile
			board.setValue(tile, at: newPos.location)
			return nil
		}
	}
	
	// Same deduction as part one, applied after each guess: a damaged cell with exactly two
	// possible connections (or two trace ends pointing into it) has only one shape that fits.
	// Placing a shape can force its neighbours, so keep going until nothing changes.
	// Filled cells are appended to `placed` so they can be undone.
	// Returns false if a damaged cell can no longer be part of the loop.
	func fillForcedShapes(from seeds: [AoCCoord2D], in board: AoCGrid2D, trail: Set<AoCCoord2D>, placed: inout [AoCCoord2D]) -> Bool {
		var queue = seeds
		while let coord = queue.popLast() {
			guard let tile = board.value(at: coord) as? TraceTile, tile.isDamaged else { continue }
			var openDirs = [AoCDir]()
			var damageDirs = [AoCDir]()
			for dir in AoCDir.rookCases {
				guard let nTile = board.value(at: coord.offset(direction: dir)) as? TraceTile else { continue }
				if nTile.isDamaged { damageDirs.append(dir) }
				else if let shape = nTile.shape, shape.entryDirections.contains(dir) { openDirs.append(dir) }
			}
			if openDirs.count > 2 || openDirs.count + damageDirs.count < 2 { return false }
			
			let forcedDirs: [AoCDir]
			if openDirs.count == 2 { forcedDirs = openDirs }
			else if openDirs.count + damageDirs.count == 2 { forcedDirs = openDirs + damageDirs }
			else { continue }
			
			let shape = TraceShape.fromExitDirections(dir1: forcedDirs[0], dir2: forcedDirs[1])
			board.setValue(TraceTile(str: shape.rawValue), at: coord)
			placed.append(coord)
			if closesSeparateLoop(at: coord, in: board, trail: trail) { return false }
			queue.append(contentsOf: AoCDir.rookCases.map { coord.offset(direction: $0) })
		}
		return true
	}
	
	// Follow the trace through `coord` in one direction. If it comes back around to `coord`
	// without passing through the path walked so far, it's a closed loop separate from the main one.
	func closesSeparateLoop(at coord: AoCCoord2D, in board: AoCGrid2D, trail: Set<AoCCoord2D>) -> Bool {
		guard let startShape = (board.value(at: coord) as? TraceTile)?.shape,
			  let firstDir = startShape.exitDirections.first else { return false }
		var pos = AoCPos2D(location: coord, direction: firstDir)
		while true {
			let next = pos.movedForward()
			if next.location == coord { return true }
			if trail.contains(next.location) { return false }
			guard let shape = (board.value(at: next.location) as? TraceTile)?.shape,
				  shape.entryDirections.contains(next.direction!) else { return false }
			pos = AoCPos2D(location: next.location, direction: shape.turned(direction: next.direction!))
		}
	}

	// Every damaged cell must become part of the loop, so it's a dead end if
	// more than two trace ends point into it, or it has fewer than two possible connections.
	func damagedCellIsViable(_ coord: AoCCoord2D, in board: AoCGrid2D) -> Bool {
		var openEnds = 0
		var candidates = 0
		for dir in AoCDir.rookCases {
			guard let tile = board.value(at: coord.offset(direction: dir)) as? TraceTile else { continue }
			if tile.isDamaged { candidates += 1 }
			else if let shape = tile.shape, shape.entryDirections.contains(dir) {
				openEnds += 1
				candidates += 1
			}
		}
		if openEnds > 2 { return false }
		if candidates < 2 { return false }
		return true
	}
	
	// Flood fill from the cell in front of the path's head, moving through damaged cells
	// and along unvisited traces (only where tiles actually connect). Every damaged cell, and every
	// unvisited trace with an end pointing into a damaged cell, must be reached or the loop can't be closed.
	func allRemainingTilesReachable(from start: AoCCoord2D, in board: AoCGrid2D, excluding trail: Set<AoCCoord2D>) -> Bool {
		guard !trail.contains(start) else { return true } // The head is closing the loop
		
		var visited: Set<AoCCoord2D> = [start]
		var stack = [start]
		while let coord = stack.popLast() {
			guard let tile = board.value(at: coord) as? TraceTile else { continue }
			for dir in AoCDir.rookCases {
				// A shape can only be left through one of its exits
				if let shape = tile.shape, !shape.exitDirections.contains(dir) { continue }
				let n = coord.offset(direction: dir)
				guard !visited.contains(n), !trail.contains(n),
					  let nTile = board.value(at: n) as? TraceTile else { continue }
				// A shape can only be entered if it has an exit facing back this way
				let connects = nTile.isDamaged || (nTile.shape?.entryDirections.contains(dir) ?? false)
				if connects {
					visited.insert(n)
					stack.append(n)
				}
			}
		}
		
		// Every damaged cell and every unvisited trace with an open end must have been reached
		return board.coords.allSatisfy { coord in
			guard !trail.contains(coord), !visited.contains(coord),
				  let tile = board.value(at: coord) as? TraceTile else { return true }
			if tile.isDamaged { return false }
			guard let shape = tile.shape else { return true }
			return !shape.exitDirections.contains { dir in
				(board.value(at: coord.offset(direction: dir)) as? TraceTile)?.isDamaged ?? false
			}
		}
	}
	
	func shapeThatFits(at coord: AoCCoord2D, in board: AoCGrid2D) -> TraceShape? {
		let openTraceDirs = Set(AoCDir.rookCases.filter({ dir in
			let n = coord.offset(direction: dir)
			if let tile = board.value(at: n) as? TraceTile {
				if let shape = tile.shape {
					return shape.entryDirections.contains(dir)
				}
			}
			return false
		}))
		let damageDirs = Set(AoCDir.rookCases.filter({ dir in
			let n = coord.offset(direction: dir)
			if let tile = board.value(at: n) as? TraceTile {
				if tile.isDamaged { return true }
			}
			return false
		}))
		if openTraceDirs.count == 2 {
			let shapes = TraceShape.allCases.filter({ openTraceDirs == $0.exitDirections })
			return shapes.first
		}
		else if damageDirs.count + openTraceDirs.count == 2 {
			let shapes = TraceShape.allCases.filter({ damageDirs.union(openTraceDirs) == $0.exitDirections })
			return shapes.first
		}
		return nil
	}
	
	func shapesThatFit(at pos: AoCPos2D, in board: AoCGrid2D) -> [TraceShape] {
		// We are at a damaged TraceTile, facing pos.direction
		// If any of left, forward or right are an open end of a trace, return that
		// Otherwise, return 0...3 shapes (turn left, turn right, go straight) that go to another damaged TraceTile
		// Returning 0 shapes means a dead end
		let coords = AoCTurn.allCases.map({$0.apply(to: pos.direction!)})
			.map({($0, pos.location.offset(direction: $0))})
		
		var openDir: AoCDir?
		var damageDirs = [AoCDir]()
		for (dir, coord) in coords {
			if let tile = board.value(at: coord) as? TraceTile {
				if tile.isDamaged { damageDirs.append(dir) }
				else if let shape = tile.shape {
					if shape.entryDirections.contains(dir) {
						openDir = dir
						break
					}
				}
			}
		}
		if let openDir {
			return [TraceShape.fromExitDirections(dir1: pos.direction!.opposite, dir2: openDir)]
		}
		return damageDirs.map { TraceShape.fromExitDirections(dir1: pos.direction!.opposite, dir2: $0)}
	}
	
	func findUnconnectedTrace(in board: AoCGrid2D) -> AoCCoord2D? {
		let unconnected = board.coords.map({($0,board.value(at: $0) as? TraceTile)})
			.filter({$0.1 != nil && $0.1!.shape != nil})
			.first(where: { locTile in
				let openDirs = locTile.1!.shape!.exitDirections
				return openDirs.filter({ dir in
					if let offsetValue = board.value(at: locTile.0.offset(direction: dir)) as? TraceTile {
						return offsetValue.isDamaged
					}
					return false
				}).count > 0
			})
		return unconnected?.0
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
	
	var exitDirections: Set<AoCDir> {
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
	
	var entryDirections: Set<AoCDir> {
		return Set(exitDirections.map({$0.opposite}))
	}
	
	static func fromExitDirections(dir1: AoCDir, dir2: AoCDir) -> TraceShape {
		let dirSet = Set([dir1,dir2])
		return TraceShape.allCases.first(where: {$0.exitDirections == dirSet})!
	}
	
	func turned(direction: AoCDir) -> AoCDir {
		// Coming in one direction, exiting by another
		return entryDirections.subtracting([direction]).first!.opposite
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


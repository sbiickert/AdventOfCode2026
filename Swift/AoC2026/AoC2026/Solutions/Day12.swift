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
		
		let p1 = solvePartOne(recursionDepth: 10)

		return AoCResult(part1: "The fewest steps from left to right is \(p1)",
						 part2: "Merry Christmas!")
	}

	func solvePartOne(recursionDepth r: Int) -> Int {
		// Every room's mundane grid only has doors at the midpoints of its four edges,
		// so a room (at any recursion level) can be summarized by a 4x4 table of
		// side-to-side crossing distances. Build those tables bottom-up, one level at a time.
		var tables = Dictionary(uniqueKeysWithValues: Room.all.map { ($0.key, $0.value.mundaneSideDistances()) })
		if r > 1 {
			for _ in 2...r {
				tables = Dictionary(uniqueKeysWithValues: Room.all.map { ($0.key, $0.value.recursiveSideDistances(subTables: tables)) })
			}
		}
		return tables["T"]![Side.west.rawValue][Side.east.rawValue]
	}
	
	func parseRooms(input: [[String]]) {
		Room.all = Dictionary<String,Room>()
		for i in (0..<input.count).striding(by: 4) {
			let m = input[i][0].firstMatch(of: /"(\w+)"/)!
			let id = String(m.1)
			let rec = AoCSimpleGrid(defaultValue: ".", rule: .rook)
			rec.load(data: input[i+1])
			let mun = AoCSimpleGrid(defaultValue: "#", rule: .rook)
			mun.load(data: input[i+2])
			let room = Room(id: id, recursive: rec, mundane: mun, size: mun.extent!.width)
			Room.all[room.id] = room
		}
	}
}

struct Room {
	static var all = Dictionary<String, Room>()

	let id: String
	let recursive: AoCSimpleGrid
	let mundane: AoCSimpleGrid
	let size: Int

	/// Cells along one side of a size x size grid, as (x, y).
	private func cells(on side: Side) -> [(x: Int, y: Int)] {
		switch side {
		case .west:  return (0..<size).map { (0, $0) }
		case .east:  return (0..<size).map { (size - 1, $0) }
		case .north: return (0..<size).map { ($0, 0) }
		case .south: return (0..<size).map { ($0, size - 1) }
		}
	}

	/// Level 1: BFS through the mundane grid from each side to every other side.
	/// Result is [fromSide][toSide], with Int.max meaning unreachable.
	func mundaneSideDistances() -> [[Int]] {
		let open: [[Bool]] = (0..<size).map { y in
			(0..<size).map { x in mundane.stringValue(at: AoCCoord2D(x: x, y: y)) == "." }
		}
		var result = Array(repeating: Array(repeating: Int.max, count: 4), count: 4)
		for from in Side.allCases {
			var dist = Array(repeating: Array(repeating: -1, count: size), count: size)
			var queue = [(x: Int, y: Int)]()
			for c in cells(on: from) where open[c.y][c.x] {
				dist[c.y][c.x] = 0
				queue.append(c)
			}
			var head = 0
			while head < queue.count {
				let (x, y) = queue[head]
				head += 1
				for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
					let nx = x + dx, ny = y + dy
					guard nx >= 0, nx < size, ny >= 0, ny < size, open[ny][nx], dist[ny][nx] < 0 else { continue }
					dist[ny][nx] = dist[y][x] + 1
					queue.append((nx, ny))
				}
			}
			for to in Side.allCases {
				let reached = cells(on: to).map { dist[$0.y][$0.x] }.filter { $0 >= 0 }
				result[from.rawValue][to.rawValue] = reached.min() ?? Int.max
			}
		}
		return result
	}

	/// Level k+1: treat this room's recursive grid as size x size sub-rooms, each summarized
	/// by its level-k table in `subTables`. Dijkstra over states (sub-room x, y, side it's at),
	/// where crossing a sub-room costs its table entry and stepping into a neighbour costs 1.
	func recursiveSideDistances(subTables: [String: [[Int]]]) -> [[Int]] {
		let sub: [[[[Int]]]] = (0..<size).map { y in
			(0..<size).map { x in subTables[recursive.stringValue(at: AoCCoord2D(x: x, y: y))]! }
		}
		func index(_ x: Int, _ y: Int, _ side: Int) -> Int { (y * size + x) * 4 + side }

		var result = Array(repeating: Array(repeating: Int.max, count: 4), count: 4)
		for from in Side.allCases {
			var dist = Array(repeating: Int.max, count: size * size * 4)
			var heap = MinHeap()
			for c in cells(on: from) {
				dist[index(c.x, c.y, from.rawValue)] = 0
				heap.push((0, c.x, c.y, from.rawValue))
			}
			while let (d, x, y, side) = heap.pop() {
				if d > dist[index(x, y, side)] { continue }
				// Cross the sub-room to another of its sides
				for other in 0..<4 {
					let cost = sub[y][x][side][other]
					if cost == Int.max { continue }
					let nd = d + cost
					if nd < dist[index(x, y, other)] {
						dist[index(x, y, other)] = nd
						heap.push((nd, x, y, other))
					}
				}
				// Step through the door into the adjacent sub-room
				let s = Side(rawValue: side)!
				let nx = x + s.delta.dx, ny = y + s.delta.dy
				if nx >= 0, nx < size, ny >= 0, ny < size {
					let nside = s.opposite.rawValue
					if d + 1 < dist[index(nx, ny, nside)] {
						dist[index(nx, ny, nside)] = d + 1
						heap.push((d + 1, nx, ny, nside))
					}
				}
			}
			for to in Side.allCases {
				result[from.rawValue][to.rawValue] = cells(on: to).map { dist[index($0.x, $0.y, to.rawValue)] }.min() ?? Int.max
			}
		}
		return result
	}
}

/// The four edges of a room; each has a single door at its midpoint in the mundane grid.
enum Side: Int, CaseIterable {
	case west = 0, east, north, south

	/// Direction to step to leave a room through this side.
	var delta: (dx: Int, dy: Int) {
		switch self {
		case .west:  return (-1, 0)
		case .east:  return (1, 0)
		case .north: return (0, -1)
		case .south: return (0, 1)
		}
	}

	var opposite: Side {
		switch self {
		case .west:  return .east
		case .east:  return .west
		case .north: return .south
		case .south: return .north
		}
	}
}

/// Minimal binary min-heap keyed on distance, for Dijkstra.
struct MinHeap {
	typealias Element = (dist: Int, x: Int, y: Int, side: Int)
	private var items = [Element]()

	mutating func push(_ e: Element) {
		items.append(e)
		var i = items.count - 1
		while i > 0 {
			let parent = (i - 1) / 2
			if items[parent].dist <= items[i].dist { break }
			items.swapAt(parent, i)
			i = parent
		}
	}

	mutating func pop() -> Element? {
		guard !items.isEmpty else { return nil }
		items.swapAt(0, items.count - 1)
		let top = items.removeLast()
		var i = 0
		while true {
			let l = 2 * i + 1, r = l + 1
			var smallest = i
			if l < items.count && items[l].dist < items[smallest].dist { smallest = l }
			if r < items.count && items[r].dist < items[smallest].dist { smallest = r }
			if smallest == i { break }
			items.swapAt(i, smallest)
			i = smallest
		}
		return top
	}
}

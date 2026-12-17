//
//  Day11.swift
//  AoC2026
//

import Foundation

class Day11: AoCSolution {
	override init() {
		super.init()
		day = 11
		self.name = "Sprawling Warehouse"
		self.emptyLinesIndicateMultipleInputs = true
	}
	
	override func solve(_ input: AoCInput) -> AoCResult {
		super.solve(input)
		
		let instructions = input.textLines.map { Instruction(defn: $0) }
		
		let p1 = solvePartOne(instructions)
//		testIfP2InputsResultIn2026(instructions)
		
		let p2 = solvePartTwo(instructions)
		
		return AoCResult(part1: "The id of π is \(p1)",
						 part2: "The number of ids that can produce 2026 is \(p2)")
	}
	
	func solvePartOne(_ instructions: [Instruction]) -> Int {
		return resultForInput(2026, instructions: instructions)
	}
	
	func resultForInput(_ input: Int, instructions: [Instruction]) -> Int {
		var acc = input
		for instruction in instructions {
			acc = instruction.value(acc: acc)
		}
		return acc
	}

	func solvePartTwo(_ instructions: [Instruction]) -> Int {
		let bound = 1 << 60   // stands in for ±infinity; stays well inside Int64
		var segs: [(lo: Int, hi: Int, n: Int)] = [(-bound, bound, 1)]

		for ins in instructions {
			var moved = [(lo: Int, hi: Int, n: Int)]()
			for s in segs {
				// Split [lo, hi] into the condition-true part and the condition-false part
				var t = (s.lo, s.hi), f: (Int, Int)? = nil
				if let k = ins.ifNum {
					if ins.ifOp == ">" { t = (max(s.lo, k + 1), s.hi); f = (s.lo, min(s.hi, k)) }
					else               { t = (s.lo, min(s.hi, k - 1)); f = (max(s.lo, k), s.hi) }
				}
				if let f, f.0 <= f.1 { moved.append((f.0, f.1, s.n)) }
				if t.0 <= t.1 {
					if let n1 = ins.n1 {   // n1 - acc: reflect
						moved.append((n1 - t.1, n1 - t.0, s.n))
					} else {               // acc ± n2: shift
						let d = ins.addSub == "+" ? ins.n2! : -ins.n2!
						moved.append((t.0 + d, t.1 + d, s.n))
					}
				}
			}
			// Sweep: add counts where pieces overlap, then merge equal neighbours
			var events = [Int: Int]()
			for m in moved { events[m.lo, default: 0] += m.n; events[m.hi + 1, default: 0] -= m.n }
			let pts = events.keys.sorted()
			segs = []
			var run = 0
			for (p, q) in zip(pts, pts.dropFirst()) {
				run += events[p]!
				guard run != 0 else { continue }
				if let last = segs.last, last.n == run, last.hi == p - 1 { segs[segs.count - 1].hi = q - 1 }
				else { segs.append((p, q - 1, run)) }
			}
		}
		return segs.first { $0.lo <= 2026 && 2026 <= $0.hi }?.n ?? 0
	}
}

struct Instruction {
	let defn: String
	
	var n1: Int?
	var n2: Int?
	var addSub: String?
	var ifNum: Int?
	var ifOp = ">"
	
	init(defn: String) {
		self.defn = defn
		
		let m = defn.firstMatch(of: /([\w-]+) ([+-]) ([-\w]+)/)!
		if m.1 == "acc" {
			n2 = Int(String(m.3))!
		}
		else {
			n1 = Int(String(m.1))!
		}
		addSub = String(m.2)
		if let mIf = defn.firstMatch(of: /if acc ([<>]) ([\d-]+)/) {
			ifOp = String(mIf.1)
			ifNum = Int(String(mIf.2))
		}
	}
	
	func value(acc: Int) -> Int {
		let newAcc = addSub == "+" ? (n1 ?? acc) + (n2 ?? acc) : (n1 ?? acc) - (n2 ?? acc)
		if let ifNum {
			if ifOp == ">" {
				return acc > ifNum ? newAcc : acc
			}
			return acc < ifNum ? newAcc : acc
		}
		
		return newAcc
	}
}

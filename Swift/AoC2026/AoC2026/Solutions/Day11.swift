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
		var ids = Set([2026])
		for instruction in instructions.reversed() {
			var outputs = Set<Int>()
			for id in ids {
				let results = instruction.validInputsFor(output: id)
				outputs = outputs.union(results)
			}
			ids = outputs
			print(ids.count)
		}
		return ids.count
	}
	
	func testIfP2InputsResultIn2026(_ instructions: [Instruction]) {
		let str = "412, 415, 416, 421, 422, 423, 424, 429, 430, 433, 438, 441, 442, 447, 448, 449, 450, 455, 456, 459, 460, 463, 464, 469, 470, 471, 472, 477, 478, 481, 486, 489, 490, 495, 496, 497, 498, 503, 504, 507"
		let ids = str.split(separator: ", ").compactMap({ Int($0) })
		for id in ids {
			let acc = resultForInput(id, instructions: instructions)
			assert(acc == 2026)
		}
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
	
	func validInputsFor(output id: Int) -> [Int] {
		var potentialInputs = [Int]()
		
		if ifNum != nil { potentialInputs.append(id)}
		
		if n1 == nil { // Solving for n1
			potentialInputs.append(addSub == "+" ? id - n2! : id + n2!)
		}
		else {         // Solving for n2
			potentialInputs.append(addSub == "+" ? id - n1! : -1 * (id - n1!))
		}
		
		// If the modified input does not pass the test, then pass id as well
		let validInputs = potentialInputs.filter( { input in
			return value(acc: input) == id
		})

		return validInputs
	}
}

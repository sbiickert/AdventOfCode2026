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
		
		return AoCResult(part1: "The id of π is \(p1)",
						 part2: "sync")
	}
	
	func solvePartOne(_ instructions: [Instruction]) -> Int {
		var acc = 2026
		for instruction in instructions {
			acc = instruction.value(acc: acc)
		}
		return acc
	}
}

struct Instruction {
	let defn: String
	
	func value(acc: Int) -> Int {
		let m = defn.firstMatch(of: /([\w-]+) ([+-]) ([-\w]+)/)!
		var n1:Int?
		var n2:Int?
		if m.1 == "acc" {
			n1 = acc
			n2 = Int(String(m.3))!
		}
		else {
			n2 = acc
			n1 = Int(String(m.1))!
		}
		let newAcc = m.2 == "+" ? n1! + n2! : n1! - n2!
		
		if let mIf = defn.firstMatch(of: /if acc ([<>]) ([\d-]+)/) {
			let op = String(mIf.1)
			let num = Int(String(mIf.2))!
			if op == ">" {
				return acc > num ? newAcc : acc
			}
			return acc < num ? newAcc : acc
		}
		
		return newAcc
	}
}

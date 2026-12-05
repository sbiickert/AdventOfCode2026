//
//  Day05.swift
//  AoC2026
//

import Foundation

class Day05: AoCSolution {
	override init() {
		super.init()
		day = 05
		self.name = "Rhythmic Factory"
		self.emptyLinesIndicateMultipleInputs = true
	}
	
	override func solve(_ input: AoCInput) -> AoCResult {
		super.solve(input)
		
		testButtons()

		let buttons = input.textLines[0]
			.split(separator: " ")
			.map({MicrowaveButton(defn: String($0))})
		
		let p1 = solvePartOne(buttons)
		let p2 = solvePartTwo(buttons)

		return AoCResult(part1: "\(p1) is the sum of possible values with 3 presses",
						 part2: "\(p2) is the sum of all possible values")
	}
	
	func solvePartOne(_ buttons: [MicrowaveButton]) -> Int {
		var cache = Dictionary<String, Set<String>>()
		let results = pressPartOne(buttons: buttons, currentValue: "0", depth: 1, cache: &cache)
		return results.compactMap(Int.init).reduce(0, +)
	}
	
	func pressPartOne(buttons: [MicrowaveButton],
					  currentValue: String,
					  depth: Int,
					  cache: inout Dictionary<String, Set<String>>) -> Set<String>
	{
		if let results = cache["\(currentValue) V \(depth)"] { return results }
		var results = Set<String>()
		guard depth <= 3 else { return results }
		
		for button in buttons {
			let result = button.apply(to: currentValue)
			results.insert(result)
			let recursive = pressPartOne(buttons: buttons, currentValue: result, depth: depth + 1, cache: &cache)
			results.formUnion(recursive)
		}
		
		cache["\(currentValue) V \(depth)"] = results
		return results
	}
	
	func solvePartTwo(_ buttons: [MicrowaveButton]) -> Int {
		var values = Set<String>()
		pressPartTwo(buttons: buttons, currentValue: "0", seen: &values)
		return values.compactMap(Int.init).reduce(0, +)
	}
	
	func pressPartTwo(buttons: [MicrowaveButton],
					  currentValue: String,
					  seen values: inout Set<String>)
	{
		if values.contains(currentValue) { return }
		values.insert(currentValue)
		
		for button in buttons {
			let result = button.apply(to: currentValue)
			pressPartTwo(buttons: buttons, currentValue: result, seen: &values)
		}
	}

	func testButtons() {
		assert(MicrowaveButton(defn: "[3]").apply(to: "0") == "3")
		assert(MicrowaveButton(defn: "[3]").apply(to: "3") == "33")
		assert(MicrowaveButton(defn: "[*11]").apply(to: "0") == "0")
		assert(MicrowaveButton(defn: "[*11]").apply(to: "123") == "1353")
		assert(MicrowaveButton(defn: "[/7]").apply(to: "118") == "16")
		assert(MicrowaveButton(defn: "[/7]").apply(to: "16") == "2")
		assert(MicrowaveButton(defn: "[1->8]").apply(to: "101") == "808")
		assert(MicrowaveButton(defn: "[0->8]").apply(to: "0") == "8")
		assert(MicrowaveButton(defn: "[oct]").apply(to: "123") == "173")
		assert(MicrowaveButton(defn: "[oct]").apply(to: "173") == "255")
		assert(MicrowaveButton(defn: "[bksp]").apply(to: "1") == "0")
		assert(MicrowaveButton(defn: "[bksp]").apply(to: "26") == "2")
		assert(MicrowaveButton(defn: "[bksp]").apply(to: "123") == "12")
		assert(MicrowaveButton(defn: "[3]").apply(to: "1234") == "1234")
	}
}

enum MicrowaveButtonType {
	case append
	case multiply
	case divide
	case replace
	case octal
	case bksp
}

struct MicrowaveButton {
	let type: MicrowaveButtonType
	let value1: Int?
	let value2: Int?
	let defn: String
	
	init(defn: String) {
		self.defn = defn
		if let m = defn.firstMatch(of: /\[(\d+)\]/) {
			self.type = .append
			self.value1 = Int(m.1)
			self.value2 = nil
		}
		else if let m = defn.firstMatch(of: /\[\*(\d+)\]/) {
			self.type = .multiply
			self.value1 = Int(m.1)
			self.value2 = nil
		}
		else if let m = defn.firstMatch(of: /\[\/(\d+)\]/) {
			self.type = .divide
			self.value1 = Int(m.1)
			self.value2 = nil
		}
		else if let m = defn.firstMatch(of: /\[(\d+)\-\>(\d+)\]/) {
			self.type = .replace
			self.value1 = Int(m.1)
			self.value2 = Int(m.2)
		}
		else if defn == "[oct]" {
			self.type = .octal
			self.value1 = nil
			self.value2 = nil
		}
		else if defn == "[bksp]" {
			self.type = .bksp
			self.value1 = nil
			self.value2 = nil
		}
		else {
			self.type = .append
			self.value1 = nil
			self.value2 = nil
		}
	}
	
	func apply(to original: String) -> String {
		var result = ""
		
		switch self.type {
		case .append:
			result = original == "0" ? String(value1!) :
				original.appending(String(value1!))
		case .bksp:
			result = String(original.dropLast(1))
			if result.isEmpty { result = "0" }
		case .divide:
			result = String(Int(original)! / value1!)
		case .multiply:
			result = String(Int(original)! * value1!)
		case .octal:
			result = String(Int(original)!, radix: 8)
		case .replace:
			result = original.replacingOccurrences(of: String(value1!), with: String(value2!))
		}
		
		if result.count > 4 { return original } // Part 2 constraint
		
		return result
	}
}

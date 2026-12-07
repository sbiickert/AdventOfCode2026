//
//  Day07.swift
//  AoC2026
//

import Foundation

class Day07: AoCSolution {
	override init() {
		super.init()
		day = 07
		self.name = "Lava Flows"
		self.emptyLinesIndicateMultipleInputs = true
	}
	
	override func solve(_ input: AoCInput) -> AoCResult {
		super.solve(input)
		
		let instructions = input.textLines.map({ShovelInstruction(defn: $0)})
		
		let p1 = solvePartOne(instructions)
		
		return AoCResult(part1: "Shovel is at \(p1)",
						 part2: "sync")
	}
	
	func solvePartOne(_ instructions: [ShovelInstruction]) -> AoCCoord2D {
		var iDict = Dictionary<String, [ShovelInstruction]>()
		for instruction in instructions {
			var array = iDict[instruction.id, default: [ShovelInstruction]()]
			array.append(instruction)
			iDict[instruction.id] = array
		}
		
		let location = determineLocation(of: "SHOVEL", in: &iDict)!
		
		return location
	}
	
	func determineLocation(of key: String, in iDict: inout Dictionary<String, [ShovelInstruction]>) -> AoCCoord2D? {
		let iArray = iDict[key]!
		
		let instructionWithKnownLocation = iArray.first(where: {$0.knownLocation != nil})
		if let instructionWithKnownLocation  { return instructionWithKnownLocation.knownLocation! }
		
		for i in iArray {
			if i.type == .offset {
				if let otherLoc = determineLocation(of: i.other1!, in: &iDict) {
					let loc = otherLoc + i.offset!
					iDict[key] = [i.assignLocation(loc)]
					return loc
				}
			}
			else { // i.type == .between
				if let loc1 = determineLocation(of: i.other1!, in: &iDict),
				   let loc2 = determineLocation(of: i.other2!, in: &iDict)
				{
					let midway = AoCCoord2D(x: (loc1.x + loc2.x) / 2, y: (loc1.y + loc2.y) / 2)
					iDict[key] = [i.assignLocation(midway)]
					return midway
				}
			}
		}
		return nil
	}
}

enum ShovelInstructionType {
	case at
	case between
	case offset
}

struct ShovelInstruction {
	let type: ShovelInstructionType
	let id: String
	let offset: AoCCoord2D?
	let other1: String?
	let other2: String?
	let knownLocation: AoCCoord2D?
	
	init(defn: String) {
		if let m = defn.firstMatch(of: /(\w+) is between (\w+) and (\w+)/) {
			type = .between
			id = String(m.1)
			offset = nil
			other1 = String(m.2)
			other2 = String(m.3)
			knownLocation = nil
		}
		else if let m = defn.firstMatch(of: /(\w+) is at (\d+),(\d+)/) {
			type = .at
			id = String(m.1)
			offset = nil
			other1 = nil
			other2 = nil
			knownLocation = AoCCoord2D(x: Int(String(m.2))!, y: Int(String(m.3))!)
		}
		else if let m = defn.firstMatch(of: /(\w+) is ([+-]\d+),([+-]\d+) from (\w+)/) {
			type = .offset
			id = String(m.1)
			offset = AoCCoord2D(x: Int(String(m.2))!, y: Int(String(m.3))!)
			other1 = String(m.4)
			other2 = nil
			knownLocation = nil
		}
		else {
			assert(true == false, "Error parsing \(defn)")
			type = .at
			self.id = "ERROR"
			offset = nil
			other1 = nil
			other2 = nil
			knownLocation = nil
		}
	}
	
	init(id: String, type: ShovelInstructionType, offset: AoCCoord2D?, other1: String?, other2: String?, location: AoCCoord2D?) {
		self.id = id
		self.type = type
		self.offset = offset
		self.other1 = other1
		self.other2 = other2
		self.knownLocation = location
	}
	
	func assignLocation(_ coord: AoCCoord2D) -> ShovelInstruction {
		return ShovelInstruction(id: self.id,
								 type: self.type,
								 offset: self.offset,
								 other1: self.other1,
								 other2: self.other2,
								 location: coord)
	}
}

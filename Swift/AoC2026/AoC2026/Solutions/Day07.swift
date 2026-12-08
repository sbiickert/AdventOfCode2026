//
//  Day07.swift
//  AoC2026
//

import Foundation
import Algorithms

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

		var iDict = instructionListToDict(instructions)
		let p1 = solvePartOne(&iDict)
		
		let p2 = solvePartTwo(instructions)

		return AoCResult(part1: "Shovel is at \(p1)",
						 part2: "Quantum uncertainty is at \(p2)")
	}
	
	func solvePartOne(_ iDict: inout Dictionary<String, [ShovelInstruction]>) -> AoCCoord2D {
		let trace = Array<String>()
		let location = determineLocation(of: "SHOVEL", in: &iDict, trace: trace)!
		return location
	}
	
	func solvePartTwo(_ instructions: [ShovelInstruction]) -> AoCCoord2D {
		let target = "X"
		// Does not apply to test data
		guard instructions.contains(where: {$0.id == target || $0.other1 == target || $0.other2 == target}) else {
			return AoCCoord2D.origin
		}

		// Each instruction is a linear equation, and the x and y axes are independent,
		// so solve each axis as its own system of simultaneous equations.
		let xEquations = instructions.map({LinearEquation(instruction: $0, axis: \.x)})
		let yEquations = instructions.map({LinearEquation(instruction: $0, axis: \.y)})

		guard let x = solveLinearSystem(xEquations, for: target),
			  let y = solveLinearSystem(yEquations, for: target) else {
			print("\(target) is not uniquely determined by the instructions")
			return AoCCoord2D.origin
		}
		return AoCCoord2D(x: Int(x.rounded()), y: Int(y.rounded()))
	}

	/// Incremental Gauss-Jordan elimination. Returns the value of `target` if the system pins it down.
	func solveLinearSystem(_ equations: [LinearEquation], for target: String) -> Double? {
		var pivots = [(variable: String, row: LinearEquation)]()

		for var eq in equations {
			// Remove every already-pivoted variable from the new row
			for p in pivots {
				if let c = eq.coeffs[p.variable] { eq.subtract(p.row, times: c) }
			}
			// Nothing left means the equation was redundant (or inconsistent)
			guard let (v, c) = eq.coeffs.first else { continue }

			// Normalize so the pivot coefficient is 1
			eq.coeffs = eq.coeffs.mapValues({$0 / c})
			eq.constant /= c

			// Keep the system fully reduced by removing v from earlier rows
			for i in pivots.indices {
				if let c2 = pivots[i].row.coeffs[v] { pivots[i].row.subtract(eq, times: c2) }
			}
			pivots.append((v, eq))
		}

		// Target is determined only if some row reads 1 * target = constant
		guard let row = pivots.first(where: {$0.row.coeffs.count == 1 && $0.row.coeffs[target] != nil})?.row else {
			return nil
		}
		return row.constant / row.coeffs[target]!
	}

	func determineLocation(of key: String,
						   in iDict: inout Dictionary<String, [ShovelInstruction]>,
						   trace: Array<String>) -> AoCCoord2D? {
		var location: AoCCoord2D? = nil
		if trace.contains(key) { return location }
		var mTrace = trace
		mTrace.append(key)
//		if mTrace.first! == "X" {print(mTrace)}
					
		let instructionWithKnownLocation = iDict[key]!.first(where: {$0.knownLocation != nil})
		if let instructionWithKnownLocation  { return instructionWithKnownLocation.knownLocation! }
		
		for index in 0..<iDict[key]!.count {
			let instruction = iDict[key]![index]
			
			if instruction.type == .offset {
				if let otherLoc = determineLocation(of: instruction.other1!,
													in: &iDict,
													trace: mTrace) {
					location = otherLoc + instruction.offset!
					let updatedInstruction = instruction.assignLocation(location!)
					iDict[key]![index] = updatedInstruction
				}
			}
			else if instruction.type == .between {
				if let loc1 = determineLocation(of: instruction.other1!, in: &iDict, trace: mTrace),
				   let loc2 = determineLocation(of: instruction.other2!, in: &iDict, trace: mTrace)
				{
					location = AoCCoord2D(x: (loc1.x + loc2.x) / 2, y: (loc1.y + loc2.y) / 2)
					let updatedInstruction = instruction.assignLocation(location!)
					iDict[key]![index] = updatedInstruction
				}
			}
			else { // instruction.type == .beyond
				if let loc1 = determineLocation(of: instruction.other1!, in: &iDict, trace: mTrace),
				   let loc2 = determineLocation(of: instruction.other2!, in: &iDict, trace: mTrace)
				{
					let delta = loc1 - loc2
					location = loc2 - delta
					let updatedInstruction = instruction.assignLocation(location!)
					iDict[key]![index] = updatedInstruction
				}
			}
		}
		return location
	}
	
	func instructionListToDict(_ instructions: [ShovelInstruction]) -> Dictionary<String, [ShovelInstruction]> {
		var iDict = Dictionary<String, [ShovelInstruction]>()
		for instruction in instructions {
			var array = iDict[instruction.id, default: [ShovelInstruction]()]
			array.append(instruction)
			iDict[instruction.id] = array
		}
		return iDict
	}

	func addAllInversions(_ instructions: [ShovelInstruction]) -> [ShovelInstruction] {
		var result = Set<ShovelInstruction>()
		
		for instruction in instructions {
			result.insert(instruction)
			let inversions = instruction.inverted()
			result.formUnion(inversions)
		}
		
		return Array(result)
	}
	
	func instructionsReferencing(key: String,
								 in iDict: Dictionary<String, [ShovelInstruction]>) -> [ShovelInstruction] {
		var refs = [ShovelInstruction]()
		for (_, instructions) in iDict {
			for instruction in instructions {
				if instruction.other1 == key || instruction.other2 == key {
					refs.append(instruction)
				}
			}
		}
		return refs
	}
}

enum ShovelInstructionType {
	case at
	case between
	case offset
	case beyond
}

struct ShovelInstruction: Hashable {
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
	
	func inverted() -> [ShovelInstruction] {
		switch type {
		case .at:
			//assert(true == false, "Tried to invert 'at'")
			return [self]
		case .between:
			// B is between A and C
			// A is beyond B and C
			// C is beyond A and B
			return [
				ShovelInstruction(id: other1!,
								  type: .beyond,
								  offset: nil,
								  other1: id,
								  other2: other2,
								  location: nil),
				ShovelInstruction(id: other2!,
								  type: .beyond,
								  offset: nil,
								  other1: other1,
								  other2: id,
								  location: nil)
			]
			
		case .beyond:
			// C is beyond A and B
			// B is between A and C
			return [ShovelInstruction(id: other1!,
									  type: .between,
									  offset: nil,
									  other1: id,
									  other2: other2,
									  location: nil)]
			
		case .offset:
			// A is X,Y from B
			// B is -X,-Y from A
			return [ShovelInstruction(id: other1!,
									 type: .offset,
									 offset: AoCCoord2D(x: offset!.x * -1, y: offset!.y * -1),
									 other1: id,
									 other2: nil,
									 location: nil)]
		}
	}
}

/// A single-axis linear equation: sum(coeffs[v] * v) == constant
struct LinearEquation {
	var coeffs = Dictionary<String, Double>()
	var constant: Double = 0

	init(instruction i: ShovelInstruction, axis: KeyPath<AoCCoord2D, Int>) {
		switch i.type {
		case .at: // P = c
			add(i.id, 1)
			constant = Double(i.knownLocation![keyPath: axis])
		case .offset: // A - B = d
			add(i.id, 1)
			add(i.other1!, -1)
			constant = Double(i.offset![keyPath: axis])
		case .between: // 2B - A - C = 0
			add(i.id, 2)
			add(i.other1!, -1)
			add(i.other2!, -1)
		case .beyond: // C = 2B - A, i.e. C - 2B + A = 0 (only produced by inversion)
			add(i.id, 1)
			add(i.other2!, -2)
			add(i.other1!, 1)
		}
	}

	/// Accumulates so repeated ids in one instruction combine correctly
	mutating func add(_ v: String, _ c: Double) {
		coeffs[v, default: 0] += c
	}

	/// self -= factor * other, dropping coefficients that cancel to zero
	mutating func subtract(_ other: LinearEquation, times factor: Double) {
		for (v, c) in other.coeffs {
			let n = coeffs[v, default: 0] - factor * c
			coeffs[v] = abs(n) < 1e-9 ? nil : n
		}
		constant -= factor * other.constant
	}
}

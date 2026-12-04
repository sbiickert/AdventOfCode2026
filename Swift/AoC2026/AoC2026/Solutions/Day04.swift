//
//  Day04.swift
//  AoC2026
//

import Foundation

class Day04: AoCSolution {
	override init() {
		super.init()
		day = 04
		self.name = "Perilous Pier"
		self.emptyLinesIndicateMultipleInputs = true
	}
	
	override func solve(_ input: AoCInput) -> AoCResult {
		super.solve(input)
		
		let barcodes = input.textLines.map { Barcode(defn: $0) }
		let p1 = solvePart(barcodes)
		
		let longInput = input.textLines.joined()
		let longBarcode = [Barcode(defn: longInput)]
		let p2 = solvePart(longBarcode)
		
		return AoCResult(part1: "The sum of shortest instructions is \(p1)",
						 part2: "The sum for the single barcode is \(p2)")
	}
	
	func solvePart(_ barcodes:[Barcode]) -> Int {
		let temp = barcodes.map({$0.shortestPrintingInstructionSet})
		return temp.map({$0.count}).reduce(0, +)
	}
}

struct Barcode {
	let defn: String
	let colors: [BarcodeColor]
	
	init(defn: String) {
		self.defn = defn
		self.colors = defn.compactMap { BarcodeColor(rawValue: String($0)) }
	}
	
	var shortestPrintingInstructionSet: [BarcodeColor] {
		// Try increasing lengths until success
		var length = 1
		
		while true {
			var instructions = Array(repeating: BarcodeColor.illegible, count: length)
			var bOK = true
			fail: for offset in 0..<length {
				var index = offset
				while index < colors.count {
					if instructions[offset] == .illegible { instructions[offset] = colors[index] }
					else if colors[index] == .illegible   {}
					else if colors[index] != instructions[offset] {
						bOK = false
						break fail
					}
					index += length
				}
			}
			if bOK {
				return instructions
			}
			length += 1
		}
		
		return [] // Should never happen
	}
}

enum BarcodeColor: String, CaseIterable {
	case r = "r"
	case o = "o"
	case y = "y"
	case g = "g"
	case b = "b"
	case v = "v"
	case illegible = "?"
}

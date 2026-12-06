//
//  Day06.swift
//  AoC2026
//

import Foundation

class Day06: AoCSolution {
	override init() {
		super.init()
		day = 06
		self.name = "Obscured Airfield"
		self.emptyLinesIndicateMultipleInputs = true
	}
	
	override func solve(_ input: AoCInput) -> AoCResult {
		super.solve(input)
		
		let allLights = parseLights(input.textLines)
		
		let grid = buildGrid(lights: allLights)
		let p1 = solvePartOne(lightsGrid: grid)
		
		let isTest = input.fileName.contains("test")
		let p2LightID = isTest ? 7 : 2026
		let p2TestCoords = isTest ?
			[1: AoCCoord2D(x: 11, y: 20), 2: AoCCoord2D(x: 10, y: 22), 3: AoCCoord2D(x: 12, y: 20)] :
			[1: AoCCoord2D(x: 47, y: 30), 2: AoCCoord2D(x: 29, y: 59), 3: AoCCoord2D(x: 56, y: 35)]
		let p2 = solvePartTwo(lightsGrid: grid, target: p2LightID, alignment: p2TestCoords)
		
		return AoCResult(part1: "The center light is \(p1)",
						 part2: "The coordinates of light \(p2LightID) are \(p2)")
	}
	
	func solvePartOne(lightsGrid grid: AoCGrid2D) -> Int {
		let center = grid.extent!.center!
		let centerLight = grid.value(at: center) as! AirfieldLight
		return centerLight.id
	}
	
	func solvePartTwo(lightsGrid grid: AoCGrid2D,
					  target: Int,
					  alignment: Dictionary<Int, AoCCoord2D>) -> AoCCoord2D {
		let ids = alignment.keys.sorted()
		let targetDeltas = deltas(of: ids.map({alignment[$0]!}), from: alignment[ids.first!]!)

//		print("Original")
//		grid.draw()
		
		var currentDeltas = deltas(of: ids.compactMap({coordsOfLight(id: $0, in: grid)}),
								   from: coordsOfLight(id: ids.first!, in: grid)!)
		
		var modifiedGrid = grid
		while targetDeltas != currentDeltas {
			for _ in 1..<4 {
				modifiedGrid = modifiedGrid.rotated(direction: .right)
				currentDeltas = deltas(of: ids.compactMap({coordsOfLight(id: $0, in: modifiedGrid)}),
										   from: coordsOfLight(id: ids.first!, in: modifiedGrid)!)
//				print("Rotated")
//				modifiedGrid.draw()
				if targetDeltas == currentDeltas { break }
			}
			if targetDeltas != currentDeltas {
				modifiedGrid = modifiedGrid.flipped(direction: .north)
				currentDeltas = deltas(of: ids.compactMap({coordsOfLight(id: $0, in: modifiedGrid)}),
										   from: coordsOfLight(id: ids.first!, in: modifiedGrid)!)
//				print("Flipped")
//				modifiedGrid.draw()
			}
		}
		
		let shift = alignment[ids.first!]! - coordsOfLight(id: ids.first!, in: modifiedGrid)!
		let targetCoord = coordsOfLight(id: target, in: modifiedGrid)!
		
		return targetCoord + shift
	}
	
	func buildGrid(lights: Dictionary<Int, AirfieldLight>) -> AoCGrid2D {
		let grid = AoCDictionaryGrid(defaultValue: ".", rule: .rook)
		var positionedIDs = Set<Int>()
		
		// Get a corner light and set it at origin
		let corner = lights.values.filter({$0.connectedIDs.count == 2}).first!
		var p = AoCCoord2D.origin
		grid.setValue(corner, at: p)
		positionedIDs.insert(corner.id)
		
		while lights.count > positionedIDs.count {
			let (pe,ps,pse) = offsets(from: p)
			let anchorLight = grid.value(at: p) as! AirfieldLight

			if (grid.stringValue(at: pe) == ".") {
				if let eastLightID = anchorLight.connectedIDs.subtracting(positionedIDs).first {
					let eastLight = lights[eastLightID]!
					grid.setValue(eastLight, at: pe)
					positionedIDs.insert(eastLightID)
				}
				else {
					// Go to the next row
					p = AoCCoord2D(x: 0, y: p.y + 1)
				}
			}
			else if (grid.stringValue(at: ps) == ".") {
				let southLightID = anchorLight.connectedIDs
					.subtracting(positionedIDs)
					.first!
				let southLight = lights[southLightID]!
				grid.setValue(southLight, at: ps)
				positionedIDs.insert(southLightID)
			}
			else if (grid.stringValue(at: pse) == ".") {
				let eastLight = grid.value(at: pe) as! AirfieldLight
				let southLight = grid.value(at: ps) as! AirfieldLight
				let seLightID = eastLight.connectedIDs
					.intersection(southLight.connectedIDs)
					.first(where: {!positionedIDs.contains(($0))})!
				let seLight = lights[seLightID]!
				grid.setValue(seLight, at: pse)
				positionedIDs.insert(seLightID)
				
				// Move over
				p = p.offset(direction: .east)
			}
			
//			grid.draw()
		}
		
		return grid
	}
	
	func offsets(from p: AoCCoord2D) -> (AoCCoord2D,AoCCoord2D,AoCCoord2D) {
		return (p.offset(direction: .east), p.offset(direction: .south), p.offset(direction: .se))
	}
	
	func deltas(of coords:[AoCCoord2D], from p: AoCCoord2D) -> [AoCCoord2D] {
		return coords.map { p - $0 }
	}
	
	func coordsOfLight(id: Int, in grid: AoCGrid2D) -> AoCCoord2D? {
		for c in grid.coords {
			if (grid.value(at: c) as! AirfieldLight).id == id { return c }
		}
		return nil
	}
	
	func parseLights(_ input: [String]) -> Dictionary<Int, AirfieldLight> {
		var lights = Dictionary<Int, AirfieldLight>()
		
		for line in input {
			let parts = line.split(separator: "-")
			let id: Int = Int(parts[0])!
			let light = lights[id, default: AirfieldLight(id: id)]
			let otherIDs = parts[1].split(separator: ",").compactMap({Int($0)})
			for otherID in otherIDs {
				let otherLight = lights[otherID, default: AirfieldLight(id: otherID)]
				light.addConnection(id: otherID)
				otherLight.addConnection(id: id)
				lights[id] = light
				lights[otherID] = otherLight
			}
		}
//		for light in lights.values {//.filter({$0.connectedIDs.count == 2}) {
//			print(light)
//		}
		
		return lights
	}
}

class AirfieldLight: CustomDebugStringConvertible, AoCGridRenderable {
	var glyph: String {
		return String(id % 10) // The last digit of the id
	}
	
	var debugDescription: String {
		return "[\(id)] -> \(connectedIDs.sorted().map({String($0)}).joined(separator: ","))"
	}
	
	let id: Int
	var connectedIDs = Set<Int>()
	
	init(id: Int) {
		self.id = id
	}
	
	func addConnection(id other: Int) {
		connectedIDs.insert(other)
		assert(connectedIDs.count <= 4, "Added 5th id to full AirfieldLight")
	}
}

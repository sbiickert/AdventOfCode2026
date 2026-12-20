//
//  AoCGrid2D.swift
//  AoC 2025
//
//  Created by Simon Biickert on 2023-11-27.
//

import Foundation

protocol AoCGrid2D: AnyObject {
	var defaultValue: String {get}
	var isTiledInfinitely: Bool {get set}
	var rule: AoCAdjacencyRule {get set}
	var extent: AoCExtent2D? {get}
	var coords: [AoCCoord2D] {get}
	var histogram: Dictionary<String, Int> {get}
	var neighbourOffsets: [AoCCoord2D] {get}
	
	init(defaultValue: String, rule: AoCAdjacencyRule)
	
	func load(data: [String])
	func stringValue(at coord: AoCCoord2D) -> String
	func marker(at coord: AoCCoord2D) -> String
	func value(at coord: AoCCoord2D) -> Any
	func setValue(_ v: Any, at coord: AoCCoord2D)
	func fill(with value:String, at point:AoCCoord2D, filled: inout [AoCCoord2D]) -> Bool
	func clear(at coord: AoCCoord2D)
	func getCoords(withValue v: String) -> [AoCCoord2D]
	func neighbourCoords(at coord: AoCCoord2D) -> [AoCCoord2D]
	func neighbourCoords(at coord: AoCCoord2D, withValue s: String) -> [AoCCoord2D]
	func toString(markers: Dictionary<AoCCoord2D, String>?, drawExtent: AoCExtent2D?) -> String
	func draw()
	func draw(markers: Dictionary<AoCCoord2D, String>?, drawExtent: AoCExtent2D?)
	
	func rotated(direction: AoCTurn) -> AoCGrid2D
	func flipped(direction: AoCDir) -> AoCGrid2D
}

protocol AoCGridRenderable {
	var glyph: String {get}
}


class AoCDictionaryGrid: AoCGrid2D {
	var defaultValue: String
	fileprivate var _data = Dictionary<AoCCoord2D, Any>()
	fileprivate var _adjacencyRule: AoCAdjacencyRule = .rook
	fileprivate var _extent: AoCExtent2D?
	var isTiledInfinitely: Bool = false
	
	required init(defaultValue: String = ".", rule: AoCAdjacencyRule = .rook) {
		self.defaultValue = defaultValue
		_adjacencyRule = rule
		_extent = nil
	}
	
	func load(data: [String]) {
		for row in 0..<data.count {
			for col in 0..<data[row].count {
				let s = String(data[row][col])
				if s != defaultValue {
					self.setValue(s, at: AoCCoord2D(x: col, y: row))
				}
			}
		}
		// Default-valued cells are not stored, but the extent still has to
		// describe the whole input: otherwise a default-valued row or column at
		// the edge of the input would fall outside the grid.
		let width = data.map { $0.count }.max() ?? 0
		if width > 0 {
			expandExtent(toFit: AoCCoord2D(x: 0, y: 0))
			expandExtent(toFit: AoCCoord2D(x: width - 1, y: data.count - 1))
		}
	}

	var rule: AoCAdjacencyRule {
		get { return _adjacencyRule }
		set (newRule) { _adjacencyRule = newRule }
	}
	
	var extent: AoCExtent2D? {
		return _extent
	}

	func stringValue(at coord: AoCCoord2D) -> String {
		let val = value(at: coord)
		return AoCDictionaryGrid.transformToString(value: val)
	}
	
	func marker(at coord: AoCCoord2D) -> String {
		return String(stringValue(at: coord).last ?? "?")
	}
	
	private static func transformToString(value: Any) -> String {
		if let str = value as? String {
			return str
		}
		else if let renderable = value as? AoCGridRenderable {
			return renderable.glyph
		}
		return "\(value)"
	}
	
	func value(at coord: AoCCoord2D) -> Any {
		var c = coord
		if isTiledInfinitely, let ext = extent, ext.contains(coord) == false {
			// This coord is outside the bounds of the grid. What would a tiled copy of the grid return?
			// Wrapping is relative to the extent's own origin, so tiling also
			// works for grids that do not start at [0,0].
			c = AoCCoord2D(x: ext.min.x + AoCUtil.trueMod(num: coord.x - ext.min.x, mod: ext.width),
						   y: ext.min.y + AoCUtil.trueMod(num: coord.y - ext.min.y, mod: ext.height))
		}
		if let v = _data[c] {
			return v
		}
		return defaultValue
	}

	func setValue(_ v: Any, at coord: AoCCoord2D) {
		_data[coord] = v
		expandExtent(toFit: coord)
	}

	private func expandExtent(toFit coord: AoCCoord2D) {
		if let ext = _extent {
			_extent = ext.expanded(toFit: coord)
		}
		else {
			_extent = AoCExtent2D(min: coord, max: coord)
		}
	}

	/// Flood-fills the region containing `point`, returning true if the region
	/// leaks outside the extent (in which case every painted cell is rolled back).
	func fill(with value:String, at point:AoCCoord2D, filled: inout [AoCCoord2D]) -> Bool {
		guard let ext = extent, ext.contains(point) else {
			return true
		}
		
		var touchedInfinity = false
		let valueToFill = self.stringValue(at: point)
		
		var work = Set([point])
		while work.count > 0 {
			var nextWork = Set<AoCCoord2D>()
			
			for c in work {
				self.setValue(value, at: c)
				let neighbors = neighbourCoords(at: c)
				for n in neighbors {
					if ext.contains(n) == false { touchedInfinity = true }
					if !touchedInfinity && stringValue(at: n) == valueToFill {
						nextWork.insert(n)
					}
				}
			}
			
			work = nextWork
			if touchedInfinity == true { break }
		}
		
		if touchedInfinity {
			for filledPoint in filled {
				clear(at: filledPoint)
			}
		}
		return touchedInfinity
	}
	
	func clear(at coord: AoCCoord2D) {
		_data.removeValue(forKey: coord)
	}

	func clear(at coord: AoCCoord2D, resetExtent: Bool = false) {
		_data.removeValue(forKey: coord)
		if (resetExtent) {
			_extent = AoCExtent2D.build(from: coords)
		}
	}
	
	var coords: [AoCCoord2D] {
		return Array(_data.keys)
	}
	
	var values: [Any] {
		return Array(_data.values)
	}
	
	func getCoords(withValue v: String) -> [AoCCoord2D] {
		let result = _data.filter {
			let str = AoCDictionaryGrid.transformToString(value: $0.value)
			return str == v
		}
		return Array(result.keys)
	}
	
	var histogram: Dictionary<String, Int> {
		var result = Dictionary<String, Int>()
		if let ext = extent {
			for row in ext.min.y...ext.max.y {
				for col in ext.min.x...ext.max.x {
					let v = stringValue(at: AoCCoord2D(x: col, y: row))
					if result.keys.contains(v) == false { result[v] = 0 }
					result[v]! += 1
				}
			}
		}
		return result
	}
	
	var neighbourOffsets: [AoCCoord2D] {
		return AoCCoord2D.getAdjacentOffsets(rule: self.rule)
	}
	
	func neighbourCoords(at coord: AoCCoord2D) -> [AoCCoord2D] {
		return coord.getAdjacentCoords(rule: self.rule)
	}
	
	func neighbourCoords(at coord: AoCCoord2D, withValue s: String) -> [AoCCoord2D] {
		var result = neighbourCoords(at: coord)
		result = result.filter { self.stringValue(at: $0) == s }
		return result
	}
	
	func toString() -> String {
		return toString(markers: nil, drawExtent: nil)
	}

	func toString(markers: Dictionary<AoCCoord2D, String>?, drawExtent: AoCExtent2D?) -> String {
		var str = ""
		if var ext = extent {
			
			if isTiledInfinitely && drawExtent != nil { ext = drawExtent! }
			
			for row in ext.min.y...ext.max.y {
				var values = [String]()
				for col in ext.min.x...ext.max.x {
					let coord = AoCCoord2D(x: col, y: row)
					if let markers = markers,
					   markers.keys.contains(coord) {
						values.append(markers[coord]!)
					}
					else {
						values.append(marker(at: coord))
					}
				}
				str.append(values.joined(separator: " "))
				str.append("\n")
			}
		}
		return str
	}
	
	func draw() {
		self.draw(markers: nil, drawExtent: nil)
	}
	
	func draw(markers: Dictionary<AoCCoord2D, String>? = nil, drawExtent: AoCExtent2D? = nil) {
		print(self.toString(markers: markers, drawExtent: drawExtent))
	}
	
	func rotated(direction: AoCTurn) -> AoCGrid2D {
		assert(direction == .left || direction == .right)
		
		if direction == .right {
			// Transpose then reverse rows
			let transposedGrid = AoCDictionaryGrid(defaultValue: self.defaultValue, rule: self.rule)
			for coord in coords {
				transposedGrid.setValue(value(at: coord), at: AoCCoord2D(x: coord.y, y: coord.x))
			}
			let flippedGrid = transposedGrid.flipped(direction: .east)
			return flippedGrid
		}
		else {
			// Reverse rows then transpose
			let flippedGrid = flipped(direction: .east)
			let transposedGrid = AoCDictionaryGrid(defaultValue: self.defaultValue, rule: self.rule)
			for coord in flippedGrid.coords {
				transposedGrid.setValue(value(at: coord), at: AoCCoord2D(x: coord.y, y: coord.x))
			}
			return transposedGrid
		}
	}
	
	func flipped(direction: AoCDir) -> AoCGrid2D {
		assert(direction == .north || direction == .south
			|| direction == .east || direction == .west)
		assert(extent != nil)
		
		let flippedGrid = AoCDictionaryGrid(defaultValue: self.defaultValue, rule: self.rule)
		let ext = extent!
		
		if [.east, .west].contains(direction) {
			for row in ext.min.y...ext.max.y {
				for col in ext.min.x...ext.max.x {
					let src = AoCCoord2D(x: col, y: row)
					let dst = AoCCoord2D(x: ext.max.x - col, y: row)
					flippedGrid.setValue(self.value(at: src), at: dst)
				}
			}
		}
		else { // North/South
			for col in ext.min.x...ext.max.x {
				for row in ext.min.y...ext.max.y {
					let src = AoCCoord2D(x: col, y: row)
					let dst = AoCCoord2D(x: col, y: ext.max.y - row)
					flippedGrid.setValue(self.value(at: src), at: dst)
				}
			}
		}
		
		return flippedGrid
	}
}

// Subclass that lets you swap the data in/out
// Useful for recursive work
class AoCSwappableDictionaryGrid: AoCDictionaryGrid {
	var data: Dictionary<AoCCoord2D, Any> {
		get { return _data }
		set { _data = newValue }
	}
	
	init(from src: AoCGrid2D) {
		super.init(defaultValue: src.defaultValue, rule: src.rule)
		for coord in src.coords {
			self.setValue(src.value(at: coord), at: coord)
		}
	}
	
	init (withData data: Dictionary<AoCCoord2D, Any>, defaultValue: String = ".", rule: AoCAdjacencyRule = .rook) {
		super.init(defaultValue: defaultValue, rule: rule)
		self.data = data
		self._extent = AoCExtent2D.build(from: self.coords)
	}
	
	required init(defaultValue: String = ".", rule: AoCAdjacencyRule = .rook) {
		super.init(defaultValue: defaultValue, rule: rule)
	}
}

class AoCArrayGrid: AoCGrid2D {
	let defaultValue: String
	private var _data = [[Any]]()
	private var _width: Int = 0
	private var _height: Int = 0
	var isTiledInfinitely: Bool = false
	var rule: AoCAdjacencyRule = .rook
	
	var extent: AoCExtent2D? {
		get {
			guard _width > 0 && _height > 0 else { return nil }
			return AoCExtent2D(min: AoCCoord2D.origin, max: AoCCoord2D(x: _width - 1, y: _height - 1))
		}
		set (newSize) {
			// Only the size of the new extent is used: the grid always starts at the origin.
			_width = newSize?.width ?? 0
			_height = newSize?.height ?? 0
			_data = Array(repeating: Array(repeating: defaultValue, count: _width), count: _height)
		}
	}

	func isInBounds(x: Int, y: Int) -> Bool {
		return x >= 0 && x < _width && y >= 0 && y < _height
	}

	/// Every (x, y) in the grid, row by row.
	var allXY: [(Int, Int)] {
		return (0..<_height).flatMap { y in (0..<_width).map { x in (x, y) } }
	}

	var coords: [AoCCoord2D] {
		return allXY.map { AoCCoord2D(x: $0.0, y: $0.1) }
	}

	var histogram: Dictionary<String, Int> {
		var h = Dictionary<String, Int>()
		for row in _data {
			for v in row {
				h[AoCArrayGrid.transformToString(value: v), default: 0] += 1
			}
		}
		return h
	}
	
	var neighbourOffsets: [AoCCoord2D] {
		return AoCCoord2D.getAdjacentOffsets(rule: self.rule)
	}
	
	required init(defaultValue: String, rule: AoCAdjacencyRule) {
		self.defaultValue = defaultValue
		self.rule = rule
	}
	
	func load(data: [String]) {
		// Size the grid to the widest row; cells missing from shorter rows keep the default value.
		let width = data.map { $0.count }.max() ?? 0
		guard width > 0 else {
			extent = nil
			return
		}
		extent = AoCExtent2D(min: AoCCoord2D.origin, max: AoCCoord2D(x: width - 1, y: data.count - 1))
		for (y, row) in data.enumerated() {
			for (x, ch) in row.enumerated() {
				_data[y][x] = String(ch)
			}
		}
	}

	func stringValue(x: Int, y: Int) -> String {
		return AoCArrayGrid.transformToString(value: value(x: x, y: y))
	}
	
	func marker(x: Int, y: Int) -> String {
		return String(stringValue(x: x, y: y).last ?? "?")
	}

	func stringValue(at coord: AoCCoord2D) -> String {
		return stringValue(x: coord.x, y: coord.y)
	}
	
	func marker(at coord: AoCCoord2D) -> String {
		return String(stringValue(at: coord).last ?? "?")
	}

	private static func transformToString(value: Any) -> String {
		if let str = value as? String {
			return str
		}
		else if let renderable = value as? AoCGridRenderable {
			return renderable.glyph
		}
		return "\(value)"
	}

	func value(x: Int, y: Int) -> Any {
		if isTiledInfinitely && _width > 0 && _height > 0 {
			let tiledX = AoCUtil.trueMod(num: x, mod: _width)
			let tiledY = AoCUtil.trueMod(num: y, mod: _height)
			return _data[tiledY][tiledX]
		}
		guard isInBounds(x: x, y: y) else { return defaultValue }
		return _data[y][x]
	}
	
	func value(at coord: AoCCoord2D) -> Any {
		return value(x: coord.x, y: coord.y)
	}
	
	func setValue(_ v: Any, x: Int, y: Int) {
		guard isInBounds(x: x, y: y) else { return }
		_data[y][x] = v
	}
	
	func setValue(_ v: Any, at coord: AoCCoord2D) {
		setValue(v, x: coord.x, y: coord.y)
	}
	
	func fill(with value: String, at point: AoCCoord2D, filled: inout [AoCCoord2D]) -> Bool {
		guard let ext = extent, ext.contains(point) else {
			return true
		}
		
		var touchedInfinity = false
		let valueToFill = self.stringValue(at: point)
		
		var work = Set([point])
		while work.count > 0 {
			var nextWork = Set<AoCCoord2D>()
			
			for c in work {
				self.setValue(value, at: c)
				let neighbors = neighbourCoords(at: c)
				for n in neighbors {
					if ext.contains(n) == false { touchedInfinity = true }
					if !touchedInfinity && stringValue(at: n) == valueToFill {
						nextWork.insert(n)
					}
				}
			}
			
			work = nextWork
			if touchedInfinity == true { break }
		}
		
		if touchedInfinity {
			for filledPoint in filled {
				clear(at: filledPoint)
			}
		}
		return touchedInfinity
	}
	
	func clear(x: Int, y: Int) {
		guard isInBounds(x: x, y: y) else { return }
		_data[y][x] = defaultValue
	}
	
	func clear(at coord: AoCCoord2D) {
		clear(x: coord.x, y: coord.y)
	}
	
	func getCoordsXY(withValue v: String) -> [(Int,Int)] {
		return allXY.filter( { AoCArrayGrid.transformToString(value: _data[$0.1][$0.0]) == v} )
	}

	func getCoords(withValue v: String) -> [AoCCoord2D] {
		let xy = getCoordsXY(withValue: v)
		return xy.map { AoCCoord2D(x: $0.0, y: $0.1) }
	}
	
	func neighbourXY(x: Int, y: Int) -> [(Int, Int)] {
		let result = AoCCoord2D.getAdjacentOffsets(rule: rule).map { coord in
			(coord.x + x, coord.y + y)
		}
		return result
	}
	
	func neighbourXY(x: Int, y: Int, withValue s: String) -> [(Int, Int)] {
		let result = neighbourXY(x: x, y: y).filter( { stringValue(x: $0.0, y: $0.1) == s })
		return result
	}

	func neighbourCoords(at coord: AoCCoord2D) -> [AoCCoord2D] {
		return coord.getAdjacentCoords(rule: self.rule)
	}
	
	func neighbourCoords(at coord: AoCCoord2D, withValue s: String) -> [AoCCoord2D] {
		var result = neighbourCoords(at: coord)
		result = result.filter { self.stringValue(at: $0) == s }
		return result
	}
	
	func toString() -> String {
		return toString(markers: nil, drawExtent: nil)
	}

	func toString(markers: Dictionary<AoCCoord2D, String>?, drawExtent: AoCExtent2D?) -> String {
		var str = ""
		if var ext = extent {
			
			if isTiledInfinitely && drawExtent != nil { ext = drawExtent! }
			
			for row in ext.min.y...ext.max.y {
				var values = [String]()
				for col in ext.min.x...ext.max.x {
					let coord = AoCCoord2D(x: col, y: row)
					if let markers = markers,
					   markers.keys.contains(coord) {
						values.append(markers[coord]!)
					}
					else {
						values.append(marker(at: coord))
					}
				}
				str.append(values.joined(separator: " "))
				str.append("\n")
			}
		}
		return str

	}
	
	func draw() {
		self.draw(markers: nil, drawExtent: nil)
	}

	func draw(markers: Dictionary<AoCCoord2D, String>?, drawExtent: AoCExtent2D?) {
		print(self.toString(markers: markers, drawExtent: drawExtent))
	}
	
	func rotated(direction: AoCTurn) -> AoCGrid2D {
		assert(direction == .left || direction == .right)
		assert(extent != nil)
		print("AoCArrayGrid::rotated is untested!")

		let ext = extent!
		if direction == .right {
			// Transpose then reverse rows
			let transposedGrid = AoCArrayGrid(defaultValue: self.defaultValue, rule: self.rule)
			transposedGrid.extent = AoCExtent2D.build(ext.min.x, ext.min.y, ext.max.y, ext.max.x)
			for coord in coords {
				transposedGrid.setValue(value(at: coord), at: AoCCoord2D(x: coord.y, y: coord.x))
			}
			let flippedGrid = transposedGrid.flipped(direction: .east)
			return flippedGrid
		}
		else {
			// Reverse rows then transpose
			let flippedGrid = flipped(direction: .east)
			let transposedGrid = AoCArrayGrid(defaultValue: self.defaultValue, rule: self.rule)
			transposedGrid.extent = AoCExtent2D.build(ext.min.x, ext.min.y, ext.max.y, ext.max.x)
			for coord in flippedGrid.coords {
				transposedGrid.setValue(value(at: coord), at: AoCCoord2D(x: coord.y, y: coord.x))
			}
			return transposedGrid
		}
	}
	
	func flipped(direction: AoCDir) -> AoCGrid2D {
		assert(direction == .north || direction == .south
			|| direction == .east || direction == .west)
		assert(extent != nil)
		print("AoCArrayGrid::flipped is untested!")
		
		let ext = extent!
		let flippedGrid = AoCArrayGrid(defaultValue: self.defaultValue, rule: self.rule)
		flippedGrid.extent = ext
		
		if [.east, .west].contains(direction) {
			for row in ext.min.y...ext.max.y {
				for col in ext.min.x...ext.max.x {
					let src = AoCCoord2D(x: col, y: row)
					let dst = AoCCoord2D(x: ext.max.x - col, y: row)
					flippedGrid.setValue(self.value(at: src), at: dst)
				}
			}
		}
		else { // North/South
			for col in ext.min.x...ext.max.x {
				for row in ext.min.y...ext.max.y {
					let src = AoCCoord2D(x: col, y: row)
					let dst = AoCCoord2D(x: col, y: ext.max.y - row)
					flippedGrid.setValue(self.value(at: src), at: dst)
				}
			}
		}
		
		return flippedGrid
	}
}

class AoCSimpleGrid: AoCGrid2D {
	let defaultValue: String
	var rule: AoCAdjacencyRule
	var _data = Dictionary<AoCCoord2D, String>()

	var isTiledInfinitely: Bool = false
	
	var _extent: AoCExtent2D? = nil
	var extent: AoCExtent2D? { return _extent }
	
	var coords: [AoCCoord2D] {
		return Array(_data.keys)
	}
	
	var histogram: Dictionary<String, Int> {
		var result = Dictionary<String, Int>()
		if let ext = extent {
			for row in ext.min.y...ext.max.y {
				for col in ext.min.x...ext.max.x {
					let v = stringValue(at: AoCCoord2D(x: col, y: row))
					if result.keys.contains(v) == false { result[v] = 0 }
					result[v]! += 1
				}
			}
		}
		return result
	}
	
	var neighbourOffsets: [AoCCoord2D] {
		switch rule {
		case .rook:
			return AoCDir.rookCases.map { $0.offset }
		case .bishop:
			return AoCDir.bishopCases.map { $0.offset }
		case .queen:
			return AoCDir.queenCases.map { $0.offset }
		}
	}
	
	required init(defaultValue: String, rule: AoCAdjacencyRule) {
		self.defaultValue = defaultValue
		self.rule = rule
	}
	
	func load(data: [String]) {
		for row in 0..<data.count {
			for col in 0..<data[row].count {
				let s = String(data[row][col])
				if s != defaultValue {
					self.setValue(s, at: AoCCoord2D(x: col, y: row))
				}
			}
		}
		// Default-valued cells are not stored, but the extent still has to
		// describe the whole input: otherwise a default-valued row or column at
		// the edge of the input would fall outside the grid.
		let width = data.map { $0.count }.max() ?? 0
		if width > 0 {
			expandExtent(toFit: AoCCoord2D(x: 0, y: 0))
			expandExtent(toFit: AoCCoord2D(x: width - 1, y: data.count - 1))
		}
	}

	private func expandExtent(toFit coord: AoCCoord2D) {
		if let ext = _extent {
			_extent = ext.expanded(toFit: coord)
		}
		else {
			_extent = AoCExtent2D(min: coord, max: coord)
		}
	}

	func stringValue(at coord: AoCCoord2D) -> String {
		return _data[coord, default: defaultValue]
	}
	
	func marker(at coord: AoCCoord2D) -> String {
		return String(_data[coord, default: defaultValue][0])
	}
	
	func value(at coord: AoCCoord2D) -> Any {
		return _data[coord, default: defaultValue]
	}
	
	func setValue(_ v: Any, at coord: AoCCoord2D) {
		guard let s = v as? String else { return }
		_data[coord] = s
		expandExtent(toFit: coord)
	}
	
	func fill(with value: String, at point: AoCCoord2D, filled: inout [AoCCoord2D]) -> Bool {
		assert(true == false, "Not implemented yet")
		return false
	}
	
	func clear(at coord: AoCCoord2D) {
		_data.removeValue(forKey: coord)
	}
	
	func getCoords(withValue v: String) -> [AoCCoord2D] {
		return coords.filter({ _data[$0] == v })
	}
	
	func neighbourCoords(at coord: AoCCoord2D) -> [AoCCoord2D] {
		return coord.getAdjacentCoords(rule: self.rule)
	}
	
	func neighbourCoords(at coord: AoCCoord2D, withValue s: String) -> [AoCCoord2D] {
		neighbourCoords(at: coord).filter({_data[$0, default: defaultValue] == s })
	}
	
	func toString() -> String {
		return toString(markers: nil, drawExtent: nil)
	}

	func toString(markers: Dictionary<AoCCoord2D, String>?, drawExtent: AoCExtent2D?) -> String {
		var str = ""
		if var ext = extent {
			
			if isTiledInfinitely && drawExtent != nil { ext = drawExtent! }
			
			for row in ext.min.y...ext.max.y {
				var values = [String]()
				for col in ext.min.x...ext.max.x {
					let coord = AoCCoord2D(x: col, y: row)
					if let markers = markers,
					   markers.keys.contains(coord) {
						values.append(markers[coord]!)
					}
					else {
						values.append(marker(at: coord))
					}
				}
				str.append(values.joined(separator: " "))
				str.append("\n")
			}
		}
		return str
	}
	
	func draw() {
		self.draw(markers: nil, drawExtent: nil)
	}
	
	func draw(markers: Dictionary<AoCCoord2D, String>? = nil, drawExtent: AoCExtent2D? = nil) {
		print(self.toString(markers: markers, drawExtent: drawExtent))
	}
	
	func rotated(direction: AoCTurn) -> AoCGrid2D {
		assert(direction == .left || direction == .right)
		
		if direction == .right {
			// Transpose then reverse rows
			let transposedGrid = AoCSimpleGrid(defaultValue: self.defaultValue, rule: self.rule)
			for coord in coords {
				transposedGrid.setValue(value(at: coord), at: AoCCoord2D(x: coord.y, y: coord.x))
			}
			let flippedGrid = transposedGrid.flipped(direction: .east)
			return flippedGrid
		}
		else {
			// Reverse rows then transpose
			let flippedGrid = flipped(direction: .east)
			let transposedGrid = AoCSimpleGrid(defaultValue: self.defaultValue, rule: self.rule)
			for coord in flippedGrid.coords {
				transposedGrid.setValue(value(at: coord), at: AoCCoord2D(x: coord.y, y: coord.x))
			}
			return transposedGrid
		}
	}
	
	func flipped(direction: AoCDir) -> AoCGrid2D {
		assert(direction == .north || direction == .south
			|| direction == .east || direction == .west)
		assert(extent != nil)
		
		let flippedGrid = AoCSimpleGrid(defaultValue: self.defaultValue, rule: self.rule)
		let ext = extent!
		
		if [.east, .west].contains(direction) {
			for row in ext.min.y...ext.max.y {
				for col in ext.min.x...ext.max.x {
					let src = AoCCoord2D(x: col, y: row)
					let dst = AoCCoord2D(x: ext.max.x - col, y: row)
					flippedGrid.setValue(self.value(at: src), at: dst)
				}
			}
		}
		else { // North/South
			for col in ext.min.x...ext.max.x {
				for row in ext.min.y...ext.max.y {
					let src = AoCCoord2D(x: col, y: row)
					let dst = AoCCoord2D(x: col, y: ext.max.y - row)
					flippedGrid.setValue(self.value(at: src), at: dst)
				}
			}
		}
		
		return flippedGrid
	}
}

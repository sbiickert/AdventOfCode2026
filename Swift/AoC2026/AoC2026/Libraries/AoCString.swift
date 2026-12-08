//
//  AoCString.swift
//  AoC 2025
//
//  Created by Simon Biickert on 2023-04-26.
//

import Foundation

extension String {
	// Allows code to use subscrip
	// e.g. let char = str[3]
	subscript(offset: Int) -> Character {
		get {
			self[index(startIndex, offsetBy: offset)]
		}
		set {
			let idx = self.index(startIndex, offsetBy: offset)
			self.replaceSubrange(idx...idx, with: [newValue])
		}
	}
}

extension String {
	func indexesOf(string: String) -> [Int] {
		var indices = [Int]()
		var searchStartIndex = self.startIndex
		
		while searchStartIndex < self.endIndex,
			  let range = self.range(of: string, range: searchStartIndex..<self.endIndex),
			  !range.isEmpty
		{
			let d = distance(from: self.startIndex, to: range.lowerBound)
			indices.append(d)
			searchStartIndex = self.index(after: self.index(startIndex, offsetBy: d))
		}
		
		return indices
	}
}

extension String {
	func copySubstring(from offset: Int, length: Int) -> String? {
		guard offset >= 0, length >= 0,
			  let start = index(startIndex, offsetBy: offset, limitedBy: endIndex),
			  let end = index(start, offsetBy: length, limitedBy: endIndex) else {
			return nil
		}
		return String(self[start..<end])
	}
}

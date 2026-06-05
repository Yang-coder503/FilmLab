//
//  Item.swift
//  FilmLab
//
//  Created by Mac on 2026/6/5.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}

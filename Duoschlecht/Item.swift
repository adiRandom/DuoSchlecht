//
//  Item.swift
//  Duoschlecht
//
//  Created by Adrian Pascu on 19.01.2025.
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

//
//  Item.swift
//  MovieGencidev
//
//  Created by ahmad zen on 24/08/25.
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

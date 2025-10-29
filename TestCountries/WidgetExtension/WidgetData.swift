//
//  WidgetData.swift
//  TestCountries
//
//  Created by Victoria Isaeva on 29.10.2025.
//

import Foundation
import WidgetKit

struct FavoriteCountryEntry: TimelineEntry {
    let date: Date
    let countries: [FavoriteCountryData]
}

struct FavoriteCountryData: Identifiable {
    let id = UUID()
    let commonName: String
    let flagEmoji: String
    let region: String
}

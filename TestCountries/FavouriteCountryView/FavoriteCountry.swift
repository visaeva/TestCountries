//
//  FavoriteCountry.swift
//  TestCountries
//
//  Created by Victoria Isaeva on 27.10.2025.
//

import Foundation
import SwiftData

@Model
class FavoriteCountry {
    var commonName: String
    var officialName: String
    var flagPng: String?
    var flagEmoji: String
    var region: String?
    
    init(from country: Country) {
        self.commonName = country.name.common
        self.officialName = country.name.official ?? country.name.common
        self.flagPng = country.flags.png
        self.flagEmoji = country.flag ?? "🏳️"
        self.region = country.region
    }
}

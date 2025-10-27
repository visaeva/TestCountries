//
//  Country.swift
//  TestCountries
//
//  Created by Victoria Isaeva on 27.10.2025.
//

import Foundation

struct Country: Identifiable, Decodable {
    struct Name: Decodable {
        let common: String;
        let official: String?
    }
    struct Flags: Decodable {
        let png: String?;
        let svg: String?;
        let alt: String?
    }
    struct Currency: Decodable {
        let name: String?;
        let symbol: String?
    }
    
    var id = UUID()
    let name: Name
    let flags: Flags
    let flag: String?
    let region: String?
    
    let capital: [String]?
    let population: Int?
    let area: Double?
    let currencies: [String: Currency]?
    let languages: [String: String]?
    let timezones: [String]?
    let latlng: [Double]?
}


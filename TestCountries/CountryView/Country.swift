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
    struct Currency: Decodable, Encodable {
        let name: String?;
        let symbol: String?
    }
    
    let id = UUID()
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
    
    init(name: Name, flags: Flags, flag: String?, region: String?,
         capital: [String]? = nil, population: Int? = nil, area: Double? = nil,
         currencies: [String: Currency]? = nil, languages: [String: String]? = nil,
         timezones: [String]? = nil, latlng: [Double]? = nil) {
        self.name = name
        self.flags = flags
        self.flag = flag
        self.region = region
        self.capital = capital
        self.population = population
        self.area = area
        self.currencies = currencies
        self.languages = languages
        self.timezones = timezones
        self.latlng = latlng
    }
}


//
//  CachedCountries.swift
//  TestCountries
//
//  Created by Victoria Isaeva on 28.10.2025.
//

import Foundation
import SwiftData

@Model
final class CachedCountry {
    @Attribute(.unique) var commonName: String
    var officialName: String?
    var flagPng: String?
    var flagSvg: String?
    var flagAlt: String?
    var flag: String?
    var region: String?
    var capitalData: String?
    var currenciesData: String?
    var languagesData: String?
    var timezonesData: String?
    var population: Int?
    var area: Double?
    var latitude: Double?
    var longitude: Double?
    var lastUpdated: Date
    
    init(from country: Country) {
        self.commonName = country.name.common
        self.lastUpdated = Date()
        updateAllData(from: country)
    }
    
    // MARK: - Public methods
    func toCountry() -> Country {
        return Country(
            name: Country.Name(common: commonName, official: officialName),
            flags: Country.Flags(png: flagPng, svg: flagSvg, alt: flagAlt),
            flag: flag,
            region: region,
            capital: decodeCapital(),
            population: population,
            area: area,
            currencies: decodeCurrencies(),
            languages: decodeLanguages(),
            timezones: decodeTimezones(),
            latlng: makeLatLng()
        )
    }
    
    func updateBasicInfo(from country: Country) {
        self.officialName = country.name.official
        self.flagPng = country.flags.png
        self.flagSvg = country.flags.svg
        self.flagAlt = country.flags.alt
        self.flag = country.flag
        self.region = country.region
        self.lastUpdated = Date()
    }
    
    func updateDetails(from country: Country) {
        updateAllData(from: country)
    }
    
    // MARK: - Private methods
    
    private func updateAllData(from country: Country) {
        self.officialName = country.name.official
        self.flagPng = country.flags.png
        self.flagSvg = country.flags.svg
        self.flagAlt = country.flags.alt
        self.flag = country.flag
        self.region = country.region
        self.population = country.population
        self.area = country.area
        
        if let latlng = country.latlng, latlng.count >= 2 {
            self.latitude = latlng[0]
            self.longitude = latlng[1]
        }
        self.capitalData = encodeCapital(country.capital)
        self.currenciesData = encodeCurrencies(country.currencies)
        self.languagesData = encodeLanguages(country.languages)
        self.timezonesData = encodeTimezones(country.timezones)
        self.lastUpdated = Date()
    }
    
    private func encodeCapital(_ capital: [String]?) -> String? {
        guard let capital = capital,
              let data = try? JSONEncoder().encode(capital) else {
            return nil
        }
        return data.base64EncodedString()
    }
    
    private func encodeCurrencies(_ currencies: [String: Country.Currency]?) -> String? {
        guard let currencies = currencies,
              let data = try? JSONEncoder().encode(currencies) else {
            return nil
        }
        return data.base64EncodedString()
    }
    
    private func encodeLanguages(_ languages: [String: String]?) -> String? {
        guard let languages = languages,
              let data = try? JSONEncoder().encode(languages) else {
            return nil
        }
        return data.base64EncodedString()
    }
    
    private func encodeTimezones(_ timezones: [String]?) -> String? {
        guard let timezones = timezones,
              let data = try? JSONEncoder().encode(timezones) else {
            return nil
        }
        return data.base64EncodedString()
    }
    
    private func decodeCapital() -> [String]? {
        guard let dataString = capitalData,
              let data = Data(base64Encoded: dataString),
              let capital = try? JSONDecoder().decode([String].self, from: data) else {
            return nil
        }
        return capital
    }
    
    private func decodeCurrencies() -> [String: Country.Currency]? {
        guard let dataString = currenciesData,
              let data = Data(base64Encoded: dataString),
              let currencies = try? JSONDecoder().decode([String: Country.Currency].self, from: data) else {
            return nil
        }
        return currencies
    }
    
    private func decodeLanguages() -> [String: String]? {
        guard let dataString = languagesData,
              let data = Data(base64Encoded: dataString),
              let languages = try? JSONDecoder().decode([String: String].self, from: data) else {
            return nil
        }
        return languages
    }
    
    private func decodeTimezones() -> [String]? {
        guard let dataString = timezonesData,
              let data = Data(base64Encoded: dataString),
              let timezones = try? JSONDecoder().decode([String].self, from: data) else {
            return nil
        }
        return timezones
    }
    
    private func makeLatLng() -> [Double]? {
        guard let lat = latitude, let lon = longitude else {
            return nil
        }
        return [lat, lon]
    }
}

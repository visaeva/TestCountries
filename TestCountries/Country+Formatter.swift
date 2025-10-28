//
//  Country+Formatter.swift
//  TestCountries
//
//  Created by Victoria Isaeva on 27.10.2025.
//

import Foundation
import MapKit

extension Country {
    var officialName: String {
        name.official ?? name.common
    }
    
    var capitalText: String {
        capital?.first ?? "—"
    }
    
    var populationText: String {
        population.map { Self.formatedNumber($0) } ?? "—"
    }
    
    var areaText: String {
        area.map { "\(Self.formatedNumber(Int($0))) km²" } ?? "—"
    }
    
    var currenciesText: String {
        guard let dict = currencies, !dict.isEmpty else { return "—" }
        return dict.values
            .map { cur in
                let name = cur.name ?? "—"
                let sym = cur.symbol.map { " (\($0))" } ?? ""
                return name + sym
            }
            .joined(separator: ", ")
    }
    
    var languagesText: String {
        guard let langs = languages, !langs.isEmpty else { return "—" }
        return langs.values.sorted().joined(separator: ", ")
    }
    
    var timezonesList: [String] {
        timezones ?? []
    }
    
    var coords: CLLocationCoordinate2D? {
        guard let ll = latlng, ll.count == 2 else { return nil }
        return .init(latitude: ll[0], longitude: ll[1])
    }
    
    static func formatedNumber(_ number: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        return formatter.string(from: NSNumber(value: number)) ?? "\(number)"
    }
}

extension Double {
    func formatCoord() -> String {
        String(format: "%.4f", self)
    }
}

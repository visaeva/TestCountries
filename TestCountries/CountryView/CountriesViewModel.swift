//
//  CountriesViewModel.swift
//  TestCountries
//
//  Created by Victoria Isaeva on 27.10.2025.
//

import Foundation
import Combine

enum CountriesError: Error, LocalizedError {
    case networkError
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .networkError:
            return "Network error. Check your connection and try again."
        case .unknown:
            return "Unknown error. Please try again."
        }
    }
}
class CountriesViewModel: ObservableObject {
    @Published var countries: [Country] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var detailsCache: [String: Country] = [:]
    
    @MainActor
    func fetchCountries() async {
        isLoading = true
        errorMessage = nil
        
        let urlString = "https://restcountries.com/v3.1/all?fields=name,flags,flag,region"
        guard let url = URL(string: urlString) else {
            errorMessage = CountriesError.unknown(NSError(domain: "InvalidURL", code: 0, userInfo: nil)).localizedDescription
            isLoading = false
            return
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpURLResponse = response as? HTTPURLResponse, httpURLResponse.statusCode == 200 else {
                throw CountriesError.networkError
            }
            
            let decoded = try JSONDecoder().decode([Country].self, from: data)
            countries = decoded.sorted { $0.name.common < $1.name.common }
            isLoading = false
        } catch {
            let countriesError: CountriesError = (error as? URLError) == nil ? .unknown(error) : .networkError
            errorMessage = countriesError.localizedDescription
            countries = []
            isLoading = false
        }
    }
    
    @MainActor
    func fetchCountryDetails(named commonName: String) async -> Country? {
        if let cached = detailsCache[commonName] { return cached }
        isLoading = true
        errorMessage = nil
        
        let fields = "name,flags,flag,region,capital,population,area,currencies,languages,timezones,latlng"
        guard
            let q = commonName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
            let url = URL(string: "https://restcountries.com/v3.1/name/\(q)?fullText=true&fields=\(fields)")
        else {
            errorMessage = CountriesError.unknown(NSError(domain: "Invalid URL", code: 0)).localizedDescription
            isLoading = false
            return nil
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                throw CountriesError.networkError
            }
            
            let decoded = try JSONDecoder().decode([Country].self, from: data)
            if let full = decoded.first {
                detailsCache[commonName] = full
                errorMessage = nil
                isLoading = false
                return full
            } else {
                throw CountriesError.unknown(NSError(domain: "No data", code: 0))
            }
            
        } catch {
            let countriesError: CountriesError = (error as? URLError) == nil ? .unknown(error) : .networkError
            errorMessage = countriesError.localizedDescription
            isLoading = false
            return nil
        }
    }
    
    func createShareText(for country: Country) -> String {
             """
             \(country.name.common)
             
             Official name: \(country.officialName)
             Capital: \(country.capitalText)
             Population: \(country.populationText)
             Area: \(country.areaText)
             Currency: \(country.currenciesText)
             Region: \(country.region ?? "—")
             """
    }
}

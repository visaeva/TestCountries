//
//  CountriesViewModel.swift
//  TestCountries
//
//  Created by Victoria Isaeva on 27.10.2025.
//

import Foundation
import Combine
import SwiftData

enum CountriesError: Error, LocalizedError {
    case networkError
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .networkError:
            return ConstantsString.networkError
        case .unknown:
            return ConstantsString.unknownErrorTryAgain
        }
    }
}
class CountriesViewModel: ObservableObject {
    @Published var countries: [Country] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var detailsCache: [String: Country] = [:]
    private let networkService: INetworkService
    private var modelContext: ModelContext?
    
    init(networkService: INetworkService = NetworkService.shared) {
        self.networkService = networkService
    }
    // MARK: - Public methods
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }
    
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
            let decoded: [Country] = try await networkService.fetch(from: url)
            countries = decoded.sorted { $0.name.common < $1.name.common }
            await saveCountries(decoded)
            Task {
                await preloadAllDetails()
            }
        } catch {
            await loadCountriesFromCache()
            let countriesError: CountriesError = (error as? URLError) != nil ? .networkError : .unknown(error)
            errorMessage = countriesError.localizedDescription
        }
        isLoading = false
    }
    
    @MainActor
    func fetchCountryDetails(named commonName: String) async -> Country? {
        if let cached = detailsCache[commonName] {
            return cached
        }
        isLoading = true
        errorMessage = nil
        
        if let details = await fetchDetailsFromNetwork(named: commonName) {
            detailsCache[commonName] = details
            await saveCountryDetails(details)
            isLoading = false
            return details
        }
        if let cached = await loadCountryDetailsFromCache(commonName) {
            detailsCache[commonName] = cached
            isLoading = false
            return cached
        }
        errorMessage = CountriesError.networkError.localizedDescription
        isLoading = false
        return nil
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
    
    // MARK: - Private methods
    private func fetchDetailsFromNetwork(named commonName: String) async -> Country? {
        let fields = "name,flags,flag,region,capital,population,area,currencies,languages,timezones,latlng"
        guard
            let encoded = commonName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
            let url = URL(string: "https://restcountries.com/v3.1/name/\(encoded)?fullText=true&fields=\(fields)")
        else {
            return nil
        }
        
        do {
            let decoded: [Country] = try await networkService.fetch(from: url)
            return decoded.first
        } catch {
            print("cannot loading details for \(commonName): \(error.localizedDescription)")
            return nil
        }
    }
    
    @MainActor
    private func preloadAllDetails() async {
        guard !countries.isEmpty else { return }
        print("loading details for \(countries.count) стран...")
        
        await withTaskGroup(of: Void.self) { group in
            for country in countries {
                group.addTask {
                    if let details = await self.fetchDetailsFromNetwork(named: country.name.common) {
                        await self.saveCountryDetails(details)
                    }
                }
            }
        }
        await loadCountriesFromCache()
    }
    
    private func saveCountries(_ countries: [Country]) async {
        guard let context = modelContext else { return }
        
        await MainActor.run {
            for country in countries {
                let name = country.name.common
                let descriptor = FetchDescriptor<CachedCountry>(
                    predicate: #Predicate { $0.commonName == name }
                )
                
                if let existing = try? context.fetch(descriptor).first {
                    existing.updateBasicInfo(from: country)
                } else {
                    context.insert(CachedCountry(from: country))
                }
            }
            
            try? context.save()
            print("save \(countries.count) стран")
        }
    }
    
    private func saveCountryDetails(_ country: Country) async {
        guard let context = modelContext else { return }
        
        await MainActor.run {
            let name = country.name.common
            let descriptor = FetchDescriptor<CachedCountry>(
                predicate: #Predicate { $0.commonName == name }
            )
            
            if let existing = try? context.fetch(descriptor).first {
                existing.updateDetails(from: country)
                try? context.save()
            } else {
                context.insert(CachedCountry(from: country))
                try? context.save()
            }
        }
    }
    
    private func loadCountriesFromCache() async {
        guard let context = modelContext else { return }
        
        await MainActor.run {
            let descriptor = FetchDescriptor<CachedCountry>(
                sortBy: [SortDescriptor(\.commonName)]
            )
            
            if let cached = try? context.fetch(descriptor) {
                countries = cached.map { $0.toCountry() }
                print("load \(countries.count) countries from cache")
            }
        }
    }
    
    private func loadCountryDetailsFromCache(_ commonName: String) async -> Country? {
        guard let context = modelContext else { return nil }
        
        return await MainActor.run {
            let descriptor = FetchDescriptor<CachedCountry>(
                predicate: #Predicate { $0.commonName == commonName }
            )
            if let cached = try? context.fetch(descriptor).first {
                return cached.toCountry()
            }
            return nil
        }
    }
}

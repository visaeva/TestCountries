//
//  NetworkService.swift
//  TestCountries
//
//  Created by Victoria Isaeva on 28.10.2025.
//

import Foundation

enum NetworkMethods {
    static let get = "GET"
}

protocol INetworkService {
    func fetch<T: Decodable>(from url: URL) async throws -> T
}

final class NetworkService: INetworkService {
    static let shared: INetworkService = NetworkService()
    
    private let session: URLSession
    
    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30.0
        config.timeoutIntervalForResource = 60.0
        self.session = URLSession(configuration: config)
    }
    
    func fetch<T: Decodable>(from url: URL) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = NetworkMethods.get
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        let (data, response) = try await session.data(for: request)
        
        if let error = response as? HTTPURLResponse, !(200...299).contains(error.statusCode) {
            throw CountriesError.networkError
        }
        
        guard response is HTTPURLResponse else {
            throw CountriesError.networkError
        }
        
        guard !data.isEmpty else {
            throw CountriesError.unknown(NSError(domain: "NoData", code: 0))
        }
        
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        
        do {
            let decoded = try decoder.decode(T.self, from: data)
            return decoded
        } catch {
            throw CountriesError.unknown(error)
        }
    }
}

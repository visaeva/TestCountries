//
//  TestCountriesApp.swift
//  TestCountries
//
//  Created by Victoria Isaeva on 27.10.2025.
//

import SwiftUI
import SwiftData

@main
struct TestCountriesApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            FavoriteCountry.self,
            CachedCountry.self
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            groupContainer: .identifier("group.ru.visaeva.TestCountries")
        )
        
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create modelContainer: \(error)")
        }
    }()
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(sharedModelContainer)
    }
}

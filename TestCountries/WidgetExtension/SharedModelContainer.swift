//
//  SharedModelContainer.swift
//  TestCountries
//
//  Created by Victoria Isaeva on 29.10.2025.
//

import Foundation
import SwiftData

enum SharedModelContainer {
    static let appGroupID = "group.ru.visaeva.TestCountries"
    
    static var shared: ModelContainer = {
        let schema = Schema([
            FavoriteCountry.self,
            CachedCountry.self
        ])
        
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            groupContainer: .identifier(appGroupID)
        )
        
        do {
            return try ModelContainer(
                for: schema,
                configurations: [modelConfiguration]
            )
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
}

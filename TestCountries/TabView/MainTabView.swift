//
//  TabView.swift
//  TestCountries
//
//  Created by Victoria Isaeva on 27.10.2025.
//

import SwiftUI
import SwiftData

struct MainTabView: View {
    @StateObject private var viewModel = CountriesViewModel()
    
    var body: some View {
        TabView {
            CountriesListView()
                .tabItem {
                    Label("Countries", systemImage: "globe")
                }
                .environmentObject(viewModel)
            
            FavoriteView()
                .tabItem {
                    Label("Favorites", systemImage: "heart.fill")
                }
                .environmentObject(viewModel)
        }
        .modelContainer(for: FavoriteCountry.self)
    }
}

#Preview {
    MainTabView()
}

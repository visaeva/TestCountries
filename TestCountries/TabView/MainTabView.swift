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
    @StateObject private var settingsViewModel = SettingsViewModel()
    
    var body: some View {
        TabView {
            CountriesListView()
                .tabItem {
                    Label(ConstantsString.countries, systemImage: "globe")
                }
                .environmentObject(viewModel)
            
            FavoriteView()
                .tabItem {
                    Label(ConstantsString.favorites, systemImage: "heart.fill")
                }
                .environmentObject(viewModel)
            
            SettingsView(viewModel: settingsViewModel)
                .tabItem {
                    Label(ConstantsString.settings, systemImage: "gearshape.fill")
                }
        }
       // .modelContainer(for: FavoriteCountry.self)
    }
}

#Preview {
    MainTabView()
}

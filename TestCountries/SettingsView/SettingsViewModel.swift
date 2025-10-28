//
//  SettingsViewModel.swift
//  TestCountries
//
//  Created by Victoria Isaeva on 28.10.2025.
//

import SwiftUI
import Combine

@MainActor
final class SettingsViewModel: ObservableObject {
    @AppStorage("isDarkMode") private var storedIsDarkMode: Bool = false
    @Published var isDarkMode: Bool {
        didSet {
            storedIsDarkMode = isDarkMode
        }
    }
    
    init(isDarkMode: Bool = false) {
        self.isDarkMode = isDarkMode
    }
}

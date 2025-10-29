//
//  SettingsView.swift
//  TestCountries
//
//  Created by Victoria Isaeva on 28.10.2025.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel
    
    var body: some View {
        NavigationStack {
            VStack {
                Toggle(ConstantsString.darkMode, isOn: $viewModel.isDarkMode)
                    .padding()
                    .font(.system(size: 17))
                    .tint(.purple)
                    .onChange(of: viewModel.isDarkMode) { _, newValue in
                        toggleTheme(newValue)
                    }
                
                
                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationTitle(ConstantsString.settings)
        }
    }
    
    private func toggleTheme(_ isDarkMode: Bool) {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            if let window = windowScene.windows.first {
                window.overrideUserInterfaceStyle = isDarkMode ? .dark : .light
            }
        }
    }
}

#Preview {
    SettingsView(viewModel: SettingsViewModel())
}

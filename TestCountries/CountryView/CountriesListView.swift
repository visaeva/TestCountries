//
//  ContentView.swift
//  TestCountries
//
//  Created by Victoria Isaeva on 27.10.2025.
//

import SwiftUI
import Kingfisher
import SwiftData

struct CountriesListView: View {
    @State private var searchText = ""
    @StateObject private var viewModel = CountriesViewModel()
    @State private var showingError = false
    @Environment(\.modelContext) private var modelContext
    
    var filteredCountries: [Country] {
        let all = viewModel.countries
        guard !searchText.isEmpty else { return all }
        return all.filter {
            $0.name.common.localizedCaseInsensitiveContains(searchText) ||
            ($0.region ?? "").localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        NavigationStack {
            Group {
                
                if viewModel.isLoading {
                    ProgressView(ConstantsString.loading)
                        .progressViewStyle(.circular)
                        .scaleEffect(1.5)
                } else {
                    List(filteredCountries, id: \.id) { country in
                        NavigationLink {
                            CountryDetailView(country: country)
                        } label: {
                            HStack(spacing: 15) {
                                if let png = country.flags.png, let url = URL(string: png) {
                                    KFImage(url)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 40, height: 30)
                                } else {
                                    Text("🏳️")
                                        .font(.system(size: 40))
                                }
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(country.name.common)
                                        .font(.headline)
                                    
                                    Text(country.region ?? "—")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                            }
                            .padding(.vertical, 5)
                        }
                    }
                    .navigationTitle(ConstantsString.countries)
                    .navigationBarTitleDisplayMode(.inline)
                    .listStyle(.plain)
                    .searchable(text: $searchText, prompt: ConstantsString.search)
                }
            }
        }
        .task {
            viewModel.setModelContext(modelContext)
            await loadCountries()
        }
        .environmentObject(viewModel)
        .alert(ConstantsString.error, isPresented: $showingError) {
            Button("OK") {
                showingError = false
                viewModel.errorMessage = nil
            }
            Button(ConstantsString.repeatButton) {
                Task {
                    await loadCountries()
                }
            }
        } message: {
            Text(viewModel.errorMessage ?? ConstantsString.unknownError)
        }
        .onChange(of: viewModel.errorMessage) { oldValue, newValue in
            if newValue != nil {
                showingError = true
            }
        }
    }
    // MARK: - Private methods
    private func loadCountries() async {
        await viewModel.fetchCountries()
    }
}

#Preview {
    CountriesListView()
}

//
//  CountryDetailView.swift
//  TestCountries
//
//  Created by Victoria Isaeva on 27.10.2025.
//

import SwiftUI
import MapKit
import Kingfisher
import SwiftData
import WidgetKit

struct CountryDetailView: View {
    let country: Country
    @State private var display: Country
    @State private var showingError = false
    @EnvironmentObject var viewModel: CountriesViewModel
    @Query private var favorites: [FavoriteCountry]
    @Environment(\.modelContext) private var modelContext
    
    init(country: Country) {
        self.country = country
        _display = State(wrappedValue: country)
    }
    
    private var isFavorite: Bool {
        favorites.contains { $0.commonName == display.name.common }
    }
    
    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView(ConstantsString.loading)
                    .progressViewStyle(.circular)
                    .scaleEffect(1.5)
            } else {
                ScrollView {
                    VStack (alignment: .leading) {
                        
                        flagView
                            .frame(maxWidth: .infinity)
                            .padding(.top)
                        
                        VStack(alignment: .leading) {
                            Text(ConstantsString.officialName)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(display.officialName)
                                .font(.title3)
                                .bold()
                        }
                        .padding(.horizontal)
                        
                        Divider()
                        
                        VStack(alignment: .leading, spacing: 8) {
                            InfoRow(title: ConstantsString.capital, value: display.capitalText)
                            InfoRow(title: ConstantsString.population, value: display.populationText)
                            InfoRow(title: ConstantsString.population, value: display.areaText)
                            InfoRow(title: ConstantsString.currency, value: display.currenciesText)
                            InfoRow(title: ConstantsString.region, value: display.region ?? "—")
                        }
                        .padding(.horizontal)
                        
                        Divider()
                        languageView
                            .padding(.horizontal)
                        
                        Divider()
                        timezoneView
                            .padding(.horizontal)
                        
                        Divider()
                        locationView
                        
                        Divider()
                        buttonsView
                            .padding(.horizontal)
                            .padding(.bottom)
                    }
                }
                .navigationTitle(display.name.common)
                .navigationBarTitleDisplayMode(.inline)
            }
        }
        .task {
            await loadDetails()
        }
        .alert(ConstantsString.error, isPresented: $showingError) {
            Button("OK") {
                showingError = false
            }
            Button(ConstantsString.repeatButton) {
                Task {
                    await loadDetails()
                    
                }
            }
        } message: {
            Text(viewModel.errorMessage ?? ConstantsString.unknownError)
        }
    }
    // MARK: - Private methods
    private func loadDetails() async {
        if display.population == nil || display.latlng == nil {
            let detailed = await viewModel.fetchCountryDetails(named: display.name.common)
            if let detailed = detailed {
                display = detailed
                showingError = false
            } else {
                showingError = true
            }
        }
    }
    
    private func toggleFavorite() {
        let commonName = display.name.common
        if let existing = favorites.first(where: { $0.commonName == commonName }) {
            modelContext.delete(existing)
            WidgetCenter.shared.reloadAllTimelines()
        } else {
            let newFav = FavoriteCountry(from: display)
            modelContext.insert(newFav)
            WidgetCenter.shared.reloadAllTimelines()
        }
        try? modelContext.save()
    }
}

// MARK: - Extension
extension CountryDetailView {
    @ViewBuilder
    var flagView: some View {
        if let png = display.flags.png, let url = URL(string: png) {
            KFImage(url)
                .resizable()
                .scaledToFit()
                .frame(height: 120)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .padding(.horizontal)
        } else {
            Text("🏳️").font(.system(size: 100))
        }
    }
    
    var languageView: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(ConstantsString.languages)
                .font(.headline)
            Text(display.languagesText)
                .foregroundColor(.secondary)
        }
    }
    
    var timezoneView: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(ConstantsString.timeZones)
                .font(.headline)
            ForEach(display.timezonesList, id: \.self) { tz in
                Text(tz)
                    .foregroundColor(.secondary)
                    .font(.subheadline)
            }
        }
    }
    
    var locationView: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(ConstantsString.location)
                .font(.headline)
                .padding(.horizontal)
            
            if let c = display.coords {
                Text("\(ConstantsString.coordinates): \(c.latitude.formatCoord), \(c.longitude.formatCoord)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
                
                Map(position: .constant(.region(MKCoordinateRegion(
                    center: c,
                    span: MKCoordinateSpan(latitudeDelta: 20, longitudeDelta: 20)
                )))) {
                    Marker(display.name.common, coordinate: c)
                }
                .frame(height: 250)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal)
            }
        }
    }
    
    var buttonsView: some View {
        HStack(spacing: 15) {
            Button(action: {
                toggleFavorite()
            }) {
                HStack {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                    Text(isFavorite ? ConstantsString.inFavorites : ConstantsString.addToFavorites)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .padding(.horizontal)
                .background(isFavorite ? Color.red.opacity(0.1) : Color.gray.opacity(0.1))
                .foregroundColor(isFavorite ? .red : .primary)
                .cornerRadius(10)
            }
            ShareLink(item: viewModel.createShareText(for: display)) {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                    Text(ConstantsString.share)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .padding(.horizontal)
                .background(Color.blue.opacity(0.1))
                .foregroundColor(.blue)
                .cornerRadius(10)
            }
        }
    }
}

#Preview {
    let mock = Country(
        name: .init(common: "Japan", official: "Japan"),
        flags: .init(png: "https://flagcdn.com/w320/jp.png", svg: nil, alt: nil),
        flag: "🇯🇵",
        region: "Asia",
        capital: ["Tokyo"],
        population: 125_700_000,
        area: 377_975,
        currencies: ["JPY": .init(name: "Japanese yen", symbol: "¥")],
        languages: ["jpn": "Japanese"],
        timezones: ["UTC+09:00"],
        latlng: [36.0, 138.0]
    )
    NavigationStack {
        CountryDetailView(country: mock)
            .environmentObject(CountriesViewModel())
            .modelContainer(for: FavoriteCountry.self)
    }
}

// MARK: - Info Row
struct InfoRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .bold()
        }
    }
}

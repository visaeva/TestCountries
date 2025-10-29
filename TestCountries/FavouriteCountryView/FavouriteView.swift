//
//  FavouriteView.swift
//  TestCountries
//
//  Created by Victoria Isaeva on 27.10.2025.
//

import SwiftUI
import Kingfisher
import SwiftData
import WidgetKit

struct FavoriteView: View {
    @EnvironmentObject var viewModel: CountriesViewModel
    @Query(sort: \FavoriteCountry.commonName) private var favorites: [FavoriteCountry]
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(favorites, id: \.id) { fav in
                    NavigationLink {
                        CountryDetailView(country: makeBasicCountry(from: fav))
                    } label: {
                        HStack(spacing: 15) {
                            if let png = fav.flagPng, let url = URL(string: png) {
                                KFImage(url)
                                    .placeholder { Color.gray.opacity(0.2) }
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 40, height: 30)
                                    .clipShape(RoundedRectangle(cornerRadius: 4))
                            } else {
                                Text(fav.flagEmoji)
                                    .font(.system(size: 40))
                            }
                            
                            VStack(alignment: .leading, spacing: 5) {
                                Text(fav.commonName)
                                    .font(.headline)
                                Text(fav.region ?? "—")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Button(action: {
                                modelContext.delete(fav)
                                try? modelContext.save()
                                WidgetCenter.shared.reloadAllTimelines()
                            }) {
                                Image(systemName: "heart.fill")
                                    .foregroundColor(.red)
                                    .font(.system(size: 18))
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.vertical, 5)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            modelContext.delete(fav)
                            try? modelContext.save()
                            WidgetCenter.shared.reloadAllTimelines()
                        } label: {
                            Label("Remove", systemImage: "heart.slash")
                        }
                    }
                }
                .listRowSeparator(.hidden)
            }
            .listStyle(.plain)
            .navigationTitle(ConstantsString.favorites)
            .navigationBarTitleDisplayMode(.inline)
            .overlay {
                if favorites.isEmpty {
                    ContentUnavailableView(
                        ConstantsString.noFavorites,
                        systemImage: "heart.slash"
                    )
                }
            }
        }
    }
    
    // MARK: - Private methods
    private func makeBasicCountry(from fav: FavoriteCountry) -> Country {
        Country(
            name: Country.Name(common: fav.commonName, official: fav.officialName),
            flags: Country.Flags(png: fav.flagPng, svg: nil, alt: nil),
            flag: fav.flagEmoji,
            region: fav.region,
            capital: nil,
            population: nil,
            area: nil,
            currencies: [:],
            languages: [:],
            timezones: [],
            latlng: nil
        )
    }
}

#Preview {
    FavoriteView()
        .environmentObject(CountriesViewModel())
        .modelContainer(for: FavoriteCountry.self)
}

//
//  FavoritesCountriesWidget.swift
//  FavoritesCountriesWidget
//
//  Created by Victoria Isaeva on 29.10.2025.
//

import WidgetKit
import SwiftUI
import SwiftData

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> FavoriteCountryEntry {
        FavoriteCountryEntry(
            date: Date(),
            countries: [
                FavoriteCountryData(commonName: "Germany", flagEmoji: "🇩🇪", region: "Europe"),
                FavoriteCountryData(commonName: "Australia", flagEmoji: "🇦🇺", region: "Oceania")
            ]
        )
    }
    
    func getSnapshot(in context: Context, completion: @escaping (FavoriteCountryEntry) -> ()) {
        let entry = placeholder(in: context)
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        Task {
            let favorites = await fetchFavorites()
            let entry = FavoriteCountryEntry(date: Date(), countries: favorites)
            let timeline = Timeline(entries: [entry], policy: .atEnd)
            completion(timeline)
        }
    }
    
    private func fetchFavorites() async -> [FavoriteCountryData] {
        let context = ModelContext(SharedModelContainer.shared)
        let descriptor = FetchDescriptor<FavoriteCountry>(
            sortBy: [SortDescriptor(\.commonName)]
        )
        
        do {
            let favorites = try context.fetch(descriptor)
            return favorites.prefix(5).map { fav in
                FavoriteCountryData(
                    commonName: fav.commonName,
                    flagEmoji: fav.flagEmoji,
                    region: fav.region ?? "—"
                )
            }
        } catch {
            print("Error fetching favorites: \(error)")
            return []
        }
    }
}

struct FavoriteCountriesWidgetEntryView : View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Favorites")
                .font(.headline)
                .foregroundColor(.black)
            
            if entry.countries.isEmpty {
                Text("No favorites 💔")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ForEach(entry.countries.prefix(maxCountries)) { country in
                    HStack {
                        Text(country.flagEmoji)
                            .font(.title2)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(country.commonName)
                                .font(.subheadline)
                            Text(country.region)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 2)
                    
                }
            }
        }
    }
    
    private var maxCountries: Int {
        switch family {
        case .systemSmall:
            return 3
        case .systemMedium:
            return 4
        case .systemLarge:
            return 8
        default:
            return 5
        }
    }
}

struct FavoriteCountriesWidget: Widget {
    let kind: String = "FavoriteCountriesWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            FavoriteCountriesWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Favorite Countries")
        .description("Your favorite countries")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

#Preview(as: .systemSmall) {
    FavoriteCountriesWidget()
} timeline: {
    FavoriteCountryEntry(
        date: .now,
        countries: [
            FavoriteCountryData(commonName: "Germany", flagEmoji: "🇩🇪", region: "Europe"),
            FavoriteCountryData(commonName: "Australia", flagEmoji: "🇦🇺", region: "Oceania")
        ]
    )
}

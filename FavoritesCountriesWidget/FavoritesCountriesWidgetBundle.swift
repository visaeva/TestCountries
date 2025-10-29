//
//  FavoritesCountriesWidgetBundle.swift
//  FavoritesCountriesWidget
//
//  Created by Victoria Isaeva on 29.10.2025.
//

import WidgetKit
import SwiftUI

@main
struct FavoritesCountriesWidgetBundle: WidgetBundle {
    var body: some Widget {
        FavoriteCountriesWidget()
        FavoritesCountriesWidgetControl()
        FavoritesCountriesWidgetLiveActivity()
    }
}

//
//  FavoritesCountriesWidgetLiveActivity.swift
//  FavoritesCountriesWidget
//
//  Created by Victoria Isaeva on 29.10.2025.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct FavoritesCountriesWidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct FavoritesCountriesWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FavoritesCountriesWidgetAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension FavoritesCountriesWidgetAttributes {
    fileprivate static var preview: FavoritesCountriesWidgetAttributes {
        FavoritesCountriesWidgetAttributes(name: "World")
    }
}

extension FavoritesCountriesWidgetAttributes.ContentState {
    fileprivate static var smiley: FavoritesCountriesWidgetAttributes.ContentState {
        FavoritesCountriesWidgetAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: FavoritesCountriesWidgetAttributes.ContentState {
         FavoritesCountriesWidgetAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: FavoritesCountriesWidgetAttributes.preview) {
   FavoritesCountriesWidgetLiveActivity()
} contentStates: {
    FavoritesCountriesWidgetAttributes.ContentState.smiley
    FavoritesCountriesWidgetAttributes.ContentState.starEyes
}

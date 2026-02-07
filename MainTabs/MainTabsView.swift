//
//  MainTabsView.swift
//  TynysDay
//
//  Created by Yasmin Tleukhan on 06.02.2026.
//

import SwiftUI

struct MainTabsView: View {

    @EnvironmentObject private var language: LanguageStore

    private enum Tab: Hashable {
        case home
        case forecast
        case routes
        case health
        case profile
    }

    @State private var selection: Tab = .home

    var body: some View {
        TabView(selection: $selection) {

            HomeView()
                .tag(Tab.home)
                .tabItem {
                    Label(LocalizedStringKey("tab.home"), systemImage: "house")
                }

            ForecastPlaceholderView()
                .tag(Tab.forecast)
                .tabItem {
                    Label(LocalizedStringKey("tab.forecast"), systemImage: "clock")
                }

            RoutesPlaceholderView()
                .tag(Tab.routes)
                .tabItem {
                    Label(LocalizedStringKey("tab.routes"), systemImage: "map")
                }

            HealthPlaceholderView()
                .tag(Tab.health)
                .tabItem {
                    Label(LocalizedStringKey("tab.health"), systemImage: "heart.text.square")
                }

            ProfileView()
                .tag(Tab.profile)
                .tabItem {
                    Label(LocalizedStringKey("tab.profile"), systemImage: "person.crop.circle")
                }
        }
        // ✅ Keep the current tab when language changes
        .id(language.selected)
    }
}

// MARK: - Placeholders (temporary)

private struct ForecastPlaceholderView: View {
    var body: some View {
        NavigationStack {
            Text(LocalizedStringKey("forecast.placeholder"))
                .navigationTitle(Text(LocalizedStringKey("tab.forecast")))
        }
    }
}

private struct RoutesPlaceholderView: View {
    var body: some View {
        NavigationStack {
            Text(LocalizedStringKey("routes.placeholder"))
                .navigationTitle(Text(LocalizedStringKey("tab.routes")))
        }
    }
}

private struct HealthPlaceholderView: View {
    var body: some View {
        NavigationStack {
            Text(LocalizedStringKey("health.placeholder"))
                .navigationTitle(Text(LocalizedStringKey("tab.health")))
        }
    }
}

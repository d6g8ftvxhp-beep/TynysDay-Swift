//
//  ContentView.swift
//  TynysDay
//
//  Created by Yasmin Tleukhan on 05.02.2026.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("onboardingCompleted") private var onboardingCompleted: Bool = false
    @AppStorage("locationPermissionRequested") private var locationPermissionRequested: Bool = false

    @EnvironmentObject private var session: SessionStore
    @EnvironmentObject private var theme: ThemeStore
    @EnvironmentObject private var language: LanguageStore
    @EnvironmentObject private var location: LocationStore

    var body: some View {
        Group {
            if !onboardingCompleted {
                OnboardingView {
                    onboardingCompleted = true
                }
            } else if session.user == nil {
                AuthView {
                    // Nothing: Firebase listener updates session.user
                }
            } else {
                MainTabsView()
            }
        }
        .preferredColorScheme(theme.prefersDarkMode ? .dark : .light)
        .environment(\.locale, language.locale ?? Locale.autoupdatingCurrent)
        .onAppear {
            session.start()
        }
        .onDisappear {
            session.stop()
        }
        .onChange(of: session.user) { _, newUser in
            if newUser == nil {
                theme.resetToDefault()
                // Optional: if you want to re-ask next time after logout, uncomment:
                // locationPermissionRequested = false
            } else {
                Task { await theme.loadFromFirestoreIfAuthed() }

                // Request location permission once, right after auth.
                if !locationPermissionRequested {
                    locationPermissionRequested = true
                    location.requestWhenInUseAuthorization()
                    // startUpdates will be triggered automatically after authorization in LocationStore
                }
            }
        }
    }
}

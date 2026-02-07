//
//  TynysDayApp.swift
//  TynysDay
//
//  Created by Yasmin Tleukhan on 05.02.2026.
//

import SwiftUI
import FirebaseCore

@main
struct TynysDayApp: App {

    @StateObject private var session = SessionStore()
    @StateObject private var theme = ThemeStore()
    @StateObject private var language = LanguageStore()
    @StateObject private var location = LocationStore()

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(session)
                .environmentObject(theme)
                .environmentObject(language)
                .environmentObject(location)
                .environment(\.locale, language.locale)
        }
    }
}

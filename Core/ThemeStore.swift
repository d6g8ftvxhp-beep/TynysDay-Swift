//
//  ThemeStore.swift
//  TynysDay
//
//  Created by Yasmin Tleukhan on 06.02.2026.
//

import Foundation
import Combine
import FirebaseAuth

@MainActor
final class ThemeStore: ObservableObject {

    @Published var prefersDarkMode: Bool = false
    @Published var isLoading: Bool = false

    func resetToDefault() {
        prefersDarkMode = false
        isLoading = false
    }

    func loadFromFirestoreIfAuthed() async {
        guard Auth.auth().currentUser != nil else {
            resetToDefault()
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let profile = try await FirestoreService.shared.fetchProfile()
            prefersDarkMode = profile.prefersDarkMode
        } catch {
            // Keep current value if loading fails
        }
    }

    func apply(_ value: Bool) {
        prefersDarkMode = value
    }
}

//
//  ProfileViewModel.swift
//  TynysDay
//
//  Created by Yasmin Tleukhan on 06.02.2026.
//

import Foundation
import Combine

@MainActor
final class ProfileViewModel: ObservableObject {

    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    // Editable fields
    @Published var email: String = ""
    @Published var city: String = ""
    @Published var conditions: [String] = []
    @Published var prefersDarkMode: Bool = false

    func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let profile = try await FirestoreService.shared.fetchProfile()

            email = profile.email
            city = profile.city
            conditions = profile.conditions
            prefersDarkMode = profile.prefersDarkMode

        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func save() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            try await FirestoreService.shared.updateProfile(
                conditions: conditions,
                city: city,
                prefersDarkMode: prefersDarkMode
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

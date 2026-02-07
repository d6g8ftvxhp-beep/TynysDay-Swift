//
//  UserProfile.swift
//  TynysDay
//
//  Created by Yasmin Tleukhan on 06.02.2026.
//

import Foundation
import FirebaseFirestore

struct UserProfile: Codable, Identifiable {

    // MARK: - Identity
    let id: String          // == uid (document id)
    let email: String

    // MARK: - Personalization
    var conditions: [String]
    var city: String
    var prefersDarkMode: Bool

    // MARK: - Metadata
    let createdAt: Timestamp

    // MARK: - Initializer
    init(
        id: String,
        email: String,
        conditions: [String] = [],
        city: String = "",
        prefersDarkMode: Bool = false,
        createdAt: Timestamp = Timestamp()
    ) {
        self.id = id
        self.email = email
        self.conditions = conditions
        self.city = city
        self.prefersDarkMode = prefersDarkMode
        self.createdAt = createdAt
    }
}

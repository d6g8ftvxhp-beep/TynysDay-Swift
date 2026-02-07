//
//  FirestoreService.swift
//  TynysDay
//
//  Created by Yasmin Tleukhan on 06.02.2026.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

final class FirestoreService {

    static let shared = FirestoreService()

    private let db: Firestore

    private init() {
        self.db = Firestore.firestore()
    }

    // MARK: - References

    private func userDoc(uid: String) -> DocumentReference {
        db.collection("users").document(uid)
    }

    // MARK: - Create (if needed)

    func createUserProfileIfNeeded() async throws {
        guard let user = Auth.auth().currentUser else {
            throw FirestoreServiceError.notAuthenticated
        }

        let ref = userDoc(uid: user.uid)
        let snap = try await ref.getDocument()

        if snap.exists {
            return
        }

        let profile = UserProfile(
            id: user.uid,
            email: user.email ?? "",
            conditions: [],
            city: "",
            prefersDarkMode: false,
            createdAt: Timestamp()
        )

        try ref.setData(from: profile, merge: false)
    }

    // MARK: - Fetch

    func fetchProfile() async throws -> UserProfile {
        guard let user = Auth.auth().currentUser else {
            throw FirestoreServiceError.notAuthenticated
        }

        let ref = userDoc(uid: user.uid)

        // ❗ Correct usage: data(as:) returns NON-optional
        let profile = try await ref.getDocument(as: UserProfile.self)
        return profile
    }

    // MARK: - Update

    func updateProfile(
        conditions: [String]? = nil,
        city: String? = nil,
        prefersDarkMode: Bool? = nil
    ) async throws {
        guard let user = Auth.auth().currentUser else {
            throw FirestoreServiceError.notAuthenticated
        }

        var updates: [String: Any] = [:]

        if let conditions { updates["conditions"] = conditions }
        if let city { updates["city"] = city }
        if let prefersDarkMode { updates["prefersDarkMode"] = prefersDarkMode }

        if updates.isEmpty { return }

        let ref = userDoc(uid: user.uid)
        try await ref.updateData(updates)
    }
}

// MARK: - Errors

enum FirestoreServiceError: LocalizedError {
    case notAuthenticated
    case profileMissing

    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "User is not authenticated."
        case .profileMissing:
            return "User profile does not exist in Firestore."
        }
    }
}

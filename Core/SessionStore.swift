//
//  SessionStore.swift
//  TynysDay
//
//  Created by Yasmin Tleukhan on 06.02.2026.
//

import Foundation
import Combine
import FirebaseAuth

@MainActor
final class SessionStore: ObservableObject {

    @Published var user: FirebaseAuth.User? = nil

    private var handle: AuthStateDidChangeListenerHandle?

    func start() {
        handle = Auth.auth().addStateDidChangeListener { _, user in
            self.user = user
        }
    }

    func stop() {
        if let handle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
        handle = nil
    }

    func signOut() {
        do {
            try Auth.auth().signOut()
        } catch {
            print("Sign out error: \(error)")
        }
    }
}

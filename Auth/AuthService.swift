//
//  AuthService.swift
//  TynysDay
//
//  Created by Yasmin Tleukhan on 06.02.2026.
//

import Foundation
import FirebaseAuth

enum AuthError: LocalizedError {
    case invalidCredentials
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "Неверный email или пароль."
        case .unknown(let message):
            return message
        }
    }
}

final class AuthService {

    func signIn(email: String, password: String) async throws {
        do {
            _ = try await Auth.auth().signIn(withEmail: email, password: password)
        } catch {
            throw mapError(error)
        }
    }

    func signUp(email: String, password: String) async throws {
        do {
            _ = try await Auth.auth().createUser(withEmail: email, password: password)

            // ✅ Create Firestore profile immediately after successful registration
            try await FirestoreService.shared.createUserProfileIfNeeded()

        } catch {
            throw mapError(error)
        }
    }

    func resetPassword(email: String) async throws {
        do {
            try await Auth.auth().sendPasswordReset(withEmail: email)
        } catch {
            throw mapError(error)
        }
    }

    // MARK: - Error mapping

    private func mapError(_ error: Error) -> AuthError {
        let nsError = error as NSError
        let code = AuthErrorCode(rawValue: nsError.code)

        switch code {
        case .wrongPassword, .invalidEmail, .userNotFound:
            return .invalidCredentials

        case .emailAlreadyInUse:
            return .unknown("Этот email уже зарегистрирован.")

        case .weakPassword:
            return .unknown("Пароль слишком слабый.")

        default:
            return .unknown(nsError.localizedDescription)
        }
    }

}

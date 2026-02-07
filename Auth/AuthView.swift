//
//  AuthView.swift
//  TynysDay
//
//  Created by Yasmin Tleukhan on 06.02.2026.
//

import SwiftUI

struct AuthView: View {
    enum Mode { case login, signup }

    @State private var mode: Mode = .login
    @State private var email: String = ""
    @State private var password: String = ""

    @State private var isLoading: Bool = false
    @State private var errorText: String? = nil

    let onAuthed: () -> Void
    private let service = AuthService()

    var body: some View {
        NavigationStack {
            ZStack {
                // Фон простой и чистый (как iOS)
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.black.opacity(0.92),
                        Color.black.opacity(0.75)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 16) {
                    Spacer(minLength: 24)

                    Text("TynysDay")
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundColor(.white)

                    Text(mode == .login ? "Вход" : "Регистрация")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white.opacity(0.85))

                    VStack(spacing: 12) {
                        TextField("Email", text: $email)
                            .textInputAutocapitalization(.never)
                            .keyboardType(.emailAddress)
                            .autocorrectionDisabled()
                            .padding(14)
                            .background(Color.white.opacity(0.10))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))

                        SecureField("Password", text: $password)
                            .padding(14)
                            .background(Color.white.opacity(0.10))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(.top, 10)

                    if let errorText {
                        Text(errorText)
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.red.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }

                    Button {
                        Task { await submit() }
                    } label: {
                        Text(mode == .login ? "Sign In" : "Create account")
                            .font(.system(size: 16, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.white.opacity(0.92))
                            .foregroundColor(.black)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .disabled(isLoading)

                    HStack(spacing: 10) {
                        Button {
                            mode = (mode == .login ? .signup : .login)
                            errorText = nil
                        } label: {
                            Text(mode == .login ? "Create account" : "I already have an account")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.85))
                        }

                        Spacer()
                    }
                    .padding(.top, 6)

                    Spacer()

                }
                .padding(.horizontal, 22)

                if isLoading {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(1.2)
                }
            }
            .navigationBarHidden(true)
        }
    }

    private func submit() async {
        errorText = nil
        isLoading = true
        defer { isLoading = false }

        do {
            if mode == .login {
                try await service.signIn(email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                                         password: password)
            } else {
                try await service.signUp(email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                                         password: password)
            }
            onAuthed()
        } catch {
            errorText = (error as? LocalizedError)?.errorDescription ?? "Ошибка."
        }
    }
}

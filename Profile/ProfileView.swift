//
//  ProfileView.swift
//  TynysDay
//
//  Created by Yasmin Tleukhan on 06.02.2026.
//

import SwiftUI

struct ProfileView: View {

    @EnvironmentObject private var session: SessionStore
    @EnvironmentObject private var theme: ThemeStore
    @EnvironmentObject private var language: LanguageStore

    @StateObject private var vm = ProfileViewModel()

    // Stored values (stable, saved to Firestore). UI labels are localized.
    private let allConditionsStoredValues: [String] = [
        "Asthma",
        "Bronchitis",
        "Allergy",
        "COPD",
        "Other"
    ]

    var body: some View {
        NavigationView {
            Form {

                // MARK: - Account
                Section(header: Text("profile.section.account")) {
                    HStack {
                        Text("profile.email")
                        Spacer()
                        Text(vm.email.isEmpty ? "—" : vm.email)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }

                // MARK: - Preferences
                Section(header: Text("profile.section.preferences")) {
                    TextField("profile.city.placeholder", text: $vm.city)
                        .textInputAutocapitalization(.words)

                    Toggle("profile.darkmode", isOn: $vm.prefersDarkMode)
                        .onChange(of: vm.prefersDarkMode) { _, newValue in
                            theme.apply(newValue)

                            Task {
                                do {
                                    try await FirestoreService.shared.updateProfile(prefersDarkMode: newValue)
                                } catch {
                                    vm.errorMessage = error.localizedDescription
                                }
                            }
                        }
                }

                // MARK: - Language
                Section(header: Text("profile.section.language")) {
                    Picker("profile.language", selection: $language.selected) {
                        ForEach(LanguageStore.AppLanguage.allCases) { lang in
                            Text(lang.displayName).tag(lang)
                        }
                    }
                    .onChange(of: language.selected) { _, newValue in
                        language.set(newValue)
                    }
                }

                // MARK: - Health Conditions
                Section(header: Text("profile.section.conditions")) {
                    ForEach(allConditionsStoredValues, id: \.self) { storedValue in
                        Button {
                            toggleCondition(storedValue)
                        } label: {
                            HStack {
                                Text(LocalizedStringKey(conditionKey(forStoredValue: storedValue)))
                                Spacer()
                                if vm.conditions.contains(storedValue) {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }

                // MARK: - Save
                Section {
                    Button {
                        Task { await vm.save() }
                    } label: {
                        if vm.isLoading {
                            ProgressView()
                        } else {
                            Text("profile.save")
                        }
                    }
                    .disabled(vm.isLoading)
                }

                // MARK: - Sign out
                Section {
                    Button(role: .destructive) {
                        session.signOut()
                    } label: {
                        Text("profile.signout")
                    }
                }

                if let error = vm.errorMessage {
                    Section {
                        Text(error)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(Text("profile.title"))
            .task {
                await vm.load()
                theme.apply(vm.prefersDarkMode)
            }
        }
        // ✅ IMPORTANT: force rebuild when language changes (fixes stuck nav title + section headers)
        .id(language.selected)
    }

    private func toggleCondition(_ storedValue: String) {
        if vm.conditions.contains(storedValue) {
            vm.conditions.removeAll { $0 == storedValue }
        } else {
            vm.conditions.append(storedValue)
        }
    }

    private func conditionKey(forStoredValue storedValue: String) -> String {
        switch storedValue {
        case "Asthma":
            return "condition.asthma"
        case "Bronchitis":
            return "condition.bronchitis"
        case "Allergy":
            return "condition.allergy"
        case "COPD":
            return "condition.copd"
        case "Other":
            return "condition.other"
        default:
            return storedValue
        }
    }
}

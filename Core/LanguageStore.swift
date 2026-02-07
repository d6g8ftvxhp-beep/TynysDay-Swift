//
//  LanguageStore.swift
//  TynysDay
//
//  Created by Yasmin Tleukhan on 06.02.2026.
//

import Foundation
import Combine
import SwiftUI

@MainActor
final class LanguageStore: ObservableObject {

    enum AppLanguage: String, CaseIterable, Identifiable {
        case en
        case ru
        case kk

        var id: String { rawValue }

        var displayName: String {
            switch self {
            case .en: return "English"
            case .ru: return "Русский"
            case .kk: return "Қазақша"
            }
        }

        /// iOS locale identifiers
        var localeIdentifier: String {
            switch self {
            case .en: return "en"
            case .ru: return "ru"
            case .kk: return "kk"
            }
        }
    }

    @Published var selected: AppLanguage

    private let storageKey = "selectedLanguage"

    init() {
        let saved = UserDefaults.standard.string(forKey: storageKey)
        self.selected = AppLanguage(rawValue: saved ?? "") ?? .en
    }

    /// ✅ IMPORTANT: Not optional. This is what SwiftUI needs in `.environment(\.locale, ...)`
    var locale: Locale {
        Locale(identifier: selected.localeIdentifier)
    }

    func set(_ language: AppLanguage) {
        selected = language
        UserDefaults.standard.set(language.rawValue, forKey: storageKey)
        objectWillChange.send()
    }
}

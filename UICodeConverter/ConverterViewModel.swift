//
//  ConverterViewModel.swift
//  UICodeConverter
//

import SwiftUI

// MARK: - Language model

enum UILanguage: String, CaseIterable, Identifiable {
    case swiftUI = "SwiftUI"
    case jetpackCompose = "Jetpack Compose"

    var id: String { rawValue }
    var displayName: String { rawValue }

    var opposite: UILanguage {
        self == .swiftUI ? .jetpackCompose : .swiftUI
    }
}

// MARK: - ViewModel

@Observable
final class ConverterViewModel {

    var apiKey: String = UserDefaults.standard.string(forKey: "anthropicAPIKey") ?? "" {
        didSet { UserDefaults.standard.set(apiKey, forKey: "anthropicAPIKey") }
    }

    var sourceLanguage: UILanguage = .swiftUI
    var inputCode: String = ""
    var outputCode: String = ""
    var isConverting: Bool = false
    var errorMessage: String? = nil
    var showingSettings: Bool = false

    var targetLanguage: UILanguage { sourceLanguage.opposite }

    private let service = AnthropicService()

    @MainActor
    func convert() async {
        guard !inputCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Please enter some code to convert."
            return
        }
        isConverting = true
        errorMessage = nil
        outputCode = ""
        do {
            outputCode = try await service.convert(
                code: inputCode,
                sourceLanguage: sourceLanguage,
                apiKey: apiKey
            )
        } catch {
            errorMessage = error.localizedDescription
        }
        isConverting = false
    }
}

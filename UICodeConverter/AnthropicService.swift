//
//  AnthropicService.swift
//  UICodeConverter
//

import Foundation

// MARK: - Request / Response models

private struct AnthropicRequest: Encodable {
    let model: String
    let max_tokens: Int
    let messages: [AnthropicMessage]
}

private struct AnthropicMessage: Encodable {
    let role: String
    let content: String
}

private struct AnthropicResponse: Decodable {
    struct Content: Decodable {
        let type: String
        let text: String
    }
    let content: [Content]
}

// MARK: - Error types

enum AnthropicError: LocalizedError {
    case missingAPIKey
    case httpError(Int, String?)
    case decodingError(String)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "No API key set. Open Settings (gear icon) and enter your Anthropic API key."
        case .httpError(let code, let detail):
            if let detail {
                return "API request failed with HTTP \(code): \(detail)"
            }
            return "API request failed with HTTP \(code)."
        case .decodingError(let detail):
            return "Could not parse API response: \(detail)"
        }
    }
}

// MARK: - Service

struct AnthropicService {
    private let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!
    private let apiVersion = "2023-06-01"
    private let model = "claude-sonnet-4-6"

    func convert(
        code: String,
        sourceLanguage: UILanguage,
        apiKey: String
    ) async throws -> String {
        guard !apiKey.trimmingCharacters(in: .whitespaces).isEmpty else {
            throw AnthropicError.missingAPIKey
        }

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue(apiVersion, forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = AnthropicRequest(
            model: model,
            max_tokens: 4096,
            messages: [AnthropicMessage(role: "user", content: buildPrompt(code: code, sourceLanguage: sourceLanguage))]
        )
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)

        if let httpResponse = response as? HTTPURLResponse,
           !(200..<300).contains(httpResponse.statusCode) {
            struct APIErrorBody: Decodable {
                struct Inner: Decodable { let message: String }
                let error: Inner
            }
            let detail = try? JSONDecoder().decode(APIErrorBody.self, from: data).error.message
            throw AnthropicError.httpError(httpResponse.statusCode, detail)
        }

        let decoded = try JSONDecoder().decode(AnthropicResponse.self, from: data)
        guard let textBlock = decoded.content.first(where: { $0.type == "text" }) else {
            throw AnthropicError.decodingError("Response contained no text content block.")
        }
        return textBlock.text
    }

    // MARK: - Prompt

    private func buildPrompt(code: String, sourceLanguage: UILanguage) -> String {
        let target = sourceLanguage.opposite
        return """
        You are an expert mobile UI developer fluent in both SwiftUI and Jetpack Compose.
        Convert the following \(sourceLanguage.displayName) code to \(target.displayName).

        Rules:
        - Preserve the visual layout and component hierarchy as closely as possible.
        - Use idiomatic \(target.displayName) patterns and naming conventions.
        - Replace framework-specific modifiers with their closest equivalent.
        - Output ONLY the converted code, with no explanation, no markdown fences, and no commentary.
        - Do not include import statements unless strictly necessary for the output code.

        Source \(sourceLanguage.displayName) code:
        \(code)
        """
    }
}

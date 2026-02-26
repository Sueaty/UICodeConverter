//
//  SettingsView.swift
//  UICodeConverter
//

import SwiftUI

struct SettingsView: View {
    @Bindable var viewModel: ConverterViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Settings")
                .font(.title2)
                .fontWeight(.semibold)

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                Text("Anthropic API Key")
                    .font(.headline)

                SecureField("sk-ant-...", text: $viewModel.apiKey)
                    .textFieldStyle(.roundedBorder)
                    .frame(minWidth: 380)

                Text("Your key is stored locally in UserDefaults and is only sent to api.anthropic.com.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            HStack {
                Spacer()
                Button("Done") {
                    viewModel.showingSettings = false
                }
                .keyboardShortcut(.return, modifiers: [])
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(24)
        .frame(minWidth: 440, minHeight: 180)
    }
}

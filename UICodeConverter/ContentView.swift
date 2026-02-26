//
//  ContentView.swift
//  UICodeConverter
//
//  Created by 조수정 on 2/27/26.
//

import SwiftUI

struct ContentView: View {
    @State private var viewModel = ConverterViewModel()

    var body: some View {
        HSplitView {
            // MARK: Left pane — Input
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Source")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Picker("Language", selection: $viewModel.sourceLanguage) {
                        ForEach(UILanguage.allCases) { lang in
                            Text(lang.displayName).tag(lang)
                        }
                    }
                    .pickerStyle(.menu)
                    .labelsHidden()
                    .frame(width: 160)
                }

                codeEditor(
                    text: $viewModel.inputCode,
                    placeholder: "Paste your \(viewModel.sourceLanguage.displayName) code here...",
                    isEditable: true
                )
            }
            .padding()
            .frame(minWidth: 360)

            // MARK: Right pane — Output
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Output")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(viewModel.targetLanguage.displayName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(.quaternary, in: Capsule())
                }

                ZStack {
                    if viewModel.isConverting {
                        ProgressView("Converting...")
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        codeEditor(
                            text: $viewModel.outputCode,
                            placeholder: "Converted code will appear here.",
                            isEditable: false
                        )
                    }
                }
            }
            .padding()
            .frame(minWidth: 360)
        }
        .navigationTitle("ClientCodeConverter")
        .toolbar {
            // Convert button — centered in toolbar
            ToolbarItem(placement: .principal) {
                Button {
                    Task { await viewModel.convert() }
                } label: {
                    Label("Convert", systemImage: "arrow.left.arrow.right")
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.isConverting || viewModel.inputCode.isEmpty)
                .keyboardShortcut(.return, modifiers: [.command])
            }

            // Settings button — trailing
            ToolbarItem(placement: .automatic) {
                Button {
                    viewModel.showingSettings = true
                } label: {
                    Label("Settings", systemImage: "gear")
                }
            }
        }
        .sheet(isPresented: $viewModel.showingSettings) {
            SettingsView(viewModel: viewModel)
        }
        .alert(
            "Conversion Error",
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            ),
            actions: {
                Button("OK", role: .cancel) {}
            },
            message: {
                Text(viewModel.errorMessage ?? "")
            }
        )
    }

    // MARK: - Reusable monospace editor

    @ViewBuilder
    private func codeEditor(
        text: Binding<String>,
        placeholder: String,
        isEditable: Bool
    ) -> some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(nsColor: .textBackgroundColor))
                )

            if text.wrappedValue.isEmpty {
                Text(placeholder)
                    .font(.system(.body, design: .monospaced))
                    .foregroundStyle(.tertiary)
                    .padding(10)
                    .allowsHitTesting(false)
            }

            TextEditor(text: text)
                .font(.system(.body, design: .monospaced))
                .scrollContentBackground(.hidden)
                .padding(4)
                .disabled(!isEditable)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    ContentView()
        .frame(width: 1000, height: 680)
}

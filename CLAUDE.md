# UICodeConverter — Claude Context

## What this app does
macOS app ("ClientCodeConverter") that converts UI code between SwiftUI and Jetpack Compose using the Anthropic Claude API (`claude-sonnet-4-6`).

## Project setup
- **Deployment target:** macOS 15.5, Swift 5.0
- **Bundle ID:** `com.sueaty.cho.UICodeConverter`
- **No external dependencies** — pure SwiftUI + URLSession
- **File sync:** Uses `PBXFileSystemSynchronizedRootGroup` (Xcode 16). Any `.swift` file dropped into `UICodeConverter/` is **automatically compiled** — never edit `project.pbxproj` to add source files.

## File map

| File | Role |
|---|---|
| `UICodeConverterApp.swift` | `@main` entry; `WindowGroup` with `.defaultSize(1000, 680)` |
| `ContentView.swift` | `HSplitView` layout, toolbar (Convert + gear), alert, sheet wiring |
| `ConverterViewModel.swift` | `UILanguage` enum + `@Observable` view model owning all state |
| `AnthropicService.swift` | Stateless HTTP service; calls `POST /v1/messages` |
| `SettingsView.swift` | `SecureField` sheet for API key entry |
| `UICodeConverter.entitlements` | Sandbox + `network.client` + user-selected read-only |

## Key architectural decisions

- **`@Observable`** (not `ObservableObject`) — Swift 5.9 macro, macOS 14+. Use `@Bindable` in child views, `@State` in root view.
- **API key in UserDefaults** — stored under key `"anthropicAPIKey"` via stored property + `didSet` sync. A computed property backed by `UserDefaults` is NOT reliably tracked by `@Observable`.
- **No markdown in API output** — the Claude prompt explicitly says "no markdown fences, no commentary" to prevent backtick-wrapped code appearing as literal text in the editor.
- **`max_tokens: 4096`** — raise to `8192` if users report truncation on large files.

## Entitlements required
- `com.apple.security.app-sandbox` — always on
- `com.apple.security.network.client` — required for URLSession HTTPS calls; without this all network calls fail silently in sandbox
- `com.apple.security.files.user-selected.read-only` — kept for potential future file-open support

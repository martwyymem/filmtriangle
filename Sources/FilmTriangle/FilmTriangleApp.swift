import SwiftUI
import AppKit

/// Refers explicitly to `SwiftUI.State<Value>` property wrapper so Command Line Tools builds
/// without requiring Xcode's `SwiftUIMacros` plugin.
typealias ViewState<Value> = SwiftUI.State<Value>

@main
struct FilmTriangleApp: App {
    @ViewState private var appState = AppState()

    init() {
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    var body: some Scene {
        WindowGroup("FilmTriangle") {
            ContentView()
                .environment(appState)
                .preferredColorScheme(.dark)
                .frame(minWidth: 1100, minHeight: 720)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1320, height: 840)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Open Video…") {
                    appState.openVideoPanel()
                }
                .keyboardShortcut("o", modifiers: .command)

                Button("Import Custom .cube LUT…") {
                    appState.importCustomLUTPanel()
                }
                .keyboardShortcut("l", modifiers: [.command, .shift])

                Divider()

                Button("Export Film…") {
                    appState.exportFilm()
                }
                .keyboardShortcut("e", modifiers: .command)
                .disabled(appState.selectedVideoURL == nil || appState.isExporting)
            }
        }
    }
}

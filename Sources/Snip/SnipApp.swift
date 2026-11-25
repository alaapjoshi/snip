import AppKit
import SwiftUI

/// Starts the native menu and window when running the SwiftPM executable directly.
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate()
    }
}

/// Snip's single editor window and File menu.
@main
struct SnipApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    @State private var editor = Editor()

    var body: some Scene {
        Window("Snip", id: "editor") {
            EditorView(editor: editor)
        }
        .defaultSize(width: 980, height: 620)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Open…", action: editor.pickVideo).keyboardShortcut("o")
                Button("Export MP4…", action: editor.export).keyboardShortcut("e")
                    .disabled(editor.edit == nil || editor.progress != nil)
            }
            CommandGroup(replacing: .undoRedo) {
                Button("Undo", action: editor.undo).keyboardShortcut("z").disabled(!editor.canUndo)
            }
            CommandMenu("Clip") {
                Button("Split at Playhead", action: editor.split).keyboardShortcut("b")
                Button("Delete Clip", action: editor.deleteSelected).keyboardShortcut(.delete, modifiers: [])
                    .disabled(editor.selectedClip == nil)
            }
        }
    }
}

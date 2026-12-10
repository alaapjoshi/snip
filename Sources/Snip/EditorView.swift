import AVKit
import SnipCore
import SwiftUI

/// Preview on top, iMovie-style clip timeline underneath.
struct EditorView: View {
  @Bindable var editor: Editor

  var body: some View {
    Group {
      if let edit = editor.edit {
        VStack(spacing: EditorTheme.spacing) {
          PlayerSurface(player: editor.player)
            .background(.black)
            .clipShape(.rect(cornerRadius: EditorTheme.surfaceRadius))
          transport(edit)
          Timeline(editor: editor, edit: edit)
          hints
        }
        .padding(EditorTheme.windowPadding)
      } else {
        ContentUnavailableView {
          Label("Open a Video", systemImage: "film")
        } description: {
          Text("Drop a video here or choose a file to start editing.")
        } actions: {
          Button("Open Video…", action: editor.pickVideo)
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
      }
    }
    .frame(minWidth: EditorTheme.minimumWidth, minHeight: EditorTheme.minimumHeight)
    .background(EditorTheme.background)
    .tint(EditorTheme.accent)
    .toolbar {
      ToolbarItem {
        if let progress = editor.progress {
          ProgressView(
            "Exporting \(progress.formatted(.percent.precision(.fractionLength(0))))",
            value: progress
          )
          .frame(width: EditorTheme.exportProgressWidth)
        } else {
          Button("Export MP4", systemImage: "square.and.arrow.up", action: editor.export)
            .disabled(editor.edit == nil)
        }
      }
    }
    .overlay {
      if editor.isOpening {
        ProgressView("Opening video…")
          .padding(EditorTheme.windowPadding)
          .background(.regularMaterial, in: .rect(cornerRadius: EditorTheme.surfaceRadius))
      }
    }
    .onOpenURL(perform: editor.open)
    .dropDestination(for: URL.self) { urls, _ in
      guard urls.count == 1, let url = urls.first, url.isFileURL else { return false }
      editor.open(url)
      return true
    }
    .alert("Snip", isPresented: isShowingError) {
      Button("OK") { editor.error = nil }
    } message: {
      Text(editor.error ?? "")
    }
  }

  private var isShowingError: Binding<Bool> {
    Binding(
      get: { editor.error != nil },
      set: { presented in
        if !presented { editor.error = nil }
      }
    )
  }

  private func transport(_ edit: Edit) -> some View {
    HStack(spacing: EditorTheme.spacing) {
      Button(action: editor.togglePlayback) {
        Image(systemName: editor.isPlaying ? "pause.fill" : "play.fill").frame(width: 16)
      }
      .accessibilityLabel(editor.isPlaying ? "Pause" : "Play")
      .keyboardShortcut(.space, modifiers: [])
      Text("\(formattedTime(editor.position)) / \(formattedTime(edit.resultDuration))")
        .font(.callout.monospacedDigit())
        .foregroundStyle(.secondary)
      Spacer()
      Button("Split", systemImage: "scissors", action: editor.split)
      Button("Delete Clip", systemImage: "trash", action: editor.deleteSelected)
        .disabled(editor.selectedClip == nil || edit.clips.count < 2)
      Button("Undo", systemImage: "arrow.uturn.backward", action: editor.undo)
        .disabled(!editor.canUndo)
    }
    .buttonStyle(.bordered)
  }

  private var hints: some View {
    Text(
      "Click the timeline to move the playhead · ⌘B splits there · click a clip, then Delete to remove it · ⌘Z undoes"
    )
    .font(.caption)
    .foregroundStyle(.secondary)
  }
}

/// Draws the player with AVKit while SwiftUI supplies the controls.
private struct PlayerSurface: NSViewRepresentable {
  let player: AVPlayer

  func makeNSView(context: Context) -> AVPlayerView {
    let view = AVPlayerView()
    view.controlsStyle = .none
    view.player = player
    return view
  }

  func updateNSView(_ view: AVPlayerView, context: Context) {}
}

private func formattedTime(_ seconds: Double) -> String {
  let tenths = Int(max(0, seconds) * 10)
  return String(format: "%d:%02d.%d", tenths / 600, tenths / 10 % 60, tenths % 10)
}

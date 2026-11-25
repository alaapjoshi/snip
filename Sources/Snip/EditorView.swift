import AVKit
import SnipCore
import SwiftUI

/// Preview on top, iMovie-style clip timeline underneath.
struct EditorView: View {
    @Bindable var editor: Editor

    var body: some View {
        Group {
            if let edit = editor.edit {
                VStack(spacing: 12) {
                    PlayerSurface(player: editor.player)
                        .background(.black)
                        .clipShape(.rect(cornerRadius: 8))
                    transport(edit)
                    Timeline(editor: editor, edit: edit)
                    hints
                }
                .padding(16)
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
        .frame(minWidth: 680, minHeight: 480)
        .glassWindow()
        .toolbar {
            ToolbarItem {
                if let progress = editor.progress {
                    ProgressView("Exporting \(progress.formatted(.percent.precision(.fractionLength(0))))", value: progress)
                        .frame(width: 130)
                } else {
                    Button(action: editor.export) { Label("Export MP4", systemImage: "square.and.arrow.up") }
                        .disabled(editor.edit == nil)
                }
            }
        }
        .overlay {
            if editor.isOpening { ProgressView("Opening video…").padding().background(.regularMaterial) }
        }
        .onOpenURL { editor.open($0) }  // Finder "Open With" / `open -a Snip video.mp4`
        .dropDestination(for: URL.self) { urls, _ in
            guard urls.count == 1, let url = urls.first, url.isFileURL else { return false }
            editor.open(url)
            return true
        }
        .alert("Snip", isPresented: Binding(get: { editor.error != nil }, set: { if !$0 { editor.error = nil } })) {
            Button("OK") { editor.error = nil }
        } message: {
            Text(editor.error ?? "")
        }
    }

    private func transport(_ edit: Edit) -> some View {
        HStack(spacing: 12) {
            Button(action: editor.togglePlayback) {
                Image(systemName: editor.isPlaying ? "pause.fill" : "play.fill").frame(width: 16)
            }
            .accessibilityLabel(editor.isPlaying ? "Pause" : "Play")
            .keyboardShortcut(.space, modifiers: [])
            Text("\(time(editor.position)) / \(time(edit.resultDuration))")
                .monospacedDigit().foregroundStyle(.secondary)
            Spacer()
            Button("Split", systemImage: "scissors", action: editor.split)
            Button("Delete Clip", systemImage: "trash", action: editor.deleteSelected)
                .disabled(editor.selectedClip == nil || edit.clips.count < 2)
            Button("Undo", systemImage: "arrow.uturn.backward", action: editor.undo)
                .disabled(!editor.canUndo)
        }
        .glassButtons()
    }

    private var hints: some View {
        Text("Click the timeline to move the playhead · ⌘B splits there · click a clip, then Delete to remove it · ⌘Z undoes")
            .font(.caption).foregroundStyle(.secondary)
    }
}

/// The clips laid out end to end, sized by length. Click or drag to move the playhead;
/// the clip you let go on becomes selected.
private struct Timeline: View {
    let editor: Editor
    let edit: Edit

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let total = max(edit.resultDuration, 0.001)
            let starts = edit.clipStarts
            ZStack(alignment: .topLeading) {
                ForEach(Array(edit.clips.enumerated()), id: \.offset) { i, clip in
                    ClipBlock(clip: clip, frames: editor.frames, selected: editor.selectedClip == i)
                        .frame(width: max(CGFloat(edit.length(i) / total) * width, 2), height: 64)
                        .offset(x: CGFloat(starts[i] / total) * width)
                }
                Rectangle().fill(.white)
                    .frame(width: 2, height: 76)
                    .shadow(radius: 1)
                    .offset(x: CGFloat(editor.position / total) * width - 1, y: -6)
            }
            .frame(width: width, height: 64, alignment: .topLeading)  // full width so clicks land anywhere
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { editor.seek(seconds(at: $0.location.x, width: width, total: total)) }
                .onEnded { editor.selectedClip = edit.clipIndex(at: seconds(at: $0.location.x, width: width, total: total)) })
        }
        .frame(height: 64)
        .padding(.vertical, 6)
    }

    private func seconds(at x: CGFloat, width: CGFloat, total: Double) -> Double {
        min(max(Double(x / width), 0), 1) * total
    }
}

/// One clip: a filmstrip of the frames inside its range, outlined yellow when selected.
private struct ClipBlock: View {
    let clip: Range<Double>
    let frames: [(time: Double, image: CGImage)]
    let selected: Bool

    var body: some View {
        HStack(spacing: 0) {
            ForEach(frames.filter { clip.contains($0.time) }, id: \.time) { frame in
                Image(decorative: frame.image, scale: 1).resizable().scaledToFill()
                    .frame(width: 64, height: 64).clipped()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(Color.accentColor.opacity(0.4))
        .clipShape(.rect(cornerRadius: 5))
        .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(selected ? .yellow : .black.opacity(0.6), lineWidth: selected ? 3 : 1.5))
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

func time(_ seconds: Double) -> String {
    let tenths = Int(max(0, seconds) * 10)
    return String(format: "%d:%02d.%d", tenths / 600, tenths / 10 % 60, tenths % 10)
}

private extension View {
    /// macOS 26: a see-through window background; the player keeps its own solid black.
    @ViewBuilder
    func glassWindow() -> some View {
        if #available(macOS 26, *) { containerBackground(.ultraThinMaterial, for: .window) } else { self }
    }

    /// macOS 26: Liquid Glass buttons; earlier systems keep the default button style.
    @ViewBuilder
    func glassButtons() -> some View {
        if #available(macOS 26, *) { buttonStyle(.glass) } else { self }
    }
}

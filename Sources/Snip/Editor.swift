import AppKit
import AVFoundation
import Observation
import SnipCore

/// Owns the edit, undo history, preview player, and file dialogs for the editor window.
@MainActor @Observable
final class Editor {
    private(set) var edit: Edit?
    private(set) var frames: [(time: Double, image: CGImage)] = []
    var selectedClip: Int?
    let player = AVPlayer()
    private(set) var position = 0.0  // seconds in the edited video
    private(set) var isPlaying = false
    private(set) var isOpening = false
    private(set) var progress: Double?
    var error: String?
    private var history: [(edit: Edit, position: Double)] = []
    private var openID = 0
    private var previewTask: Task<Void, Never>?
    @ObservationIgnored private var timeObserver: Any?

    var canUndo: Bool { !history.isEmpty }

    init() {
        timeObserver = player.addPeriodicTimeObserver(
            forInterval: CMTime(value: 1, timescale: 30), queue: .main
        ) { [weak self] time in
            Task { @MainActor in self?.playerMoved(to: time.seconds) }
        }
    }

    // MARK: Opening

    func pickVideo() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.movie]
        if panel.runModal() == .OK, let url = panel.url { open(url) }
    }

    func open(_ url: URL) {
        openID += 1
        let id = openID  // if another video is opened meanwhile, this one's results are dropped
        isOpening = true
        Task {
            defer { if id == openID { isOpening = false } }
            do {
                let opened = try await openVideo(url)
                guard id == openID else { return }
                stop()
                history = []
                selectedClip = nil
                frames = []
                position = 0
                edit = opened
                refreshPreview()
                let loaded = await thumbnails(for: url, count: 60)
                if id == openID { frames = loaded }
            } catch {
                if id == openID { self.error = error.localizedDescription }
            }
        }
    }

    // MARK: Editing

    /// Splits the clip under the playhead (⌘B).
    func split() {
        guard var next = edit, let i = next.clipIndex(at: position), next.split(at: position) else { return }
        commit(next)
        selectedClip = i + 1  // the right-hand half, like iMovie
    }

    /// Deletes the selected clip (Delete key).
    func deleteSelected() {
        guard var next = edit, let i = selectedClip else { return }
        guard next.delete(i) else { error = "You can't delete the only clip."; return }
        let start = edit!.clipStarts[i]
        commit(next)
        selectedClip = nil
        seek(min(start, next.resultDuration))
    }

    func undo() {
        guard let previous = history.popLast() else { return }
        edit = previous.edit
        position = previous.position
        selectedClip = nil
        refreshPreview()
    }

    private func commit(_ next: Edit) {
        if let edit { history.append((edit, position)) }
        edit = next
        refreshPreview()
    }

    // MARK: Playback

    func togglePlayback() {
        guard let edit, player.currentItem != nil else { return }
        if isPlaying { stop(); return }
        if position >= edit.resultDuration - 0.05 { seek(0) }
        isPlaying = true
        player.play()
    }

    func seek(_ seconds: Double) {
        position = max(0, seconds)
        player.seek(to: CMTime(seconds: position, preferredTimescale: 60_000),
                    toleranceBefore: .zero, toleranceAfter: .zero)
    }

    private func stop() {
        isPlaying = false
        player.pause()
    }

    private func playerMoved(to seconds: Double) {
        guard isPlaying, seconds.isFinite, let edit else { return }
        position = seconds
        if seconds >= edit.resultDuration - 0.01 { stop() }
    }

    /// Rebuilds the preview from the current clips, keeping the playhead where it was.
    private func refreshPreview() {
        guard let edit else { return }
        previewTask?.cancel()
        player.pause()
        previewTask = Task {
            do {
                let composition = try await buildComposition(for: edit)
                try Task.checkCancellation()
                player.replaceCurrentItem(with: AVPlayerItem(asset: composition))
                seek(min(position, edit.resultDuration))
                if isPlaying { player.play() }  // read now, so Play/Pause pressed during the rebuild wins
            } catch {
                if !Task.isCancelled { self.error = error.localizedDescription }
            }
        }
    }

    // MARK: Export

    func export() {
        guard let edit, progress == nil else { return }
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.mpeg4Movie]
        panel.nameFieldStringValue = edit.video.deletingPathExtension().lastPathComponent + "-snip.mp4"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        if url.standardizedFileURL.resolvingSymlinksInPath() ==
            edit.video.standardizedFileURL.resolvingSymlinksInPath() {
            error = "Choose a different file name to keep the original video."
            return
        }

        progress = 0
        Task {
            defer { progress = nil }
            // Export to a temp file first so a failed export never clobbers an existing file.
            let temporary = url.deletingLastPathComponent().appendingPathComponent(".snip-\(UUID().uuidString).mp4")
            defer { try? FileManager.default.removeItem(at: temporary) }
            do {
                let session = try makeExporter(for: try await buildComposition(for: edit))
                if #available(macOS 15, *) {
                    let monitor = Task {
                        for await state in session.states(updateInterval: 0.1) {
                            if case .exporting(let value) = state { progress = value.fractionCompleted }
                        }
                    }
                    defer { monitor.cancel() }
                    try await session.export(to: temporary, as: .mp4)
                } else {
                    try await exportLegacy(session, to: temporary)
                }
                if FileManager.default.fileExists(atPath: url.path) {
                    _ = try FileManager.default.replaceItemAt(url, withItemAt: temporary)
                } else {
                    try FileManager.default.moveItem(at: temporary, to: url)
                }
                NSWorkspace.shared.activateFileViewerSelecting([url])
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    @available(macOS, introduced: 14, obsoleted: 15)
    private func exportLegacy(_ session: AVAssetExportSession, to url: URL) async throws {
        session.outputURL = url
        session.outputFileType = .mp4
        let monitor = Task {
            while !Task.isCancelled {
                progress = Double(session.progress)
                try? await Task.sleep(for: .milliseconds(100))
            }
        }
        defer { monitor.cancel() }
        await session.export()
        guard session.status == .completed else { throw session.error ?? MediaError.cannotExport }
    }
}

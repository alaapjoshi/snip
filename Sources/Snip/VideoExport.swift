import AVFoundation
import SnipCore

@MainActor
func exportVideo(
  _ edit: Edit,
  to url: URL,
  updateProgress: @escaping (Double) -> Void
) async throws {
  let session = try makeExporter(for: try await buildComposition(for: edit))
  if #available(macOS 15, *) {
    let monitor = Task {
      for await state in session.states(updateInterval: 0.1) {
        if case .exporting(let value) = state {
          updateProgress(value.fractionCompleted)
        }
      }
    }
    defer { monitor.cancel() }
    try await session.export(to: url, as: .mp4)
  } else {
    try await exportLegacy(session, to: url, updateProgress: updateProgress)
  }
}

@MainActor
@available(macOS, introduced: 14, obsoleted: 15)
private func exportLegacy(
  _ session: AVAssetExportSession,
  to url: URL,
  updateProgress: @escaping (Double) -> Void
) async throws {
  session.outputURL = url
  session.outputFileType = .mp4
  let monitor = Task {
    while !Task.isCancelled {
      updateProgress(Double(session.progress))
      try? await Task.sleep(for: .milliseconds(100))
    }
  }
  defer { monitor.cancel() }
  await session.export()
  guard session.status == .completed else { throw session.error ?? MediaError.cannotExport }
}

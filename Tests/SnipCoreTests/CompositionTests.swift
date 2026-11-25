import AVFoundation
import SnipCore
import XCTest

/// Builds a real rotated video with ffmpeg, cuts a middle part out, and exports it.
final class CompositionTests: XCTestCase {
    func testCutMiddleAndExport() async throws {
        let environment = ProcessInfo.processInfo.environment
        let ffmpeg = (environment["PATH"] ?? "").split(separator: ":")
            .map { URL(fileURLWithPath: String($0)).appendingPathComponent("ffmpeg") }
            .first { FileManager.default.isExecutableFile(atPath: $0.path) }
        guard let ffmpeg else { throw XCTSkip("ffmpeg is unavailable") }

        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let source = directory.appendingPathComponent("source.mp4")
        let rotated = directory.appendingPathComponent("rotated.mp4")
        try run(ffmpeg, ["-f", "lavfi", "-i", "testsrc2=size=642x358:rate=30", "-f", "lavfi", "-i", "sine=frequency=440",
                         "-t", "3", "-c:v", "libx264", "-c:a", "aac", source.path])
        try run(ffmpeg, ["-display_rotation", "90", "-i", source.path, "-c", "copy", rotated.path])

        var edit = try await openVideo(rotated)
        edit.split(at: 1)
        edit.split(at: 2)
        edit.delete(1)
        let composition = try await buildComposition(for: edit)
        let compositionDuration = try await composition.load(.duration).seconds
        XCTAssertEqual(compositionDuration, 2, accuracy: 0.05)

        let destination = directory.appendingPathComponent("edited.mp4")
        let session = try makeExporter(for: composition)
        if #available(macOS 15, *) {
            try await session.export(to: destination, as: .mp4)
        } else {
            try await exportLegacy(session, to: destination)
        }

        let exported = AVURLAsset(url: destination)
        let exportedDuration = try await exported.load(.duration).seconds
        XCTAssertEqual(exportedDuration, 2, accuracy: 0.1)
        let videos = try await exported.loadTracks(withMediaType: .video)
        let video = try XCTUnwrap(videos.first)
        let (size, transform) = try await video.load(.naturalSize, .preferredTransform)
        let display = CGRect(origin: .zero, size: size).applying(transform)
        XCTAssertEqual(display.width, 358, accuracy: 0.001)   // still upright
        XCTAssertEqual(display.height, 642, accuracy: 0.001)
        let audio = try await exported.loadTracks(withMediaType: .audio)
        XCTAssertEqual(audio.count, 1)
        let audioDuration = try await audio[0].load(.timeRange).duration.seconds
        XCTAssertEqual(audioDuration, 2, accuracy: 0.1)
    }

    private func run(_ executable: URL, _ arguments: [String]) throws {
        let process = Process()
        process.executableURL = executable
        process.arguments = ["-nostdin", "-loglevel", "error"] + arguments
        try process.run()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else {
            throw CocoaError(.executableLoad)
        }
    }

    @available(macOS, introduced: 14, obsoleted: 15)
    private func exportLegacy(_ session: AVAssetExportSession, to url: URL) async throws {
        session.outputURL = url
        session.outputFileType = .mp4
        await session.export()
        guard session.status == .completed else { throw session.error ?? MediaError.cannotExport }
    }
}

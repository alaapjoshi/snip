import AVFoundation

/// Media problems that can be shown directly in the editor.
public enum MediaError: LocalizedError {
    case noVideo, emptyClip, cannotExport

    public var errorDescription: String? {
        switch self {
        case .noVideo: return "The file has no playable video track."
        case .emptyClip: return "There's nothing left to play."
        case .cannotExport: return "Could not export this video to MP4."
        }
    }
}

public func openVideo(_ url: URL) async throws -> Edit {
    let asset = AVURLAsset(url: url)
    guard let video = try await asset.loadTracks(withMediaType: .video).first else {
        throw MediaError.noVideo
    }
    let duration = try await video.load(.timeRange).duration.seconds
    guard duration.isFinite, duration > 0 else { throw MediaError.noVideo }
    return Edit(video: url, duration: duration)
}

/// Lays the clips back to back (video + original audio). Used for both preview and export.
public func buildComposition(for edit: Edit) async throws -> AVMutableComposition {
    let source = AVURLAsset(url: edit.video)
    guard let video = try await source.loadTracks(withMediaType: .video).first else {
        throw MediaError.noVideo
    }
    let (videoRange, transform) = try await video.load(.timeRange, .preferredTransform)
    let audio = try await source.loadTracks(withMediaType: .audio).first
    let audioRange = try await audio?.load(.timeRange)

    let composition = AVMutableComposition()
    let videoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)!
    videoTrack.preferredTransform = transform  // keeps phone videos upright
    let audioTrack = audio == nil ? nil
        : composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)

    var cursor = CMTime.zero
    for clip in edit.clips {
        let start = videoRange.start + mediaTime(clip.lowerBound)
        let range = CMTimeRange(start: start, end: min(videoRange.end, videoRange.start + mediaTime(clip.upperBound)))
        guard range.duration > .zero else { continue }
        try videoTrack.insertTimeRange(range, of: video, at: cursor)
        if let audio, let audioTrack, let audioRange {
            let overlap = range.intersection(audioRange)
            if overlap.duration > .zero {
                let at = cursor + (overlap.start - range.start)
                // Fill any silence first so audio stays lined up with its video.
                if audioTrack.timeRange.end < at {
                    audioTrack.insertEmptyTimeRange(CMTimeRange(start: audioTrack.timeRange.end, end: at))
                }
                try audioTrack.insertTimeRange(overlap, of: audio, at: at)
            }
        }
        cursor = cursor + range.duration
    }
    guard cursor > .zero else { throw MediaError.emptyClip }
    return composition
}

public func makeExporter(for asset: AVAsset) throws -> AVAssetExportSession {
    guard let session = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetHighestQuality)
    else { throw MediaError.cannotExport }
    return session
}

/// Evenly spaced frames from the source video for the timeline filmstrip.
public func thumbnails(for url: URL, count: Int) async -> [(time: Double, image: CGImage)] {
    let asset = AVURLAsset(url: url)
    guard let duration = try? await asset.load(.duration).seconds, duration > 0 else { return [] }
    let generator = AVAssetImageGenerator(asset: asset)
    generator.appliesPreferredTrackTransform = true
    generator.maximumSize = CGSize(width: 160, height: 160)
    generator.requestedTimeToleranceBefore = CMTime(seconds: 0.5, preferredTimescale: 600)
    generator.requestedTimeToleranceAfter = CMTime(seconds: 0.5, preferredTimescale: 600)
    var frames: [(Double, CGImage)] = []
    for i in 0..<count {
        let t = duration * (Double(i) + 0.5) / Double(count)
        if let (image, _) = try? await generator.image(at: mediaTime(t)) { frames.append((t, image)) }
    }
    return frames
}

private func mediaTime(_ seconds: Double) -> CMTime {
    CMTime(seconds: seconds, preferredTimescale: 60_000)
}

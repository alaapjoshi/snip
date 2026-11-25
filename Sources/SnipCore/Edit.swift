import Foundation

/// One video cut into clips, iMovie-style. Each clip is a range of the original video (seconds);
/// playing the clips back to back gives the edited video. Splitting and deleting clips is the whole editor.
public struct Edit: Sendable, Equatable {
    public let video: URL
    public let duration: Double
    public private(set) var clips: [Range<Double>]

    /// Splits closer than this to a clip edge are ignored, so you can't make invisible slivers.
    public static let minClip = 0.1

    public init(video: URL, duration: Double) {
        self.video = video
        self.duration = duration
        self.clips = [0..<duration]
    }

    /// Length of the edited video.
    public var resultDuration: Double { clips.reduce(0) { $0 + $1.upperBound - $1.lowerBound } }

    /// Where each clip starts in the edited video.
    public var clipStarts: [Double] {
        var starts: [Double] = [], t = 0.0
        for c in clips { starts.append(t); t += c.upperBound - c.lowerBound }
        return starts
    }

    /// Index of the clip playing at edited-video time `t`.
    public func clipIndex(at t: Double) -> Int? {
        for (i, start) in clipStarts.enumerated() where t >= start && t < start + length(i) { return i }
        return clips.isEmpty ? nil : (t >= resultDuration ? clips.count - 1 : nil)
    }

    /// Splits the clip under edited-video time `t` into two. Returns false if `t` is too close to an edge.
    @discardableResult
    public mutating func split(at t: Double) -> Bool {
        guard let i = clipIndex(at: t) else { return false }
        let offset = t - clipStarts[i], clip = clips[i]
        guard offset >= Self.minClip, length(i) - offset >= Self.minClip else { return false }
        let cut = clip.lowerBound + offset
        clips.replaceSubrange(i...i, with: [clip.lowerBound..<cut, cut..<clip.upperBound])
        return true
    }

    /// Removes a clip. The last remaining clip can't be deleted.
    @discardableResult
    public mutating func delete(_ i: Int) -> Bool {
        guard clips.indices.contains(i), clips.count > 1 else { return false }
        clips.remove(at: i)
        return true
    }

    public func length(_ i: Int) -> Double { clips[i].upperBound - clips[i].lowerBound }
}

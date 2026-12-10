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
    var starts: [Double] = []
    var position = 0.0
    for clip in clips {
      starts.append(position)
      position += clip.upperBound - clip.lowerBound
    }
    return starts
  }

  /// Index of the clip playing at edited-video time `position`.
  public func clipIndex(at position: Double) -> Int? {
    for (index, start) in clipStarts.enumerated()
    where position >= start && position < start + length(index) { return index }
    return clips.isEmpty ? nil : (position >= resultDuration ? clips.count - 1 : nil)
  }

  /// Splits the clip at the edited-video position if the cut is far enough from either edge.
  @discardableResult
  public mutating func split(at position: Double) -> Bool {
    guard let index = clipIndex(at: position) else { return false }
    let offset = position - clipStarts[index]
    let clip = clips[index]
    guard offset >= Self.minClip, length(index) - offset >= Self.minClip else { return false }
    let cut = clip.lowerBound + offset
    clips.replaceSubrange(index...index, with: [clip.lowerBound..<cut, cut..<clip.upperBound])
    return true
  }

  /// Removes a clip. The last remaining clip can't be deleted.
  @discardableResult
  public mutating func delete(_ index: Int) -> Bool {
    guard clips.indices.contains(index), clips.count > 1 else { return false }
    clips.remove(at: index)
    return true
  }

  public func length(_ index: Int) -> Double { clips[index].upperBound - clips[index].lowerBound }
}

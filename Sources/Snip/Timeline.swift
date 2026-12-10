import SnipCore
import SwiftUI

/// The clips laid out end to end, sized by length. Click or drag to move the playhead;
/// the clip you let go on becomes selected.
struct Timeline: View {
  let editor: Editor
  let edit: Edit

  var body: some View {
    GeometryReader { geometry in
      let width = geometry.size.width
      let total = max(edit.resultDuration, 0.001)
      let starts = edit.clipStarts
      ZStack(alignment: .topLeading) {
        ForEach(Array(edit.clips.enumerated()), id: \.offset) { index, clip in
          ClipBlock(clip: clip, frames: editor.frames, selected: editor.selectedClip == index)
            .frame(
              width: max(CGFloat(edit.length(index) / total) * width, 2),
              height: EditorTheme.filmstripHeight
            )
            .offset(x: CGFloat(starts[index] / total) * width)
        }
        Rectangle().fill(.white)
          .frame(
            width: EditorTheme.playheadWidth,
            height: EditorTheme.filmstripHeight + 2 * EditorTheme.playheadInset
          )
          .shadow(radius: 1)
          .offset(
            x: CGFloat(editor.position / total) * width - EditorTheme.playheadWidth / 2,
            y: -EditorTheme.playheadInset)
      }
      .frame(width: width, height: EditorTheme.filmstripHeight, alignment: .topLeading)
      .contentShape(Rectangle())
      .gesture(
        DragGesture(minimumDistance: 0)
          .onChanged { editor.seek(seconds(at: $0.location.x, width: width, total: total)) }
          .onEnded { value in
            let position = seconds(at: value.location.x, width: width, total: total)
            editor.selectedClip = edit.clipIndex(at: position)
          })
    }
    .frame(height: EditorTheme.filmstripHeight)
    .padding(.vertical, EditorTheme.playheadInset)
  }

  private func seconds(at x: CGFloat, width: CGFloat, total: Double) -> Double {
    min(max(Double(x / width), 0), 1) * total
  }
}

/// One clip: a filmstrip of the frames inside its range, outlined in the accent color when selected.
private struct ClipBlock: View {
  let clip: Range<Double>
  let frames: [(time: Double, image: CGImage)]
  let selected: Bool

  var body: some View {
    HStack(spacing: 0) {
      ForEach(frames.filter { clip.contains($0.time) }, id: \.time) { frame in
        Image(decorative: frame.image, scale: 1).resizable().scaledToFill()
          .frame(width: EditorTheme.filmstripHeight, height: EditorTheme.filmstripHeight).clipped()
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .background(EditorTheme.accent.opacity(0.2))
    .clipShape(.rect(cornerRadius: EditorTheme.clipRadius))
    .overlay {
      RoundedRectangle(cornerRadius: EditorTheme.clipRadius)
        .strokeBorder(
          selected ? EditorTheme.accent : Color.primary.opacity(0.24), lineWidth: selected ? 3 : 1)
    }
  }
}

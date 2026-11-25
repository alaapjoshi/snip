# Snip — a lightweight video editor

**What:** A native Mac app for two jobs: cutting video clips and adding sounds. Nothing else.
**Who:** Me, for quick edits without opening iMovie.
**Stack:** Swift + SwiftUI + AVFoundation (Apple's built-in video engine), SwiftPM, no dependencies. Same setup as Beam.

## Features (iMovie-style)
- Open one video (drag in, File → Open, or Finder "Open With")
- Timeline of clips with filmstrip thumbnails; click/drag to move the playhead
- ⌘B splits the clip at the playhead; select a clip and press Delete to remove it; repeat as often as you like
- ⌘Z undo, Space play/pause; preview plays the edited result
- Export to MP4 at source resolution (keeps the original audio, in sync)

## Out of scope
Adding sounds/music, combining multiple videos, titles/text, transitions, filters/color, effects, keyframes, multiple video layers, projects saved to disk.

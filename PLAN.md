# Snip — a lightweight video editor

**What:** A native Mac app for two jobs: cutting video clips and adding sounds. Nothing else.
**Who:** Me, for quick edits without opening iMovie.
**Stack:** Swift + SwiftUI + AVFoundation (Apple's built-in video engine), SwiftPM, no dependencies. Same setup as Beam.

## Features
- Open one video (drag in or File → Open)
- Clip: drag start and end handles to trim it, previewed live
- Sounds: add audio files (mp3, m4a, wav, aiff), set each one's start time and volume, remove
- Original video audio: volume slider / mute
- Preview player with play/pause and scrubbing; added sounds play in the preview too
- Export to MP4 at the source resolution

## Milestones
1. Open + preview + trim + export
2. Sounds: add, position, volume; original audio volume/mute
3. Tests for the composition/timing math, Makefile, review

## Out of scope
Combining multiple videos, splitting, titles/text, transitions, filters/color, effects, keyframes, multiple video layers, projects saved to disk.

## Build approach
Codex builds it in its own git worktree from this plan; Claude reviews, tests, and merges.

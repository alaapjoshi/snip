# Snip — a lightweight video editor

**What:** A native Mac app for two jobs: cutting video clips and adding sounds. Nothing else.
**Who:** Me, for quick edits without opening iMovie.
**Stack:** Swift + SwiftUI + AVFoundation (Apple's built-in video engine), SwiftPM, no dependencies. Same setup as Beam.

## Features
- Import videos (drag in or File → Open); they line up in order on a simple timeline
- Clip: set a start and end for each video (trim), split a clip at the playhead, delete or reorder clips
- Sounds: drop in audio files (mp3, m4a, wav), slide them to a start time, set volume
- Original video audio: volume slider / mute
- Preview player with play/pause and scrubbing
- Export to MP4 (1080p, or the source resolution)

## Milestones
1. Import + preview + trim one clip + export
2. Multiple clips: order, split, delete
3. Sound tracks: position + volume, mute original audio
4. Tests for the timeline math, Makefile, Codex review

## Out of scope
Titles/text, transitions, filters/color, effects, keyframes, multiple video layers, projects saved to disk.

## Build approach
Codex builds it in its own git worktree from this plan; Claude reviews, tests, and merges.

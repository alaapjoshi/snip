# Snip

> A small native Mac app for cutting one video into clips, removing the parts you don't want, and exporting an MP4.

![Swift](https://img.shields.io/badge/Swift-5.10-FA7343?style=flat&logo=swift&logoColor=white) ![SwiftUI](https://img.shields.io/badge/SwiftUI-AVFoundation-0D96F6?style=flat&logo=swift&logoColor=white) ![License](https://img.shields.io/badge/license-MIT-blue?style=flat)

![Project cover](docs/images/cover.png)

## About

Snip is for quick trims when opening a full editor like iMovie is too much. It opens one video, lets you split it at the playhead and delete clips, and exports the result as an MP4. The editing model is a plain list of time ranges over the original file, and the same AVFoundation composition drives both the preview and the export, so what you see is what gets written.

## Features

- Opens a video by File, Open, drag and drop, or Finder's Open With.
- Shows a timeline with a filmstrip of thumbnails and a draggable playhead.
- Splits the clip at the playhead (Command-B) and deletes the selected clip, as many times as you like.
- Undoes edits (Command-Z) and plays the edited result in the preview (Space).
- Uses a translucent window and Liquid Glass buttons on macOS 26, with the player kept on solid black; older macOS versions get the standard look.
- Exports an MP4 and keeps the original audio in sync, including phone videos that need rotation.

## Gallery

<table>
  <tr>
    <td width="50%"><img src="docs/images/gallery-1.png" alt="Screenshot of the Snip editor with a video, transport controls and a timeline split into two clips" /><br /><sub>Real screenshot: a 12-second sample video split into two clips</sub></td>
    <td width="50%"><img src="docs/images/gallery-2.png" alt="List of Snip keyboard shortcuts" /><br /><sub>Menu shortcuts defined in the app</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/images/gallery-3.png" alt="Diagram: Edit model feeds buildComposition, which feeds both the preview and the export" /><br /><sub>One composition drives the preview and the export</sub></td>
    <td width="50%"><img src="docs/images/gallery-4.png" alt="Terminal output of swift test with four passing tests" /><br /><sub>swift test: edit logic plus a real cut-and-export run</sub></td>
  </tr>
</table>

## Tech Stack

| Layer | Technology |
|---|---|
| Language | Swift 5.10 (SwiftPM, no dependencies) |
| UI | SwiftUI with the Observation framework |
| Video | AVFoundation: `AVMutableComposition`, `AVPlayer`, `AVAssetExportSession`, `AVAssetImageGenerator` |
| Tools | SwiftPM, XCTest, `make`, ad-hoc `codesign` |

## Getting Started

### Prerequisites

- macOS 14 or newer (macOS 26 for the Liquid Glass look)
- Xcode Command Line Tools with Swift 5.10+ (`xcode-select --install`)

### Installation

~~~bash
git clone https://github.com/alaapjoshi/snip.git
cd snip
swift test
make run       # builds Snip.app and opens it
~~~

`make install` also copies the app to /Applications.

### Usage

Open a video, move the playhead, press Command-B to split, select a clip and press Delete to remove it, then press Command-E to export an MP4. You can also run `open -a Snip.app video.mp4`.

## Project Structure

~~~text
snip/
  Sources/Snip/       # app: window, menus, editor state, timeline and preview views
  Sources/SnipCore/   # Edit model (clip ranges) and AVFoundation composition/export
  Tests/              # unit tests for edit math and a cut-and-export run
  Resources/Info.plist
  Makefile            # app, install, run, test, lint, clean
  PLAN.md             # original scope and what was left out
~~~

## How It Works

~~~mermaid
flowchart LR
  Edit[Edit: clip ranges] --> Comp[buildComposition]
  Comp --> Player[AVPlayer preview]
  Comp --> Export[AVAssetExportSession to MP4]
~~~

An `Edit` holds the source URL and a list of time ranges. Splitting replaces one range with two, deleting removes one, and splits closer than 0.1 seconds to an edge are ignored. `buildComposition` lays the ranges back to back in an `AVMutableComposition`, copies the video track's rotation, and pads silence so audio stays lined up. The preview and the export both use that composition.

## Future Improvements

- Add a second audio track for sounds or music (listed as out of scope for now in `PLAN.md`).
- Save projects to disk so an edit can be reopened.
- Let the export use a smaller preset to shrink file size.

## Author

**Alaap Joshi** - Computer Science + Cognitive Science, Rutgers University-New Brunswick
[GitHub](https://github.com/alaapjoshi) | [LinkedIn](https://linkedin.com/in/alaapjoshi)

## License

MIT. See [LICENSE](LICENSE).

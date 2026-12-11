<p align="center"><img src="docs/images/banner.png" alt="Snip, a native macOS video trimmer"></p>

Snip is a native Mac app for anyone who needs to cut unwanted sections from a single video and export the result as an MP4.

![Swift](https://img.shields.io/badge/Swift-5.10-FA7343?style=flat&logo=swift&logoColor=white) ![SwiftUI](https://img.shields.io/badge/SwiftUI-AVFoundation-0D96F6?style=flat&logo=swift&logoColor=white) ![License](https://img.shields.io/badge/license-MIT-blue?style=flat)

## Highlights

- Scrub a filmstrip timeline, split at the playhead, delete selected clips, and undo edits.
- Preview and export use the same composition builder, which preserves the source video's orientation and aligns its first audio track with the retained clips.
- **4 XCTest cases** cover repeated cuts, edge cases, and MP4 export of a rotated video with audio.
- **0 external Swift package dependencies** for the app and editing core.

## Gallery

<table>
  <tr>
    <td width="50%"><img src="docs/images/gallery-1.png" alt="Screenshot of the Snip editor with a video, transport controls and a timeline split into two clips" /><br /><sub>Editor with two clips on the timeline</sub></td>
    <td width="50%"><img src="docs/images/gallery-2.png" alt="List of Snip keyboard shortcuts" /><br /><sub>Keyboard shortcuts for editing and export</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/images/gallery-3.png" alt="Diagram: Edit model feeds buildComposition, which feeds both the preview and the export" /><br /><sub>Composition flow from edit to preview and export</sub></td>
    <td width="50%"><img src="docs/images/gallery-4.png" alt="Terminal output of swift test with four passing tests" /><br /><sub>Existing test output graphic</sub></td>
  </tr>
</table>

## How it works

`SnipCore` stores each clip as a time range in the original file. `buildComposition` joins the retained ranges in order, copies the video track's orientation, and inserts silence where needed to keep the source audio aligned.

~~~mermaid
flowchart LR
  Edit[Clip ranges] --> Comp[buildComposition]
  Comp --> Player[AVPlayer preview]
  Comp --> Export[AVAssetExportSession to MP4]
~~~

## Run it

Build with an Xcode toolchain that includes the macOS 26 SDK. The app targets macOS 14 and later. The export test skips if `ffmpeg` is unavailable on `PATH`.

~~~bash
git clone https://github.com/alaapjoshi/snip.git
cd snip
swift test
make run
~~~

`make run` builds and opens `Snip.app`. Use `make install` to build and copy it to `/Applications`.

Open a video from the File menu, drag one into the window, or use Finder’s Open With. Move the playhead and press **Command-B** to split. Select a clip and press **Delete** to remove it. Press **Space** to preview and **Command-E** to export.

## Stack

| Area | Tools |
|---|---|
| App | Swift, SwiftUI, Observation, AppKit |
| Media | AVFoundation for composition, thumbnails, and export, with AVKit for playback |
| Build and tests | SwiftPM (tools version 5.10), XCTest, Make, ad-hoc code signing |

## Notes

- Each edit starts from one source video. Project saving, combining video files, and adding music are outside the current scope. See [PLAN.md](PLAN.md).
- Splits must leave at least 0.1 seconds on each side. The last remaining clip stays in the timeline.
- Liquid Glass controls are enabled on macOS 26. Earlier supported versions use the default controls.

## Author

**Alaap Joshi** · [GitHub](https://github.com/alaapjoshi) · [LinkedIn](https://linkedin.com/in/alaapjoshi)

## License

[MIT](LICENSE).

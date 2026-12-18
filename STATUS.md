## README cover check

Used the full local editor screenshot. Updated both PNGs with ImageMagick using the original title and copy. The HTML uses intrinsic image height and `object-fit:contain`. Chrome aborted during `node ~/.claude/polish-repo/render.mjs docs/images/src`, so browser rendering and pixel parity remain unverified.

Reviewed the local cover and gallery previews. A Python PNG header check verified both sizes and the README link on line 7. Hosted rendering was not tested. Repeat the file checks from this repository with

```sh
sed -n '7p' README.md | grep -F docs/images/cover.png
magick identify -format "%f %wx%h\n" docs/images/cover*.png
```


## Local review · 2026-12-18 · FAIL

Reviewed STATUS.md offline. 3 of 4 tests passed. testCutMiddleAndExport failed twice at CompositionTests.swift line 39 with AVFoundation -11800 (underlying -12122 on first run).

- FAIL `swift test --disable-sandbox --disable-automatic-resolution --manifest-cache local`
- FAIL Swift test rerun with `--skip-build --filter testCutMiddleAndExport`

Unverified — Cause of export failure and desktop UI.

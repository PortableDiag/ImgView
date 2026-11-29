# ImgView (Rust)

A lightweight, Picasa-style image viewer: one big image with a thumbnail strip
along the bottom, scroll-to-zoom, drag-to-pan, arrow-key navigation, and 90°
rotate. Built with `egui`/`eframe` and the `image` crate for broad format
support — PNG, JPEG, GIF, WebP, BMP, TIFF, ICO, PNM, TGA, QOI, DDS, HDR, OpenEXR
and farbfeld all decode, each verified against a real sample; see
[Formats](#formats) for the full picture.

Animated **GIF** and **WebP** play back at their real frame delays; all other
formats show as stills. (Rotating an animation is view-only — save-to-disk is
limited to single-frame images.)

Compiles to a **single native binary** — copy it to any Linux box (with the
usual GL/X11/Wayland libraries present) and run it. No runtime, no interpreter.

## Build & run

```bash
./run.sh                 # run (empty viewer if no arg)
./run.sh ~/Pictures      # open a folder
./run.sh photo.jpg       # open a file (loads its whole folder)

./build.sh               # -> ./imgview   (optimized single binary)

cargo test               # unit tests (source "$HOME/.cargo/env" first)
```

Build output defaults to the project's `target/` directory. `/media/veracrypt1`
has been ext4 since 2026-11-18; the old OS-disk target directory is no longer
needed. The scripts still honour an explicit `CARGO_TARGET_DIR` override.

## Install as a system image viewer ("Open With" everywhere)

```bash
./install.sh             # build + install app menu and "Open With" for images
./install.sh --default   # also make it the default image viewer
./install.sh --uninstall
```

The installer atomically replaces `~/.local/bin/imgview`, so the installed app
can run even when the project drive is unmounted. The titlebar shows
`filename - ImgView version` (or `ImgView version` when no file is selected).

## Controls

| Key / action        | Function                         |
|---------------------|----------------------------------|
| Right / Space       | Next image                       |
| Left                | Previous image                   |
| Mouse wheel         | Zoom in/out (at cursor); % shown in toolbar |
| Drag                | Pan                              |
| Double-click        | Toggle fit ↔ 100%                |
| R  /  ]             | Rotate right 90°                 |
| Shift+R  /  [       | Rotate left 90°                  |
| Ctrl+S              | Save rotation back to the file   |
| Ctrl+O              | Open a folder (starts in current image's folder) |
| Ctrl+C              | Copy the current filename (both clipboards) |
| Ctrl+Shift+C        | Copy the current file's full path (both clipboards) |
| F                   | Fit to window                    |
| 1                   | Actual size (100%)               |
| + / -               | GIF playback faster / slower     |
| 0                   | Reset playback speed to normal   |
| F11                 | Fullscreen                       |
| Esc                 | Exit fullscreen / quit           |

Every toolbar button carries a tooltip naming its shortcut, and the status text
is selectable so you can drag-select part of a path.

Animations keep only the current frame on the GPU, so even large multi-hundred-
frame GIFs play without exhausting video memory.

Each thumbnail is captioned with its filename, middle-truncated so the extension
stays visible; hover for the full name.

Drag & drop an image or folder onto the window to open it.

## Formats

Decoding is whatever the `image` crate provides with default features. Every row
below was measured against a real build: a correct sample of each format was fed
through `image::open` — the same call the viewer makes — under the exact
extension the viewer offers, rather than assumed from the crate's feature list.

| Format | Extensions | Status |
|---|---|---|
| PNG | `png` | ✅ verified |
| JPEG | `jpg` `jpeg` | ✅ verified |
| GIF (incl. animation) | `gif` | ✅ verified |
| WebP (incl. animation) | `webp` | ✅ verified |
| BMP | `bmp` | ✅ verified |
| TIFF | `tif` `tiff` | ✅ verified |
| PNM | `ppm` `pgm` `pbm` `pnm` | ✅ verified |
| TGA | `tga` | ✅ verified |
| ICO | `ico` | ✅ verified |
| QOI | `qoi` | ✅ verified |
| DDS | `dds` | ✅ verified |
| Radiance HDR | `hdr` | ✅ verified |
| OpenEXR | `exr` | ✅ verified |
| farbfeld | `ff` | ✅ verified |
| AVIF | — | ❌ not supported, not offered |

**AVIF does not work in this build**, and is no longer listed as openable. The
`image` crate ships its AVIF *encoder* (`ravif`) under default features but no
decoder. Decoding needs the `avif-native` feature, which links system `libdav1d`
and would end this project's "copy the single binary anywhere" property — so it
is deliberately not enabled.

**farbfeld is `.ff`, not `.farbfeld`.** The crate recognises only the short
extension; rename the file if yours uses the long one.

You can check any file against your own build without launching the GUI:

```bash
./imgview --probe FILE     # frames: 0  means this build cannot decode it
```

## Known limitations

- **Open Folder starts in the current image's folder only when `kdialog` is
  installed** (it is on KDE). Otherwise the system file-chooser portal is used,
  and KDE's portal (Plasma 5.27) ignores the start folder and opens at `$HOME`.
- **Images larger than the GPU's maximum texture size are downscaled for
  display.** The limit is whatever the driver reports (commonly 8192–32768 px per
  side). Only the on-screen copy is reduced — rotate-and-save still writes the
  full-resolution original — but zooming past that point shows a softened image,
  and "actual size" (`1`) means 1:1 with the displayed copy. The toolbar zoom %
  always measures against the file, so it shows the shortfall.
- **Saving a rotation re-encodes a JPEG** at quality 95. JPEG cannot be rotated
  losslessly here, so a photo loses a little each time it is saved; the status
  bar says so when it happens. Other formats are re-encoded losslessly.
- **Animated images hold every decoded frame in RAM** while displayed — capped at
  **1 GiB**. A 48-frame 800×800 GIF costs ~117 MiB, well inside it. Past the cap
  the animation is refused and the first frame is shown as a still, with the
  reason in the status bar, rather than playing a silently truncated clip. Set
  `IMGVIEW_ANIM_BUDGET_MB` to change the ceiling:

  ```bash
  IMGVIEW_ANIM_BUDGET_MB=256 ./imgview ~/Pictures
  ```
- **Saving a rotation is limited to single-frame images.** Rotating an animation
  is view-only.
- **Thumbnails are decoded at full resolution** before being scaled down, so a
  folder of 40-megapixel photos takes a while to fill the strip.

## Layout

```
src/main.rs   entire app: folder loading, background thumbnails,
              zoom/pan transform, rotate + save, toolbar, keyboard.
```

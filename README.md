<img src="assets/logo.png" width="128" alt="The logo: a white drop on a red folder">

# Blood File Manager

[See the site and try it in your browser](https://phcodesage.github.io/blood-file-manager/)

A small, fast file manager for macOS. It is written in [Blood](https://blood-lang.org) and dressed in the look of its site, typefaces included. Every kind of file has its own icon and colour, and apps show their own logo, so you can spot what you need at a glance.

![The window: a dark list where folders, images, videos, code and other kinds each have their own colour](docs/screenshot.png)

## What it does

- Browse folders. Click to select, click again to open. Apps open as apps.
- Make folders, rename, copy, cut, paste, move to the Trash and show in Finder.
- Shows every app with its own logo.
- Colours 15 kinds of item, including folders, images, video, audio, documents, spreadsheets, code and archives.
- Draws only the rows on screen, so a folder with 10,000 items opens like one with 20.

It never replaces an existing item. Trash goes through Finder so "Put Back" works, and nothing is deleted outright. Moving an item to another disk copies it first, then removes the original.

| Keys | Action |
|---|---|
| Up, Down | Select |
| Return | Rename |
| Cmd+O, Cmd+Down | Open |
| Cmd+Up | Go to the folder above |
| Cmd+C, Cmd+X, Cmd+V | Copy, cut, paste |
| Cmd+Backspace | Move to the Trash |
| Cmd+Shift+N | New folder |
| Cmd+Shift+H | Home |
| Cmd+Shift+. | Show or hide hidden files |

![A folder of apps, each with its own logo](docs/apps.png)

## Which Macs it runs on

Macs with Apple silicon, on macOS 14.4 or newer. Blood's own runtime needs a feature that arrived in macOS 14.4, so it can't go lower.

Intel is experimental. The build script makes an app for both, and it opens on GitHub's Intel test machine, but some letters are drawn with pieces missing there. That machine has a virtual graphics card, so a real Intel Mac may be fine. If you try it on one, please open an issue and say what you see.

Each change is sent to GitHub's test machines, to be built and opened on macOS 15 and 26 with Apple silicon and on macOS 15 with Intel. GitHub no longer offers macOS 14 machines, so 14.4 has not been tried on a real Mac.

## Compared with Finder

Median of five runs on an Apple M2 with 8 GB of memory, macOS 27.0.1, both apps in list view. Measured with version 0.3.0.

| Folder | Blood File Manager | Finder | Time saved |
|---|---|---|---|
| 20 items | 239 ms | 397 ms | 40% |
| 1,000 items | 217 ms | 419 ms | 48% |
| 10,000 items | 253 ms | 416 ms | 39% |

The time runs from asking for the folder until 99.9% of the new window matches its final picture. Blood File Manager starts from nothing each time, while Finder is already running. Finder's time includes its window animation.

With 10,000 items open, it had a memory footprint of 39 MB. Finder's was 209 MB, but Finder also runs the desktop and had other windows open, so the two aren't directly comparable.

This measures opening a folder in a new window, and nothing else. Finder does far more: search, previews, tags, iCloud, network drives and drag and drop. The raw numbers are in [`bench/results.txt`](bench/results.txt) and the timer is [`bench/timer.swift`](bench/timer.swift).

## Download

[Download the app](https://github.com/phcodesage/blood-file-manager/releases/latest/download/Blood-File-Manager.zip), unzip it and move it to Applications. It is for Macs with Apple silicon (M1 or newer) and macOS 14.4 or newer. There is no Intel download yet.

Apple hasn't checked this app, so macOS blocks it the first time you open it. If you trust it, open System Settings, then Privacy & Security, scroll down to the message about Blood File Manager and click Open Anyway.

## Build it

To build it you need macOS 15 or newer on Apple silicon, and the Xcode Command Line Tools. The finished app also opens on Intel, with the limits above. It is built inside a copy of the Blood repository, next to the `ui` library it uses.

```sh
curl -fsSL https://blood-lang.org/install.sh | sh
git clone --depth 1 https://github.com/anomalyco/blood ~/blood

git clone https://github.com/phcodesage/blood-file-manager
cd blood-file-manager
scripts/build-mac.sh
open "dist/Blood File Manager.app"
```

To run the tests after building: `cd ~/blood && ~/.blood/bin/blood test apps/fileman/`

The logo is `assets/logo.svg`. After changing it, run `swift scripts/make-icon.swift`.

It was built with Blood 0.0.28 and Blood commit `625d71bf`. Blood is pre-alpha, so newer versions may need small changes.

The first time you use Trash, macOS asks whether the app may control Finder. If you say no, items are moved into `~/.Trash` instead, without "Put Back".

## The code

| File | What it holds |
|---|---|
| `fileman/app.blood` | The window: state, messages, drawing and shortcuts |
| `fileman/theme.blood` | Blood's palette and typefaces, and the colour, icon and label of each kind |
| `fileman/list.blood` | Which rows are on screen |
| `fileman/ops.blood` | File actions: list, copy, move, rename, Trash, open |
| `fileman/core.blood` | Sorting, sizes, names and the path bar |
| `fileman/*_tests.blood` | Tests, which run on an in-memory disk |

## Known limits

- No drag and drop, multiple selection, search or previews.
- Copying a very large folder blocks the window until it finishes.

This is an independent project, not made by the Blood team. The look follows [blood-lang.org](https://blood-lang.org). The typefaces are OpenMono and Anton, under the SIL Open Font License: see `assets/fonts`.

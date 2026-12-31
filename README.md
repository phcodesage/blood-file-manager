# Files: a Mac file manager written in Blood

A small, fast file manager for macOS, written in [Blood](https://blood-lang.org) and dressed in its colours. Every kind of file has its own icon and colour, so you can spot what you need at a glance.

![The Files window: a dark list where folders, images, videos, code and other kinds each have their own colour](docs/screenshot.png)

## What it does

- Browse folders. Click to select, click again to open. Apps open as apps.
- Make folders, rename, copy, cut, paste, move to the Trash and show in Finder.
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

## Compared with Finder

Median of four runs on an Apple M2 with 8 GB of memory, macOS 27.0.1, both apps in list view.

| Folder | Files | Finder | Time saved |
|---|---|---|---|
| 20 items | 293 ms | 406 ms | 28% |
| 1,000 items | 307 ms | 412 ms | 26% |
| 10,000 items | 319 ms | 412 ms | 23% |

The time runs from asking for the folder until 99% of the new window matches its final picture. Files starts from nothing each time, while Finder is already running. Finder's time includes its window animation.

With 10,000 items open, Files has a memory footprint of 32 MB. Finder's was 221 MB, but Finder also runs the desktop and had other windows open, so the two aren't directly comparable.

This measures opening a folder in a new window, and nothing else. Finder does far more: search, previews, tags, iCloud, network drives and drag and drop. The raw numbers are in [`bench/results.txt`](bench/results.txt) and the timer is [`bench/timer.swift`](bench/timer.swift).

## Build it

You need macOS 15 or newer on Apple silicon, and the Xcode Command Line Tools. The app builds inside a copy of the Blood repository, next to the `ui` library it uses.

```sh
curl -fsSL https://blood-lang.org/install.sh | sh
export PATH="$HOME/.blood/bin:$PATH"

git clone --depth 1 https://github.com/anomalyco/blood ~/blood
git clone https://github.com/phcodesage/blood-file-manager
cp -R blood-file-manager/fileman ~/blood/apps/fileman

cd ~/blood
blood test apps/fileman/
blood build --release fileman.main -o ~/Desktop/Files
~/Desktop/Files
```

It was built with Blood 0.0.28 and Blood commit `625d71bf`. Blood is pre-alpha, so newer versions may need small changes.

The first time you use Trash, macOS asks whether the app may control Finder. If you say no, items are moved into `~/.Trash` instead, without "Put Back".

## The code

| File | What it holds |
|---|---|
| `fileman/app.blood` | The window: state, messages, drawing and shortcuts |
| `fileman/theme.blood` | Blood's palette, and the colour, icon and label of each kind |
| `fileman/list.blood` | Which rows are on screen |
| `fileman/ops.blood` | File actions: list, copy, move, rename, Trash, open |
| `fileman/core.blood` | Sorting, sizes, names and the path bar |
| `fileman/*_tests.blood` | Tests, which run on an in-memory disk |

## Known limits

- No drag and drop, multiple selection, search or previews.
- Copying a very large folder blocks the window until it finishes.

This is an independent project, not made by the Blood team.

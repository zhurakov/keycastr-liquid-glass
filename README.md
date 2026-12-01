# KeyCastr Liquid Glass

[KeyCastr](https://github.com/keycastr/keycastr) with native Liquid Glass on macOS 26 and later.

![Svelte visualizer with Liquid Glass](assets/keycastr-liquid-glass.gif)

The glass works in **Svelte** (shown above) and **Default**. Svelte is selected on first launch. On older macOS versions, both use their classic appearance.

In **Display → Svelte**, enable **Modifiers only** for a compact strip, or **Hide after inactivity** to fade the panel out between inputs. The hide delay is adjustable from 0.5 to 10 seconds. Held modifiers keep the panel visible. Both options are off by default.

Based on KeyCastr 0.11.1, with a separate app name, preferences, and bundle ID.

## Install

Download the ZIP from [Releases](https://github.com/zhurakov/keycastr-liquid-glass/releases) and move **KeyCastr Liquid Glass.app** to Applications.

- macOS 12 or later; Intel and Apple silicon. Glass requires macOS 26 or later.
- Allow the app in **System Settings → Privacy & Security → Input Monitoring**, then restart it.
- Drag the overlay to move it. **Control + Option + Command + K** toggles capturing.

The preview isn't notarized. If macOS blocks it, use **Privacy & Security → Open Anyway** if offered, or build from source.

Updates are manual: **Check For Updates** opens this fork's Releases page. The Homebrew cask installs the original KeyCastr.

## Build

Requires Xcode 26 or later with the macOS 26 SDK.

```sh
git clone --recurse-submodules https://github.com/zhurakov/keycastr-liquid-glass.git
cd keycastr-liquid-glass
./script/build_and_run.sh
```

To package a universal Release ZIP, run `./script/package_release.sh`. Output goes to `dist/`.

See [DEVELOPING.md](DEVELOPING.md) for tests, debugging, and known limitations. Older macOS versions and Intel hardware haven't been tested at runtime yet.

## Privacy

Pause capturing before entering anything you don't want on screen. macOS normally excludes secure password fields, but text typed into ordinary fields can appear in the overlay.

## Credits and license

All original credits and copyright notices are retained. KeyCastr has been freely available for the Mac since 2009.

- [sdeken](https://github.com/sdeken) wrote the original version.
- [akitchen](https://github.com/akitchen) provided ongoing development and maintenance.
- [elia](https://github.com/elia) created the `keycastr` organization and forked into it.
- [lqez](https://github.com/lqez) added a menu bar icon.
- [QuintB](https://github.com/QuintB) designed the updated application icon.
- Liquid Glass changes are maintained in [zhurakov/keycastr-liquid-glass](https://github.com/zhurakov/keycastr-liquid-glass).

Licensed under [BSD 3-Clause](LICENSE.md). Bundled dependencies retain their own licenses; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

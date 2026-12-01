# KeyCastr Liquid Glass

A fork of [KeyCastr](https://github.com/keycastr/keycastr) that brings native macOS Liquid Glass to your keystroke overlay. Useful for screencasts, live demos, tutorials, and presentations.

![Svelte Liquid Glass visualizer refracting a colorful background and displaying typed text](assets/keycastr-liquid-glass.gif)

*Svelte on macOS: dragging the overlay across a colorful background, then typing.*

## What's different

- **Native Liquid Glass on macOS 26 and later** in the Default and Svelte visualizers, using AppKit's `NSGlassEffectView`.
- Adaptive text colors, refined typography, and subtle modifier separators in Svelte.
- Svelte selected by default for new installations.
- The classic visual treatment remains available automatically on macOS 12–15. The Minimal visualizer retains its original appearance.
- Separate app name and bundle identifier, so the fork has its own preferences and permissions.
- Explicit Input Monitoring permission request on startup. Updates are downloaded manually from this fork's Releases page.

This is an independent community fork, based on KeyCastr 0.11.1. It is not an official KeyCastr release.

## Download and install

Download the ZIP from [Releases](https://github.com/zhurakov/keycastr-liquid-glass/releases), extract it, and drag **KeyCastr Liquid Glass.app** into Applications.

**Requirements:** macOS 12 or later; Apple silicon or Intel. Liquid Glass requires macOS 26 or later. Earlier systems use the classic appearance; that fallback has not yet been tested on an older Mac.

Preview builds are ad hoc signed and **not notarized by Apple**. macOS may block the downloaded app. If you trust the download, open it once, then use **System Settings → Privacy & Security → Open Anyway** if offered. You can also build from source below. Do not disable Gatekeeper globally.

The upstream Homebrew cask installs the original KeyCastr; use this fork's Releases page for the Liquid Glass build.

## First launch

1. Open KeyCastr Liquid Glass.
2. Allow **KeyCastr Liquid Glass** under **System Settings → Privacy & Security → Input Monitoring**, then quit and reopen the app if prompted. On macOS 12, this is under System Preferences → Security & Privacy → Privacy.
3. Select **Svelte** or **Default** in the app's preferences. Svelte shows modifier states and a compact keystroke panel; Default shows fading keystroke cards.
4. Drag the overlay to place it on screen. Toggle capturing with **Control + Option + Command + K**, or change the shortcut in preferences.

If input does not appear, confirm that permission belongs to this copy of the app. If necessary, remove its permission entry, add it again, and relaunch. Accessibility permission can also be used where required by macOS.

## Build from source

Requires **Xcode 26 or later**, including the macOS 26 SDK, and Xcode command line tools. The minimum deployment target is macOS 12.

```sh
git clone --recurse-submodules https://github.com/zhurakov/keycastr-liquid-glass.git
cd keycastr-liquid-glass
./script/build_and_run.sh
```

The script builds a Debug app, signs it locally, and launches it. No paid Apple Developer membership is required for this local build. Input Monitoring permission is still needed.

To build a universal Release ZIP without launching the app:

```sh
./script/package_release.sh
```

The archive and SHA-256 checksum are written to `dist/`. See [DEVELOPING.md](DEVELOPING.md) for debugging, testing, and release details.

## Preview status

The first preview was built and launched on macOS 27.3. The universal binary and
ad hoc signature were verified. Older macOS versions and Intel hardware have not
been tested at runtime. The inherited keystroke tests assume a US-English layout;
the full suite reports assertion failures with an active Russian layout. See
[DEVELOPING.md](DEVELOPING.md) for details.

## Privacy

The app needs access to input events to display keystrokes. Treat everything shown in the overlay as visible to your audience. Secure password fields are normally excluded by macOS Secure Event Input; text entered into ordinary fields can be shown. Pause capturing before entering sensitive information.

This fork does not use the upstream automatic update feed. **Check For Updates** opens this repository's Releases page in your browser.

## Credits and license

All original credits and copyright notices are retained. KeyCastr has been freely available for the Mac since 2009.

- [sdeken](https://github.com/sdeken) wrote the original version.
- [akitchen](https://github.com/akitchen) provided ongoing development and maintenance.
- [elia](https://github.com/elia) created the `keycastr` organization and forked into it.
- [lqez](https://github.com/lqez) added a menu bar icon.
- [QuintB](https://github.com/QuintB) designed the updated application icon.
- Liquid Glass changes are maintained in [zhurakov/keycastr-liquid-glass](https://github.com/zhurakov/keycastr-liquid-glass).

Licensed under [BSD 3-Clause](LICENSE.md). Bundled dependencies retain their own licenses; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

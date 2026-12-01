# Development

This is an Objective-C / AppKit Xcode project, forked from KeyCastr 0.11.1.
Use Xcode 26 or later with the macOS 26 SDK. The deployment target is macOS 12;
Liquid Glass code is guarded with availability checks for macOS 26.

## Setup and run

```sh
git submodule update --init --recursive
./script/build_and_run.sh
```

Open `keycastr/KeyCastr.xcodeproj` to work in Xcode. The app scheme is `KeyCastr`,
and its product is `KeyCastr Liquid Glass.app`. The run script disables developer
signing and applies a local ad hoc signature. It stops an existing instance first.

Available run modes:

```sh
./script/build_and_run.sh --debug
./script/build_and_run.sh --logs
./script/build_and_run.sh --telemetry
./script/build_and_run.sh --verify
```

The debugger mode launches LLDB; enter `run` to start the app. The verification
mode launches the app and checks that its process is running. Log modes stream
macOS unified logs; telemetry mode filters by the app's bundle identifier.

Input Monitoring or Accessibility permission must be granted to the built app.
Permissions for upstream KeyCastr do not apply to this fork's bundle identifier,
`io.github.keycastr.liquidglass`. Replacing or re-signing a build can require
macOS to ask for permission again.

## Tests

The `KCVisualizerTests` target covers keystroke conversion, preference
migration, visualizer settings, and mouse visualization. `SvelteVisualizerTests`
also checks auto-hide timing, input during fading, held modifiers, compact layout,
deactivation, and the preferences bindings. Run the shared `KeyCastrTests` scheme through Xcode's Test action, or:

```sh
xcodebuild -project keycastr/KeyCastr.xcodeproj -scheme KeyCastrTests \
  -derivedDataPath build/DerivedData -destination "platform=macOS" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO test
```

The inherited keystroke tests assume a US-English keyboard layout. With an active
Russian layout, the full suite currently reports 15 assertion failures (for
example, `Ф` instead of `A`). The visualizer, mouse, and migration test suites pass.
This is a known test-environment limitation; the complete suite is not green on
that layout.

UI checks should cover
Default and Svelte on light and dark backgrounds, fading, resizing, dragging,
modifier combinations, permissions, and the classic fallback on an older macOS.

## Preview releases

```sh
./script/package_release.sh
```

This builds Release for both `arm64` and `x86_64`, signs the app ad hoc, verifies
the signature, and packages it with its license notices. Outputs:

- `dist/KeyCastr-Liquid-Glass-macOS-universal.zip`
- `dist/SHA256SUMS.txt`

Preview archives are not Developer ID signed or notarized. Say so explicitly in
release notes. Do not describe them as notarized production builds. The fork's
**Check For Updates** action opens GitHub Releases; there is no automatic updater.

For a notarized release, use your own Developer ID Application certificate and
provisioning configuration, sign nested executable bundles from the inside out,
notarize with Apple's tools, staple the ticket, and validate the exported app.
The upstream signing team and provisioning profile are not used by this fork.

Keep generated builds, private signing material, and local agent configuration
out of Git. Preserve the upstream history and licenses when publishing changes.

# Changelog

## Unreleased

- Sync the cumulative touchpad patch from InputPlumber PR #787 through
  `66ec3b1`: detect mode and firmware automatically, preserve native
  absolute input, and isolate the relative fallback to avoid duplicate input.
- Select the fallback for SIPO firmware below v21 and BetterLife below v15,
  and warn users to update their touchpad firmware.
- Remove the driver enable/gain environment settings. Sensitivity belongs in
  Steam or the application handling input.
- Include the six consolidated regression tests in `touchpad_test.rs`.
- Run tests before release builds, refuse dirty or mismatched source
  checkouts, and reverse the patch on exit so added files do not break
  subsequent builds.

This source revision has local test/build validation but no hardware test or
new published binary. `v0.83.1-gos1` below remains the original release.

## v0.83.1-gos1 (2026-11-04)

First release.

### Added

- Patched InputPlumber 0.83.1 that reads the touchpad from the gamepad
  report. Touchpad movement and clicks work in Steam on units whose touchpad
  report stays frozen.
- `configure.sh`, with a udev rule and a resume service. It turns on
  controller vibration and keeps the touchpad in absolute mode.
- `deck-target.sh` with its service, which keeps InputPlumber on the `deck`
  virtual controller that Steam recognizes.
- A boot-time check that logs a warning when SteamOS ships an InputPlumber at
  least as new as the patched build.
- `install.sh` and `uninstall.sh`.
- `tools/touchpad-diag.py`, a raw HID touchpad diagnostic.

### Release binary

`inputplumber`, built with `inputplumber/build.sh v0.83.1`.

SHA-256: `cf4f2254b8b48acf0a3ecfabe0d41d4cc69841300bfa939b6ed960cbe6dc0787`

### Compatibility

Tested on a Legion Go S 83L3 with SteamOS 3.9.5, controller firmware 0.0.4.3
and SIPO touchpad firmware v12. Needs glibc 2.39 or newer.

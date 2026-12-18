# InputPlumber touchpad patch

`0001-legion-go-s-touchpad-from-gamepad-report.patch` contains the cumulative
changes from [InputPlumber PR #787](https://github.com/ShadowBlip/InputPlumber/pull/787)
through commit `66ec3b10124ea405f11dcf00a6251a1b831b1590`.
It applies to InputPlumber `v0.83.1`, base commit
`b2fb40900506d329925d5a3f1bca54adf85f1279`. Compatibility with other versions
is not assumed.

The published `v0.83.1-gos1` binary contains the original patch. The revised
source has local build and test validation, but no hardware verification or
new binary release. Build from this checkout to use it.

## What the patch changes

At startup, each input driver reads `os_mode` and the active
`touchpad/linux_mode` or `touchpad/windows_mode` from the configuration HID
interface belonging to the same USB device.

- Native absolute input stays on IF2. Release events retain the previous
  coordinates if the device reports `(0, 0)` when the finger lifts.
- Relative input uses the IF6 gamepad report. Signed deltas accumulate in a
  virtual position bounded to 0 through 400, starting at the center for each
  contact. Clicks also emit the simulated force needed by the `deck` target.
- Outdated firmware selects the relative fallback even when configured
  absolute: SIPO below v21 or BetterLife below v15. The warning asks users to
  update their firmware to the vendor's minimum version.
- Only the selected source advertises and emits touchpad events. If mode
  detection fails, or the absolute-mode firmware identity is unknown, the
  native path remains selected.

These changes span the driver and source files under
`src/drivers/legion_go_s/` and `src/input/source/hidraw/legion_go_s/`.
Regression tests live in `touchpad_test.rs` and cover source selection,
firmware boundaries, touch/release handling, relative motion and clicks.

The environment switches and driver gain setting from the original release
are removed. Set sensitivity in Steam or the application handling input.
Relative-to-absolute conversion has limited travel and cannot recover the
finger's true absolute position. Firmware updates are preferable to the
fallback. Restart InputPlumber after changing touchpad modes so detection
runs again.

## Build the binary

You need Docker and Git on an x86_64 Linux machine. The build does not need
Rust installed on the host. Run this from the repository root:

```bash
inputplumber/build.sh
```

The script clones InputPlumber `v0.83.1` into `build/`, checks that the source
checkout is clean and at the requested tag, then applies the patch. It builds
the Rust 1.92 container, runs the test suite, and compiles a release binary.
The patch is reversed on exit, including files it added, so repeat builds
start clean. A build failure also triggers cleanup. The script refuses to
discard local changes in the source checkout.

If the build is forcibly killed before cleanup, the patch may remain
applied. Inspect `git -C build/InputPlumber status --short` and its diff.
Only if those changes are entirely from the bundled patch, reverse it from
the repository root before retrying:

```bash
git -C build/InputPlumber apply --reverse --check ../../inputplumber/0001-legion-go-s-touchpad-from-gamepad-report.patch
git -C build/InputPlumber apply --reverse ../../inputplumber/0001-legion-go-s-touchpad-from-gamepad-report.patch
```

Check the result:

```bash
dist/inputplumber --version
sha256sum dist/inputplumber
```

The version remains `inputplumber 0.83.1`; it does not identify which patch
revision was built. Record the repository commit and binary checksum when
installing a source build. The original release's checksum in the
[changelog](../CHANGELOG.md) does not identify this revised build.

An optional tag argument selects a different InputPlumber release. It must
have its own clean `build/InputPlumber` checkout at that tag, and the patch
must apply. To preserve an existing checkout before trying another tag,
move it aside first, using a destination that does not already exist:

```bash
mv build/InputPlumber build/InputPlumber.previous
inputplumber/build.sh vX.Y.Z
```

Replace `vX.Y.Z` with the release tag you want to test. Only `v0.83.1` is
validated here. The container uses a Debian-based Rust image; the original
release required glibc 2.39 or newer. Check compatibility before installing
a newly built binary on a different distribution.

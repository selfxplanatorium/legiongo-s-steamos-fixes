# Legion Go S controller fixes for SteamOS

These fixes were developed on a Lenovo Legion Go S running SteamOS 3.9.5:
the gyro barely registered in Steam, rumble never worked, and the small
touchpad did nothing. This repository contains the fixes and documents the
causes found on that unit.

| Problem | Cause | What this repository does |
|---------|-------|---------------------------|
| Gyro moves less than 1 percent of what it should | InputPlumber 0.78.0, which ships with SteamOS 3.9.5, passes IMU values to Steam without scaling them | Runs InputPlumber 0.83.1, which scales them correctly |
| Steam ignores gyro, touchpad and rumble | Steam doesn't recognize the virtual controller that SteamOS selects (`deck-uhid`) | Switches InputPlumber to the `deck` virtual controller, which Steam does recognize |
| No rumble | The controller ships with vibration turned off. Only Lenovo's Windows app turns it on | Sends the enable command once each time the controller connects |
| Touchpad does nothing | Outdated touchpad firmware can repeat one fixed frame on the native input path | Selects native absolute input or a gamepad-report relative fallback according to mode and firmware |

## Status

The published `v0.83.1-gos1` binary was tested on one Legion Go S, model 83L3,
with SteamOS 3.9.5, controller firmware 0.0.4.3 and touchpad firmware SIPO v12.
On that unit:

- Touchpad movement and clicks work in Steam.
- The virtual controller reports about 1 g at rest, which is the correct gyro
  and accelerometer scale. Gyro aiming in a game hasn't been checked.
- Rumble works in games, including after waking from sleep.

The source patch now includes the changes from
[InputPlumber PR #787 through commit 66ec3b1](https://github.com/ShadowBlip/InputPlumber/pull/787/commits/66ec3b10124ea405f11dcf00a6251a1b831b1590):
automatic mode and firmware detection, separate absolute/relative handling,
and tests in `touchpad_test.rs`. This revision has local build and test
validation, but has not been tested on hardware or published as a new binary
release. Downloading `v0.83.1-gos1` still gives you the original patch; build
from this checkout to use the revised source.

Other models (83N6, 83Q2, 83Q3) use the same controller, but remain untested
here. The InputPlumber maintainer identifies SIPO firmware below v21 and
BetterLife firmware below v15 as incompatible with native absolute input.
The revised patch selects a fallback for those versions and asks users to
update their touchpad firmware. Before you install, run the diagnostic to
see what your unit reports:

```bash
sudo python3 -I tools/touchpad-diag.py 30
```

Touch, swipe and click the touchpad while it runs. The last line tells you
which case your touchpad is in.

## Install

You need root on the Legion Go S and a copy of this repository on it.

1. Download `inputplumber` from the [latest release](https://github.com/selfxplanatorium/legiongo-s-steamos-fixes/releases/latest)
   into `dist/`, or [build it yourself](inputplumber/README.md).
2. On the Legion Go S, run the installer from the repository root:

   ```bash
   sudo ./install.sh
   ```

The installer restarts InputPlumber, so the controller drops out for a few
seconds. The motors run for about two seconds when vibration turns on.

[Install, update and uninstall](docs/install.md) covers prerequisites,
verification and rollback in detail.

## Documentation

- [Install, update and uninstall](docs/install.md)
- [Troubleshooting](docs/troubleshooting.md)
- [How each problem was found](docs/findings.md)
- [Reference](docs/reference.md): installed files, settings, controller
  interfaces and the MCU command map
- [InputPlumber patch and build](inputplumber/README.md)
- [Changelog](CHANGELOG.md)

## Repository layout

```text
install.sh, uninstall.sh   install or remove everything
files/                     files installed under /etc
inputplumber/              the touchpad patch, a container build and its notes
tools/touchpad-diag.py     raw HID touchpad diagnostic
docs/                      documentation
```

## Upstream

The touchpad patch is being reviewed in
[ShadowBlip/InputPlumber#787](https://github.com/ShadowBlip/InputPlumber/pull/787).
Once a release with it
reaches SteamOS, you won't need the patched build, and the deck-target and
vibration fixes stay useful until SteamOS handles those as well. Related
upstream issue:
[ShadowBlip/InputPlumber#604](https://github.com/ShadowBlip/InputPlumber/issues/604).

## License

GPL-3.0, the same license as InputPlumber, which the patch modifies. See
[LICENSE](LICENSE).

# nosleep

Keep a Mac awake for a limited time. Run `make -C ~/.dotfiles nosleep` in Terminal and authenticate with sudo. Installation leaves the current sleep policy unchanged. Requires macOS with /usr/bin/ruby and /usr/local/bin in PATH.

```sh
nosleep 30m
nosleep 1h30m
nosleep until 21:30
nosleep status
nosleep off
nosleep on
```

A new duration replaces the old deadline. The clock form uses the next occurrence in the current local timezone. A deadline is stored as Unix time, so changing timezone does not shift it. Manual clock adjustments can affect the duration. Only `on` has no deadline. All changes require administrator authentication. Status does not.

The root LaunchDaemon checks every 30 seconds and at load. It restores the original sleep policy on expiry, after reboot or below 15% on battery, including for `on`. A delayed daemon can restore later. A sleeping machine skips interval checks until awake. If another program already disabled sleep, the tool refuses to take over. Avoid using other sleep controllers during a session. The helper and plist are installed as root-owned copies. Session state lives in /private/var/db/com.yuqianmian.nosleep.

This controls system sleep across power sources. Display sleep is separate. Lid behavior and USB sharing depend on hardware and macOS. Test on a ventilated surface. Before packing, run `nosleep off` and verify `SleepDisabled: 0`. If recovery fails and sleep was previously enabled, run `sudo pmset -a disablesleep 0` and check again.

Run `make -C ~/.dotfiles nosleep-test` for simulated checks without changing power settings. End any active session before reinstalling or running `make -C ~/.dotfiles nosleep-uninstall`.

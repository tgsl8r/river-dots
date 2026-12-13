# Checks on the target system (temporary)

## Install and bootstrap

- [ ] Record what the no-desktop install shipped (`pacman -Q power-profiles-daemon tuned tuned-ppd tuned-cachy`) and the install choices (filesystem, bootloader, encryption, kernel, Secure Boot) in `docs/install.md`.
- [ ] A GitHub SSH key is set up before `bootstrap.sh` (the nvim submodule URL is SSH).
- [ ] `rustup` installs without conflicting with a preinstalled `rust` package.
- [ ] `bootstrap.sh all` runs through cleanly, and a second run reports everything up to date.
- [ ] All packages in `cli.txt` and `wayland.txt` exist in the CachyOS/Arch repos under those names.
- [ ] `NetworkManager.service` and `bluetooth.service` are enabled and running (`scripts/services.sh`).

## Power

- [ ] CachyOS has TLP ≥ 1.11 and `tlp-pd` as a separate package.
- [ ] `power status`: `amd-pstate-epp`, charge limits 75/80, profile follows AC/battery.
- [ ] Setting the platform profile changes both handlers (`/sys/class/platform-profile/*/profile`), and TLP's EPP isn't overwritten afterwards.
- [ ] Fn+L/M/H doesn't leave TLP in a confusing state.
- [ ] Wi-Fi power save on `ath12k` doesn't cause drops (else `WIFI_PWR_ON_SAV=off`).
- [ ] `powertop` idle draw on battery (screen on, Wi-Fi up); record it in `power.md`.
- [ ] Overnight suspend on battery: drain about 0.4 %/h and hardware sleep near 100% (`/sys/power/suspend_stats/last_hw_sleep` vs. the suspend time), as measured on Fedora.

## Session start

- [ ] Logging in on tty1 starts sway; other TTYs give a shell.
- [ ] `journalctl --user -t sway -b` shows sway's log.
- [ ] `XDG_CURRENT_DESKTOP=sway`, `XDG_SESSION_TYPE=wayland` inside sway.
- [ ] `systemctl --user status sway-session.target`: mako, kanshi, swayidle, autotiling, cliphist@text, cliphist@image all running.
- [ ] `systemctl --user show-environment` has `WAYLAND_DISPLAY`, `SWAYSOCK` and `PATH` starting with `~/.local/bin`.
- [ ] Exiting sway (menu → Log Out) stops `sway-session.target` and its services.
- [ ] mako runs under `mako.service`, not as a second D-Bus-activated copy (`pgrep -a mako`).
- [ ] XWayland is off (`swaymsg -t get_tree | grep -c xwayland` is 0) and nothing needed breaks.

## Outputs, lid and idle

- [ ] `swaymsg -t get_outputs`: the AOC's description matches `AOC U34E2M *` in the kanshi config; fix the match if not.
- [ ] Docked: the desk profile applies (laptop left of the ultrawide, bottom edges aligned); adjust positions to the real desk. Decide the eDP-1 scale (1 or 1.25).
- [ ] Lid closed while docked: built-in screen off, no suspend.
- [ ] Lid closed on AC, undocked: screen off, no suspend.
- [ ] Lid closed on battery, undocked: locks, then suspends; resume shows the lock screen.
- [ ] Plugging/unplugging a display with the lid closed: kanshi may turn `eDP-1` back on; open/close the lid or `swaymsg reload` fixes it.
- [ ] Unplugging the dock with the lid closed on battery: suspends after about 30 s (logind hold-off).
- [ ] `logind` reads `/etc/systemd/logind.conf.d/60-lid.conf` (`busctl get-property org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager HandleLidSwitchExternalPower` → `ignore`).
- [ ] swayidle accepts the comment lines in `~/.config/swayidle/config` (`journalctl --user -u swayidle`); delete them if not.
- [ ] Idle: lock at 5 min, screens off at 5.5 min, suspend at 15 min on battery only.
- [ ] `idle-inhibit on/off` swaps `swayidle.service` and `idle-inhibit.service`; the menusys entry shows the right state.
- [ ] Suspend from `menusys` locks first and actually suspends.
- [ ] `lock`: the colours and `-ignore-empty-password` behave as expected.

## Keys and helpers

- [ ] Volume, mic mute and brightness keys work, also on the lock screen; the mute/mic-mute LEDs follow.
- [ ] `Shift`+brightness changes the keyboard backlight one level at a time.
- [ ] `XF86Tools` switches us ↔ gb; `XF86Launch1` toggles the touchpad. Confirm which F-keys send these.
- [ ] `Super+/` shows the drop-down terminal on first use (not hidden in the scratchpad).
- [ ] `Super+]`/`[` focus and move between the laptop screen and the ultrawide.
- [ ] Menus: `menunm` lists and connects Wi-Fi; `menubt` connects saved devices; `menuclip` has history (text and images); `menushot` saves to `~/Pictures/screenshots`.
- [ ] `notif info` shows correct battery, volume, network, Bluetooth and workspaces; a second press replaces the first.
- [ ] `notif show/clear` work with mako's history.
- [ ] Nerd Font icons in the menus render (fuzzel uses the monospace font).

## Theme

- [ ] `theme toggle` (or `Super+Shift+T`) switches foot, neovim, sway borders and background, fuzzel and mako together.
- [ ] mako parses its config with the include (`journalctl --user -u mako`), and `makoctl reload` picks up the new colours.
- [ ] mako and fuzzel look alike, and critical notifications get the red border.
- [ ] GTK follows `theme`: a GTK3 app (zathura's scrollbars, the file chooser) and Firefox switch light/dark; `gsettings get org.gnome.desktop.interface color-scheme` matches the mode.
- [ ] Cursor is Adwaita 24 everywhere (sway, GTK apps, qutebrowser).
- [ ] zathura picks up the colours through its relative include, and a running zathura switches on `theme toggle` (D-Bus `SourceConfig`); recolour mode (`i`) uses the theme colours.

## Portals and apps

- [ ] Screen sharing in Firefox (and in a video call) works through `xdg-desktop-portal-wlr`.
- [ ] File chooser dialogs open (`xdg-desktop-portal-gtk`).
- [ ] Default apps: `xdg-open` on a URL opens qutebrowser, an image opens imv, a video opens mpv (`xdg-mime query default image/png`, ...).
- [ ] Web pages render with proper sans/serif fonts and colour emoji (noto).
- [ ] `~/Downloads`, `~/Pictures` etc. exist (`~/.config/user-dirs.dirs`).
- [ ] zathura opens PDFs (mupdf plugin) and `xdg-open file.pdf` opens zathura; zathura works with its sandbox on (default `normal`), e.g. clicking links.
- [ ] qutebrowser and Firefox run natively on Wayland (qutebrowser needs `qt6-wayland`).
- [ ] qutebrowser: the start page loads; `theme toggle` recolours a running instance (`:config-source`), and whether `preferred_color_scheme` changes pages live or needs a restart.
- [ ] qutebrowser: `,pp` fills a login via qute-pass + fuzzel (needs a GPG key and `pass init` first); `,d` opens a download; `,m` plays a YouTube link in mpv; ad blocking uses adblock (`:adblock-update`, then `:version` shows the adblock library).

## Hardware

- [ ] Bluetooth (WCN785x) and the camera work.
- [ ] Internal microphones (ACP) work.
- [ ] Fingerprint reader: does `fprintd`/libfprint support Goodix `27c6:6594`?
- [ ] `fwupdmgr get-updates` for BIOS and other firmware.
- [ ] keyd: Caps Lock = Esc/Ctrl and the Copilot key = Right Meta, on the built-in and the Keychron keyboards.

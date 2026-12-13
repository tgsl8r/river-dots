# Install: from a blank disk to the desktop

Step by step for the ThinkPad: install a minimal CachyOS, clone these dotfiles as a bare repo into `$HOME`, run the bootstrap, log in to sway.

## 1. Requirements

- [ ] Copy to a USB stick (or other safe place) anything that isn't in git:
  - GPG key for pass: `gpg --export-secret-keys --armor <id> > gpg-secret.asc` (and `gpg --export-ownertrust > ownertrust.txt`)
  - the password store: `~/.password-store`
  - optionally the SSH key, or make a new one on the new install (step 4)
  - qutebrowser bookmarks/quickmarks, if any
- [ ] Note the Wi-Fi name and password.
- [ ] Update the BIOS first if Lenovo has a newer one (Lenovo Vantage/LVFS from the old system, or later with `fwupdmgr`).

## 2. Install CachyOS

Boot the CachyOS ISO and run the installer.

- **Desktop:** choose **No Desktop** (CLI only).
- **Kernel:** the default `linux-cachyos` is fine.
- **Filesystem, bootloader, encryption:** pick and record them below. If hibernation might be wanted later, think about swap space and Secure Boot now: kernel lockdown under Secure Boot normally blocks hibernation.
- **User:** create the user with sudo rights. Don't worry about the shell: bootstrap sets zsh.
- **Locale/timezone:** en_GB.UTF-8 and your timezone (bootstrap also sets the locale).

Reboot into the installed system and log in on the TTY.

## 3. Network

```sh
nmcli device wifi list
nmcli device wifi connect '<SSID>' --ask       # or: nmtui
ping -c3 archlinux.org
```

If NetworkManager isn't installed: `iwctl` → `station wlan0 connect '<SSID>'`, then install it in step 4 (bootstrap enables it).

## 4. Base tools and GitHub access

```sh
sudo pacman -Syu git openssh github-cli
```

The nvim submodule (and pushing later) uses SSH. Either copy the old key back from the USB stick:

```sh
mkdir -p ~/.ssh && chmod 700 ~/.ssh
cp /path/to/usb/id_ed25519* ~/.ssh/ && chmod 600 ~/.ssh/id_ed25519
```

or make a new key and upload it with the GitHub CLI (no copy-paste needed on a TTY; `gh auth login` shows a code to enter on another device):

```sh
ssh-keygen -t ed25519 -C "$USER@$(cat /etc/hostname)"
gh auth login                 # GitHub.com, SSH, skip uploading a key here
gh ssh-key add ~/.ssh/id_ed25519.pub --title "$(cat /etc/hostname) $(date +%F)"
ssh -T git@github.com
```

## 5. Clone the dotfiles into `$HOME`

```sh
cd ~
git clone --bare git@github.com:tgsl8r/river-dots.git ~/.dotfiles.git
alias dot='git --git-dir=$HOME/.dotfiles.git --work-tree=$HOME'
dot config status.showUntrackedFiles no
```

The checkout refuses to overwrite files the installer created (`.bashrc`, `.zshrc`, fish config, ...). Move those aside first, then check out:

```sh
mkdir -p ~/.dotfiles-backup
dot ls-tree -r --name-only HEAD | while read -r f; do
    if [ -e "$f" ] || [ -L "$f" ]; then
        mkdir -p ~/.dotfiles-backup/"$(dirname "$f")"
        mv "$f" ~/.dotfiles-backup/"$f"
    fi
done
dot checkout
dot status        # should be clean
```

Look through `~/.dotfiles-backup` later and delete it.

## 6. Bootstrap

```sh
~/.dotfiles/bootstrap.sh all
```

Run it as your user; it asks for the sudo password when needed. It stops at the first error: fix the cause and run it again (every step skips what is already done). Stages can be run on their own: `bootstrap.sh cli`, then `bootstrap.sh wayland`.

What it does, in order:

| Stage   | Steps                                                                                                                                                                                                     |
| ------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| cli     | remove conflicting power daemons; install `packages/cli.txt`; check out submodules (nvim); rustup stable; locale; zsh as login shell; keyd; logind lid settings; enable NetworkManager and Bluetooth; TLP |
| wayland | install `packages/wayland.txt`; monospace font; foot server and colour theme; sway session services; default apps; user folders and GTK cursor                                                            |

## 7. First login

Log out (`exit`) and log in again on **tty1**: the login shell is now zsh, and `~/.config/zsh/.zprofile` starts sway.

If sway doesn't start or exits straight away:

```sh
journalctl --user -t sway -b        # sway's own log
journalctl --user -b -p err         # session services
sway                                 # run by hand from a TTY to see errors directly
```

Other TTYs (Ctrl+Alt+F2...) always give a plain shell for fixing things.

## 8. After the first login

- [ ] `nvim`: let the plugins install on first start.
- [ ] `tmux`: TPM and the plugins install on first start
- [ ] GPG and pass:
  ```sh
  gpg --import /path/to/usb/gpg-secret.asc
  gpg --import-ownertrust /path/to/usb/ownertrust.txt
  # then restore ~/.password-store, or: pass init <gpg-id>
  ```
- [ ] qutebrowser: run `:adblock-update` once.
- [ ] `mise install` for the tools in `~/.config/mise/config.toml` (node, python, ...).
- [ ] `fwupdmgr refresh && fwupdmgr get-updates` (install `fwupd` first).
- [ ] Work through [target-checks.md](target-checks.md).

## Install record

Fill in during the install.

| Item                                                                                 | Choice |
| ------------------------------------------------------------------------------------ | ------ |
| CachyOS ISO version                                                                  |        |
| Kernel                                                                               |        |
| Filesystem / subvolumes                                                              |        |
| Bootloader                                                                           |        |
| Disk encryption                                                                      |        |
| Secure Boot                                                                          |        |
| Swap (zram, swap partition/file)                                                     |        |
| Shell set by the installer                                                           |        |
| Power daemon shipped (`pacman -Q power-profiles-daemon tuned tuned-ppd tuned-cachy`) |        |
| Anything that needed fixing during bootstrap                                         |        |

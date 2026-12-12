#!/usr/bin/env bash
# Power management: TLP + tlp-pd.
#
#   scripts/power.sh --remove-conflicts   run BEFORE packages/cli.txt is installed
#   scripts/power.sh                      run AFTER: config, services, checks
#
# The conflicting daemons must go first: pacman --noconfirm refuses to replace
# them when installing tlp.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

MIN_TLP=1.11
CONFLICTS=(power-profiles-daemon tuned-cachy-ppd tuned-ppd tuned-cachy tuned auto-cpufreq thermald)
CONFLICT_UNITS=(power-profiles-daemon.service tuned-ppd.service tuned.service auto-cpufreq.service thermald.service)
BAT=/sys/class/power_supply/BAT0

remove_conflicts() {
    local installed=() pkg unit
    for pkg in "${CONFLICTS[@]}"; do
        pacman -Qq "$pkg" &>/dev/null && installed+=("$pkg")
    done
    if [[ ${#installed[@]} -eq 0 ]]; then
        log "no conflicting power daemons installed"
        return 0
    fi
    for unit in "${CONFLICT_UNITS[@]}"; do
        if systemctl list-unit-files "$unit" &>/dev/null && systemctl is-enabled --quiet "$unit" 2>/dev/null; then
            log "disabling $unit"
            sudo systemctl disable --now "$unit"
        fi
    done
    log "removing conflicting packages: ${installed[*]}"
    sudo pacman -Rns --noconfirm "${installed[@]}" ||
        die "could not remove ${installed[*]}; another package may depend on them (check pacman -Qi)"
}

check_tlp_version() {
    local ver
    ver=$(pacman -Q tlp 2>/dev/null | awk '{print $2}') || true
    [[ -n $ver ]] || die "tlp is not installed (it is in packages/cli.txt)"
    pacman -Q tlp-pd &>/dev/null || die "tlp-pd is not installed (it is in packages/cli.txt)"
    if (($(vercmp "${ver%%-*}" "$MIN_TLP") < 0)); then
        die "tlp $ver is older than $MIN_TLP; system/etc/tlp.d uses the _PRF/_BAL/_SAV names"
    fi
    log "tlp $ver"
}

configure() {
    install_etc etc/tlp.d/10-t14s-gen6.conf || true

    local unit
    for unit in systemd-rfkill.service systemd-rfkill.socket; do
        if [[ $(systemctl is-enabled "$unit" 2>/dev/null) != masked ]]; then
            log "masking $unit (TLP handles radio state)"
            sudo systemctl mask --now "$unit"
        fi
    done
    for unit in tlp.service tlp-pd.service; do
        if ! systemctl is-enabled --quiet "$unit"; then
            log "enabling $unit"
            sudo systemctl enable --now "$unit"
        fi
    done

    # Apply now. This also returns to automatic AC/battery switching.
    log "applying TLP settings"
    local out
    out=$(sudo tlp start 2>&1) || die "tlp start failed: $out"
    [[ -n $out ]] && printf '%s\n' "$out"
    if grep -qiE 'warning|error' <<<"$out"; then
        die "tlp start reported problems (see above)"
    fi
}

verify() {
    local fail=0 expected actual

    actual=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_driver)
    [[ $actual == amd-pstate-epp ]] || {
        warn "scaling driver is $actual, expected amd-pstate-epp"
        fail=1
    }

    actual="$(cat "$BAT/charge_control_start_threshold")/$(cat "$BAT/charge_control_end_threshold")"
    [[ $actual == 75/80 ]] || {
        warn "charge thresholds are $actual, expected 75/80"
        fail=1
    }

    if [[ $(cat /sys/class/power_supply/AC/online) == 1 ]]; then expected=performance; else expected=power-saver; fi
    actual=$(tlpctl get 2>/dev/null || echo "?")
    [[ $actual == "$expected" ]] || {
        warn "TLP profile is $actual, expected $expected"
        fail=1
    }

    # Both platform-profile handlers should follow the profile TLP set.
    local h
    for h in /sys/class/platform-profile/*; do
        log "platform profile $(cat "$h/name"): $(cat "$h/profile")"
    done

    ((fail == 0)) || die "power checks failed; run 'power stat' for details"
    log "power management OK (profile $expected, charge 75/80)"
}

case ${1:-} in
--remove-conflicts) remove_conflicts ;;
"")
    remove_conflicts
    check_tlp_version
    configure
    verify
    ;;
*) die "usage: power.sh [--remove-conflicts]" ;;
esac

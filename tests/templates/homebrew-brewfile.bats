#!/usr/bin/env bats

bats_require_minimum_version 1.5.0

@test "[homebrew] Brewfile retains legacy formulae and removes migrated tools" {
    local brewfile="home/Brewfile"

    for formula in rbw tmux cmake git gpg vim zsh pinentry-mac bash colima docker docker-buildx docker-compose openjdk@21; do
        grep -Fq "brew \"${formula}\"" "${brewfile}"
    done
    ! grep -Fq 'brew "ghostty"' "${brewfile}"
    ! grep -Fq 'brew "ast-grep"' "${brewfile}"
    grep -Fq 'if OS.mac?' "${brewfile}"
    grep -Fq 'brew "pinentry-mac"' "${brewfile}"
    grep -Fq 'brew "openjdk@21"' "${brewfile}"
}

@test "[homebrew] Chasm is the first cask and is restricted to Apple Silicon macOS" {
    local brewfile="home/Brewfile"
    local first_cask
    first_cask="$(grep -m1 -E '^[[:space:]]*cask ' "${brewfile}")"

    [ "${first_cask}" = '  cask "raine/chasm/chasm"' ]
    grep -Fq 'tap "raine/chasm"' "${brewfile}"
    grep -Fq 'if OS.mac? && Hardware::CPU.arm?' "${brewfile}"
    grep -Fq 'if OS.mac?' "${brewfile}"
    grep -Fq 'cask "ghostty"' "${brewfile}"
}

@test "[homebrew] Brewfile uses ~/Applications only in chezmoi user mode" {
    grep -Fq 'if OS.mac? && ENV["CHEZMOI_MODE"] == "user"' home/Brewfile
    grep -Fq 'cask_args appdir: "#{ENV.fetch("HOME")}/Applications"' home/Brewfile
}

@test "[homebrew] bundle hook reruns when Brewfile changes and skips upgrades" {
    local hook="home/.chezmoiscripts/common/run_onchange_after_10-install-homebrew-bundle.sh.tmpl"

    grep -Fq 'include "Brewfile" | sha256sum' "${hook}"
    grep -Fq 'export CHEZMOI_MODE={{ .mode | quote }}' "${hook}"
    grep -Fq 'install_brew_bundle' "${hook}"
    grep -Fq 'joinPath .chezmoi.sourceDir "Brewfile"' "${hook}"
    grep -Fq 'Brewfile' home/.chezmoiignore
    [ ! -e home/.chezmoiscripts/macos/run_once_before_50-install-dependencies.sh.tmpl ]
    [ ! -e home/.chezmoiscripts/linux/run_once_before_50-install-dependencies.sh.tmpl ]
}

#!/usr/bin/env bash

# @file install/common/brew.sh
# @brief Shared Homebrew Brewfile installation helper.
# @description
#   Installs the dependencies declared in the repository Brewfile on macOS and
#   Linux without upgrading already-installed packages.

set -Eeuo pipefail

if [ "${DOTFILES_DEBUG:-}" ]; then
    set -x
fi

#
# @description Install missing Homebrew dependencies from a Brewfile.
# @arg $1 string Brewfile path.
#
function install_brew_bundle() {
    local brewfile="$1"

    if ! command -v brew &> /dev/null; then
        echo "error: Homebrew (brew) is not installed or not on PATH" >&2
        return 1
    fi

    brew bundle install --no-upgrade --file="${brewfile}"
}

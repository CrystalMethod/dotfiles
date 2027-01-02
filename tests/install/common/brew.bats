#!/usr/bin/env bats

# @file tests/install/common/brew.bats
# @brief Unit tests for install/common/brew.sh.

bats_require_minimum_version 1.5.0

readonly SCRIPT_PATH="./install/common/brew.sh"

function setup() {
    export BREW_CALLS_PATH="${BATS_TEST_TMPDIR}/brew_calls.txt"

    cat > "${BATS_TEST_TMPDIR}/brew" << 'BREW'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "${BREW_CALLS_PATH}"
BREW
    chmod +x "${BATS_TEST_TMPDIR}/brew"

    PATH="${BATS_TEST_TMPDIR}:${PATH}"
    export PATH

    source "${SCRIPT_PATH}"
}

@test "[common] install_brew_bundle uses brew bundle without upgrades" {
    run install_brew_bundle "${BATS_TEST_TMPDIR}/Brewfile"
    [ "${status}" -eq 0 ]
    [ "$(< "${BREW_CALLS_PATH}")" = "bundle install --no-upgrade --file=${BATS_TEST_TMPDIR}/Brewfile" ]
}

@test "[common] install_brew_bundle fails if Homebrew is unavailable" {
    local empty_path="${BATS_TEST_TMPDIR}/empty-path"
    mkdir -p "${empty_path}"
    PATH="${empty_path}:/usr/bin:/bin"
    export PATH

    run install_brew_bundle "${BATS_TEST_TMPDIR}/Brewfile"
    [ "${status}" -ne 0 ]
    [[ "${output}" == *"Homebrew (brew) is not installed or not on PATH"* ]]
    [ ! -e "${BREW_CALLS_PATH}" ]
}

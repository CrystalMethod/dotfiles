# `crystalmethod/dotfiles`

Cross-platform dotfiles managed with [chezmoi](https://www.chezmoi.io/). The
repository is the source of truth for shell configuration, tool version
pinning, and the bootstrap installer. `chezmoi apply` renders and installs the
target files into `$HOME`.

## Features

- **Cross-platform by default** — macOS (Apple Silicon and Intel), Linux, and
  WSL2 share the same chezmoi source while installing OS-specific packages.
- **Homebrew everywhere** — Homebrew installs system packages on macOS and
  Linux/WSL2, with an architecture-aware `brew shellenv` in the login profile.
- **mise-managed tools** — The mise config pins tool versions and
  auto-installs them after every `chezmoi apply`.

  ### Language runtimes

  ```toml
  # Language runtimes
  java = "temurin-25"
  http:jdtls = {
    version = "1.58.0"
    url = "https://download.eclipse.org/jdtls/milestones/1.58.0/jdt-language-server-1.58.0-202604151538.tar.gz"
    sha256 = "2a5bbe55ec91b4325392050dc422cead3220a2459b3766be35e1fff45b4a50d9"
  }
  node = "lts"
  ```
- **Encrypted secrets** — `age`-encrypted files (separate from the public
  source) for sensitive configuration. All `.age` files use the repo's
  post-quantum hybrid recipient (ML-KEM-768 + X25519, `age1pq...`, see
  `age` settings in `home/.chezmoi.yaml.tmpl`); decrypting identity:
  `~/.config/age/key-pq.txt`.
- **Bundled paid fonts** — commercial fonts (e.g. MonoLisa) ship as
  `age`-encrypted sources; chezmoi decrypts them straight into the platform
  font directory on every apply (macOS `~/Library/Fonts`, Linux/WSL2
  `~/.local/share/fonts`).

## Repository layout

| Path | Purpose |
| --- | --- |
| `home/` | Source tree (`.chezmoi.yaml.tmpl`, `dot_zprofile.tmpl`, `dot_zshrc.tmpl`, `dot_zshenv`, `dot_config/`) |
| `home/.chezmoiscripts/` | `run_once_*` / `run_after_*` scripts that install tools and dependencies per OS |
| `home/.chezmoitemplates/` | Cross-platform templates (e.g. the rbw config with `pinentry` selection) |
| `home/Library/Fonts/` | Age-encrypted macOS fonts → `~/Library/Fonts/` (ignored off macOS) |
| `home/private_dot_local/share/fonts/` | Age-encrypted Linux fonts → `~/.local/share/fonts/` (ignored on macOS) |
| `install/` | Reusable install scripts, shared per OS: `common/`, `macos/`, `ubuntu/` |
| `scripts/` | Project tooling, e.g. `run_unit_test.sh` |
| `tests/` | [Bats](https://bats-core.readthedocs.io/)-based unit tests for the install scripts and templates |
| `setup.sh` | One-shot bootstrap installer |
| `Makefile` | Dev tasks: `make test`, `make lint`, `make format` |

## Setup / install flow

There are two ways to install the dotfiles: the automated bootstrap
(`setup.sh`) or the manual chezmoi flow.

### Automated bootstrap (`setup.sh`)

`setup.sh` installs the system prerequisites first and then applies the
dotfiles with chezmoi:

1. **Detects the OS** (Darwin or Linux) and validates the run mode.
2. **Keeps sudo alive** — via the macOS Keychain on Darwin, via `sudo -v` on
   Linux. Skipped when running non-interactively (e.g. CI).
3. **Bootstraps Homebrew** — system-wide under `sudo` in privileged mode, or
   into `~/.homebrew` in user mode. Linux privileged mode installs its apt
   prerequisites and uses `/home/linuxbrew/.linuxbrew`.
4. **Runs chezmoi** — downloads the `chezmoi` binary, runs `chezmoi init` from
   this repository, then `chezmoi apply`.

Run modes:

- `privileged` (default): installs Homebrew system-wide with `sudo`
  (`/opt/homebrew` on Apple Silicon, `/usr/local` on Intel, or
  `/home/linuxbrew/.linuxbrew` on Linux). Linux mode installs `build-essential`,
  `procps`, `curl`, `file`, and `git` with apt first.
- `user`: installs Homebrew in user space (`~/.homebrew`) without `sudo`.
  On Linux, install `build-essential`, `procps`, `curl`, and `git` first.
  Custom-prefix installs may build formulae from source instead of using bottles.

```sh
# Interactive, privileged install
curl -fsSL https://raw.githubusercontent.com/crystalmethod/dotfiles/main/setup.sh | bash

# User-space install (no sudo)
curl -fsSL https://raw.githubusercontent.com/crystalmethod/dotfiles/main/setup.sh \
  | bash -s -- --mode user

# See what would happen without executing anything
curl -fsSL https://raw.githubusercontent.com/crystalmethod/dotfiles/main/setup.sh \
  | bash -s -- --dry-run
```

### Manual

```sh
# 1. Install chezmoi, e.g. via Homebrew
brew install chezmoi

# 2. Init from this repository and apply
chezmoi init https://github.com/crystalmethod/dotfiles
chezmoi apply
```

Every `chezmoi apply` re-runs the `run_after_*` scripts, which re-align
mise-managed tools with the pinned versions in the mise config.

### What the install scripts provide

The `run_*` chezmoi scripts reference the `install/` scripts shared across
platforms:

- `home/Brewfile` — source of truth for all Homebrew formulae and casks,
  including platform-specific entries. Its `run_onchange` hook runs
  `brew bundle install --no-upgrade` when the Brewfile changes, installing
  missing dependencies without routinely upgrading installed packages. The
  Brewfile installs Ghostty as a macOS cask and `raine/chasm/chasm` on Apple
  Silicon. User mode targets `~/Applications` for casks; privileged mode keeps
  Homebrew's default. mise pins ast-grep through its Aqua backend.
- `install/common/brew.sh` — `install_brew_bundle`: checks that Homebrew is
  available and installs the Brewfile dependencies.
- `install/common/mise.sh` — `ensure_mise_min_version` / `install_mise`:
  installs or updates the standalone `mise` binary and runs `mise install`.
- `install/macos/common/command_line_tool.sh` — triggers the Xcode Command
  Line Tools installer with a TTY guard.
- `install/common/fonts.sh` — refreshes the fontconfig cache for the bundled
  fonts on Linux/WSL2 (see "Bundled paid fonts" below).

### Bundled paid fonts

Homebrew and mise cannot install commercial fonts such as MonoLisa, so the
repository carries them as `age`-encrypted sources. Chezmoi decrypts a source
file when its name starts with `encrypted_`, so each font source uses
`encrypted_<name>.ttf.age` and maps to `<name>.ttf` in the platform font
directory on apply (no copying):

- **macOS** — `home/Library/Fonts/MonoLisa/encrypted_*.ttf.age` →
  `~/Library/Fonts/MonoLisa/*.ttf` (CoreText picks these up automatically).
- **Linux/WSL2** — `home/private_dot_local/share/fonts/MonoLisa/encrypted_*.ttf.age`
  → `~/.local/share/fonts/MonoLisa/*.ttf` (the fontconfig directory). A
  `run_after_30-install-fonts` hook runs `fc-cache -f` so fontconfig picks
  them up.
- **Windows (native)** — not yet supported; planned as a stub (WSL2 lateral
  access does not expose fonts to native Windows applications such as WezTerm).

OS-conditional rules in `home/.chezmoiignore` hide the cross-platform halves:
`Library/Fonts` off macOS, `.local/share/fonts` on macOS.

To add or update a bundled font, encrypt its `.ttf`/`.otf` files with the repo
recipient into **both** platform directories. Keep the `encrypted_` prefix;
without it chezmoi copies the ciphertext verbatim:

```sh
age -r <RECIPIENT> -o home/Library/Fonts/MonoLisa/encrypted_MonoLisa-Regular.ttf.age \
  MonoLisa-Regular.ttf
age -r <RECIPIENT> -o home/private_dot_local/share/fonts/MonoLisa/encrypted_MonoLisa-Regular.ttf.age \
  MonoLisa-Regular.ttf
```

Verify the mapping and decryption with `chezmoi target-path` (must end in
`.ttf`) and `chezmoi cat ~/Library/Fonts/MonoLisa/MonoLisa-Regular.ttf`.

## Platform support

| Platform | Homebrew location | Notable setup |
| --- | --- | --- |
| macOS (arm64) | `/opt/homebrew` | Rosetta installed on Apple Silicon; Xcode Command Line Tools |
| macOS (x86_64 / Intel) | `/usr/local` | Xcode Command Line Tools |
| Linux (Ubuntu/WSL2) | `~/.linuxbrew` or `/home/linuxbrew/.linuxbrew` | Shared brew packages |
| Windows (native) | — | Planned as a stub; WSL2 is already covered by the Linux scripts |

## Cross-platform behavior

### Homebrew on Linux/WSL2 (`.zprofile`)

The login profile template (`dot_zprofile.tmpl`) adds a Linux branch that
evaluates Homebrew's shell environment so brew-managed binaries (e.g. `eza`,
`fd`, `bat`) appear in the login-shell PATH on Linux/WSL2:

- Prefers `/home/linuxbrew/.linuxbrew/bin/brew` when present.
- Falls back to `~/.linuxbrew/bin/brew` (`${HOME}/.linuxbrew/bin/brew`).
- `stat` checks guard both paths so the scripts ignore a missing Homebrew.

### Cross-platform `rbw` pinentry

The shared `rbw` config template selects the GUI `pinentry` by default (macOS),
and on Linux/WSL2 picks the most appropriate TUI pinentry:

1. `pinentry-curses` (`/usr/bin/pinentry-curses`)
2. `pinentry-tty` (`/usr/bin/pinentry-tty`)

This keeps `rbw` unlock working in a terminal on Linux/WSL2, where the macOS
GUI `pinentry` default is not available.

### `mise` install failure propagation

`ensure_mise_min_version` now propagates failures from `install_mise`
(`install_mise || return 1`). A failed or interrupted mise install aborts the
setup instead of continuing with a missing or outdated mise.

### Xcode Command Line Tools TTY guard

The Xcode CLT installer blocks on user input when stdin is a TTY. In
non-interactive environments (CI, SSH, automated installs) it prints a note and
returns instead of hanging on the `read` prompt.

### Homebrew install in CI

`install_brew_packages` skipped the actual install in CI with a
no-op `brew info`. It now runs `brew install --force` for missing packages
unconditionally, installing brew packages both locally and in CI.

## Development

```sh
make test     # Run the Bats unit tests (targets macOS by default)
make lint     # Run shellcheck on the install/ and scripts/ sources
make format   # Check shell formatting with shfmt (diff only)
```

`textlint` checks Markdown prose via pre-commit
(`.pre-commit-config.yaml`).

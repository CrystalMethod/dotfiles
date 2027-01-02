# DOX — home/ (chezmoi dotfile source tree)

## Purpose

The `home/` directory is the chezmoi source tree: the target dotfiles,
their templates, and per-OS install scripts that chezmoi renders and applies
into `$HOME` on `chezmoi apply`.

## Ownership

- All dotfile/configuration source and templates live under `home/`.
- `home/.chezmoiscripts/` — `run_once_*` / `run_after_*` scripts executed by
  chezmoi during apply, grouped per OS (`common/`, `linux/`, `macos/`).
- `home/Brewfile` — Homebrew formulae and macOS casks; ignored as a target and
  consumed by the checksum-triggered bundle hook.
- `home/.chezmoitemplates/` — cross-platform templates (e.g. the rbw config).
- `home/dot_config/` — rendered app configs (`exact_shell`, `ghostty`, `git`, `mise`, `rbw`, `fnox`, `television`).
- No SSH-key sources in the tree: the GitHub SSH identity lives in the
  Bitwarden vault, and the Bitwarden SSH agent serves it (no private keys
  on hosts).
- `home/private_dot_local/share/fonts/` — age-encrypted Linux fonts
  (`encrypted_*.ttf.age`), decrypted to `~/.local/share/fonts/`.
- `home/Library/` — macOS app configs and bundled fonts (`Application
  Support/rbw`, `Fonts/MonoLisa/encrypted_*.ttf.age` → `~/Library/Fonts/`).

## Local Contracts

- Files under `home/` use chezmoi naming conventions (`.tmpl` for templates,
  `dot_`/`private_` prefixes, `.chezmoi*.tmpl` for source-level templates).
- Keep OS-specific logic in the per-OS `.chezmoiscripts/` subfolders, not in
  shared templates, unless the shared template branches on OS via Go templates.
- Never commit plaintext secrets. Sensitive files use age encryption
  (`*.age`). On CI (`--no-tty`), drop encrypted targets from chezmoi control
  because decryption needs a TTY. The repo's age identity/recipient is the
  post-quantum hybrid key in `home/.chezmoi.yaml.tmpl` (`~/.config/age/key-pq.txt`).
- Bundled fonts ship as age-encrypted sources per platform, each mapping
  directly to the platform font directory: macOS `home/Library/Fonts/`
  → `~/Library/Fonts/`, Linux `home/private_dot_local/share/fonts/` →
  `~/.local/share/fonts/`. Encrypted files need the `encrypted_` prefix
  (`encrypted_*.ttf.age`); without it chezmoi copies the ciphertext verbatim
  and macOS never registers the font. `home/.chezmoiignore` hides the
  irrelevant half per OS. The Linux `run_after_30-install-fonts` hook refreshes
  `fc-cache`.
- Declarative bootstrap and tool pinning live in `home/dot_config/mise/config.toml`.
- `dot_zshenv` pins `~/.local/share/mise/shims` to the front of `PATH` for
  every Zsh (deduplicated), so non-login `zsh -c` children such as tmux pane
  commands resolve current mise tool versions after `mise upgrade`;
  `mise activate` stays in `dot_zprofile.tmpl` for interactive login shells.
- Linux privileged setup installs Homebrew at `/home/linuxbrew/.linuxbrew`;
  user mode uses `~/.homebrew`.
- `home/Brewfile` declares Homebrew packages; the common
  `run_onchange_after` hook runs `brew bundle install --no-upgrade` when its
  contents change. The Brewfile must stay ignored as a home-directory target.
- Use the `raine/chasm/chasm` cask on Apple Silicon macOS and the Ghostty cask
  on macOS. User mode places macOS casks in `~/Applications`; privileged mode
  keeps Homebrew's default.
- Pin ast-grep through the `aqua:ast-grep/ast-grep` mise backend, not Homebrew.
- DOX docs are repo tooling, never applied to `$HOME`: `home/.chezmoiignore`
  ignores `**/AGENTS.md`.

## Work Guidance

- Verify template rendering before applying: `chezmoi execute-template`,
  `chezmoi cat`, or `chezmoi diff` (see root AGENTS.md / references).
- Pin each managed tool in `mise` config. For runtimes,
  runtime, documenting the tool in the README "Language runtimes" list.

## Verification

- Template tests: `bats -r tests/templates/` (also run by `make test`).
- Full suite: `TARGET_OS=macos ./scripts/run_unit_test.sh`.

## Child DOX Index

- `home/.chezmoiscripts/` — install-trigger scripts per OS (thin; covered here).
- `home/.chezmoitemplates/` — shared templates (thin; covered here).
- No child AGENTS.md files at this level; these folders are single-purpose
  collections, not independent work contracts.

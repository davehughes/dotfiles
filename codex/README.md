# Codex configuration

`codex/config.toml` is the shared base, linked to `~/.codex/config.toml`.
The link is writable because Codex saves preferences there; review changes
before committing. Home Manager activation creates `~/.codex/local.config.toml`
if absent, then leaves its contents alone. This local file is outside the repo
and is never copied into the Nix store.

The interactive zsh `codex` function selects the `local` profile by default.
Set `CODEX_PROFILE=work` to select `~/.codex/work.config.toml` instead, or pass
`codex --profile work` explicitly. `command codex` bypasses the wrapper.
Project `.codex/config.toml` settings still take precedence over profiles.

On the first switch, preserve an existing `~/.codex/config.toml` with
`home-manager switch -b before-codex-layering`. Review that backup and move any
machine-specific settings you want to keep into `~/.codex/local.config.toml`.
Open a new shell after switching to load the wrapper.

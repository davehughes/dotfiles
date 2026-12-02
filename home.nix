{
  config,
  lib,
  nixpkgs,
  signingKey,
  allowedSigningKeys,
  system,
  pkgs ? import <nixpkgs> {},
  # (builtins.fetchTarball {
  #   url = "https://github.com/NixOS/nixpkgs/archive/nixos-24.05.tar.gz";
  #   sha256 = "0bpw6x46mp0xqfdwbrhnjn6qlb4avglir993n3cdqg8zv4klgllw";
  # }),
  ...
}:

let
  inherit (import ./python.nix { inherit pkgs; inherit lib; }) dave-cli autoimport;
in
{
  nixpkgs.config = {
    allowUnfree = true;
  };
  nixpkgs.overlays = [ (import ./overlay.nix) ];

  # Pin `nixpkgs#` in nix shell/run to the input this host builds from
  nix.registry.nixpkgs.flake = nixpkgs;

  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "dave";
  home.homeDirectory = "/Users/dave";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "23.05"; # Please read the comment before changing.

  # Spotlight skips symlinked .app bundles; copy them instead. Defaults to this
  # from stateVersion 25.11.
  targets.darwin.linkApps.enable = false;
  targets.darwin.copyApps.enable = true;

  # Install packages in the environment.
  #
  # I've encountered [this issue](https://github.com/NixOS/nix/issues/3616),
  # which seems to be related to OSX upgrades removing PATH entries, and the
  # solution is given in this comment:
  # https://github.com/NixOS/nix/issues/3616#issuecomment-903869569
  home.packages = with pkgs; lib.concatLists (lib.attrValues {
    nixTools = [
      cachix
      nix-prefetch
      nixpkgs-fmt
    ];

    buildTools = [
      cmake
      # pkg-config rather than pkgconf: -sys crates shell out to `pkg-config` by
      # name, and pkgconf provides no such binary. The two collide in buildEnv
      # over share/aclocal/pkg.m4, so only one of them can be here.
      pkg-config
      openssl.dev
      bazelisk
      bazel-buildtools
      thrift
    ];

    # git itself comes from programs.git
    gitTools = [
      git-spice
      git-filter-repo
      gh
      tuicr
    ];

    shellUtils = [
      bash
      gnused
      fasd
      fd
      ripgrep
      jq
      yq
      tree
      ctags
      rlwrap
      atuin
      shellcheck
    ];

    networking = [
      curl
      wget
      rsync
      grpcurl
      mitmproxy
      wireshark
    ];

    secrets = [
      gnupg
      oath-toolkit
      pwgen
      secretive
    ];

    monitoring = [
      btop
      htop
      ncdu
    ];

    macDesktop = [
      karabiner-elements
      skhd
      terminal-notifier
      brotab
    ];

    macApps = [
      google-chrome
      slack
      signal-desktop
      zoom-us
      spotify
    ];

    data = [
      sqlite
      duckdb
      postgresql
      redis
      iredis
      libmaxminddb
    ];

    jvm = [
      jdk17
      # jdk24
      clojure
      leiningen
      sbt
      scala
      scalafmt
      coursier
      maven3
    ];

    python = [
      (python314.withPackages (p: with p; [
        # Pull in additional packages (e.g. CLI utils, custom packages from python.nix):
        ipython
      ]))
      uv
    ];

    lua = [
      lua5_1
      luarocks
      fennel-ls
      selene
    ];

    otherLangs = [
      rustc
      cargo
      nodejs
      go
      racket
    ];

    infra = [
      terraform
      awscli2
      colima
      s5cmd
      azure-storage-azcopy
      docker-compose
      oras
      regctl
      qemu
    ];

    docs = [
      pandoc
      # pdflatex
      texliveMedium
      glow
      graphviz
      mermaid-cli
      graph-easy
    ];

    ai = [
      opencode
      ollama
    ];

    media = [
      ffmpeg
      reaper
      dexed
      vcv-rack
      # lowfi
      # solvespace
    ];

    # browse options at https://www.nerdfonts.com/font-downloads
    fonts = [
      nerd-fonts.fantasque-sans-mono
      nerd-fonts.inconsolata
      nerd-fonts.intone-mono
      nerd-fonts.sauce-code-pro
    ];

    toys = [
      sl
      cowsay
    ];

    # GraalVM native images, unavailable on x86_64-darwin
    graalNative = builtins.filter (lib.meta.availableOn stdenv.hostPlatform) [
      babashka
      jet
    ];

    # out-of-band packages
    # cs launch org.virtuslab:bazel-bsp:4.0.2 -M org.jetbrains.bsp.bazel.install.Install
    # (older way: cs launch org.jetbrains.bsp:bazel-bsp:3.2.0 -M org.jetbrains.bsp.bazel.install.Install)
    # cargo install ck-search
  });

  # The initial bootstrap enables these features via NIX_CONFIG (see README).
  home.file.".config/nix/nix.conf".source = ./nix/nix.conf;
  home.file.".config/nixpkgs/config.nix".source = nixpkgs/config.nix;

  home.sessionVariables = {
    PAGER = "less";

    # Don't rename the terminal, it's likely a tmux window that I already named
    DISABLE_AUTO_TITLE = "true";
    VIRTUAL_ENV_DISABLE_PROMPT = "true";

    JAVA_HOME = "${pkgs.jdk17}";

    PI_CODING_AGENT_DIR = "$HOME/.config/pi/agent";

    # Keep Claude Code's output in the normal scrollback buffer rather than the
    # terminal's alternate screen, so the session stays scrollable afterwards.
    CLAUDE_CODE_DISABLE_ALTERNATE_SCREEN = "1";

    SSH_AUTH_SOCK = "/Users/dave/Library/Containers/com.maxgoedjen.Secretive.SecretAgent/Data/socket.ssh";

    PKG_CONFIG_PATH = "${config.home.profileDirectory}/lib/pkgconfig";
  };

  # NOTE: changes here require a session restart via e.g. rebooting or killing the WindowServer
  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.cargo/bin"
    "$HOME/.local/node_modules/.bin"
    "$HOME/.local/share/nvim/mason/bin"
  ];

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  programs.neovim = {
    enable = true;
    extraPackages = [ pkgs.jdk17 ];

    # vim-ai calls py3eval/:python3 directly and needs a pynvim provider.
    # The debugpy DAP adapter resolves python3 from PATH instead.
    withRuby = false;
    withPython3 = true;

    # The provider is configured by a g:python3_host_prog line that home-manager
    # puts in the init.lua it generates at ~/.config/nvim/init.lua. home.file
    # below already owns that path, so the generated file loses the overlap and
    # is dropped, leaving no provider at all. Sideloading passes that same
    # content to the wrapper as --cmd 'lua dofile(...)' instead: nothing is
    # written to ~/.config/nvim, so there is no overlap, and it runs before
    # init.lua -- hence before lazy.nvim sources vim-ai.
    sideloadInitLua = true;
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;

    # Helpers available to every .envrc (written to ~/.config/direnv/direnvrc).
    stdlib = ''
      # Export secrets from the macOS Keychain by name, so an .envrc names keys
      # rather than values and stays safe to commit. Store one first with:
      #   security add-generic-password -a "$USER" -s MY_TOKEN -w
      # (the bare -w prompts, keeping the value out of shell history)
      #
      # Usage in .envrc:  use_keychain ANTHROPIC_API_KEY DATABRICKS_TOKEN
      use_keychain() {
        local k v
        for k in "$@"; do
          if ! v="$(security find-generic-password -a "$USER" -s "$k" -w 2>/dev/null)"; then
            log_error "use_keychain: no Keychain item '$k' for account '$USER'"
            log_error "  add it with: security add-generic-password -a \"$USER\" -s $k -w"
            continue
          fi
          export "$k"="$v"
        done
      }
    '';
  };

  # NOTE: I've seen some weird interactions where tmux settings don't get applied until the tmux server is killed
  # If in doubt, kill all sessions and launch a new one with `tmux new-session`.
  programs.tmux = {
    enable = true;

    terminal = "tmux-256color";
    keyMode = "vi";
    escapeTime = 0;
    historyLimit = 50000;
    disableConfirmationPrompt = true;
    sensibleOnTop = false;

    tmuxp.enable = true;
    plugins = with pkgs; [
      # tmuxPlugins.yank
      tmuxPlugins.nord
      tmuxPlugins.resurrect
      # tmuxPlugins.power-theme
    ];

    extraConfig = ''
      # rebind prefix key
      # (use Karabiner-Elements to send the prefix when 'caps lock' is pressed)
      set -g prefix C-Space
      unbind C-b

      # split windows with mnemonic characters
      unbind %
      bind | split-window -h
      bind - split-window -v

      # hjkl shortcuts for next/previous pane/window
      bind j select-pane -t :.-
      bind k select-pane -t :.+
      bind h previous-window
      bind l next-window

      # n/m to move the current window left or right
      unbind n
      unbind m
      bind n swap-window -d -t -1
      bind m swap-window -d -t +1

      # C-hjkl pane resizing
      bind C-l resize-pane -R 10
      bind C-h resize-pane -L 10
      bind C-k resize-pane -U 10
      bind C-j resize-pane -D 10

      bind a setw synchronize-panes

      # reload tmux config
      bind R source ~/.config/tmux/tmux.conf

      set-window-option -g automatic-rename off
      set -s set-clipboard on
      set -as terminal-overrides ',xterm*:Smul=\E[4m'
      set -g xterm-keys on
      set-environment -g COLORTERM "truecolor"

      # get rid of annoying lag when pressing Esc in vims
      set -s escape-time 0

      # force tmux to forward extended keys (like Shift+Enter) unconditionally
      set -s extended-keys always
      set -as terminal-features 'xterm*:extkeys'

      # forward OSC 8 hyperlinks to the outer terminal. Without an Hls capability
      # in its terminfo entry, tmux assumes it can't render them and strips them.
      set -as terminal-features 'xterm*:hyperlinks'

      # in copy-mode, act on the OSC 8 hyperlink under the cursor: o opens it,
      # Y copies it. Works on markdown-style links where the URL is an attribute
      # on the cells rather than visible text, so hint/regex pickers can't see it.
      bind -T copy-mode-vi o if -F '#{copy_cursor_hyperlink}' 'run-shell -b "open -- #{q:copy_cursor_hyperlink}"' 'display-message "no hyperlink under cursor"'
      # set-buffer does not expand formats (it has no -F), so the copy has to go
      # through run-shell, which does. run-shell is also why o works directly.
      bind -T copy-mode-vi Y if -F '#{copy_cursor_hyperlink}' 'run-shell -b "tmux set-buffer -w -- #{q:copy_cursor_hyperlink}" ; display-message "copied hyperlink"' 'display-message "no hyperlink under cursor"'
    '';
  };

  # A recursive home.file over a whole config dir silently beats any module that
  # writes a single file underneath it -- the default here is "ignore", which
  # keeps the recursive link, drops the module's file, and only logs one line
  # mid-switch. That is how the nvim python3 provider went missing. Fail the
  # build instead. (Not "override": that flips the winner and would clobber
  # hand-written files with generated ones.)
  home.fileOverlapResolution = "error";

  home.file.".tmuxp" = { source = ./tmuxp; recursive = true; };
  home.file.".config/nvim" = { source = ./nvim; recursive = true; };

  # Codex saves preferences back to its base config, so keep the shared file
  # writable, like the Claude policy files below. Local overrides stay outside
  # this repo and the Nix store.
  home.file.".codex/config.toml".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/home-manager/codex/config.toml";

  home.activation.codexLocalProfile = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "${config.home.homeDirectory}/.codex"
    if [[ ! -e "${config.home.homeDirectory}/.codex/local.config.toml" ]]; then
      run touch "${config.home.homeDirectory}/.codex/local.config.toml"
    fi
  '';

  programs.zsh = {
    enable = true;
    dotDir = "${config.home.homeDirectory}/.config/zsh";

    shellAliases = {
      # Always load tmux in 256 color mode
      tmux="tmux -2";
      tmux-layout="tmux display-message -p '#{window_layout}'";

      hm = "home-manager";

      # fasd
      v  = "fasd -fe $EDITOR";
      vv = "fasd -fise $EDITOR";
      j  = "fasd_cd -d";
      jj = "fasd_cd -d -i";
      l  = "fasd -de ls";
      ll = "fasd -dise ls";

      "/" = "rg";
      "/ps" = "ps ax | rg";
      "/nix" = "nix search nixpkgs";

      ":e" = "$EDITOR";
      ":q" = "exit";
      ":/" = "nvim +'Telescope live_grep'";
      vim = "nvim"; # until I can learn...
      # gs = "git stack";
      bazel = "bazelisk";
      cc = "claude";
      gls = "git log --oneline --stat";
      glp = "git log --oneline --patch";

      pg-list = "dave pg-list";
      pg-edit = "$EDITOR ~/.pgpass";

      ss = "source $HOME/projects/localdev/rc";
    };

    initContent = ''
      # apply emacs keymap
      bindkey -e
      unsetopt correct_all
      unsetopt correct
      unsetopt nomatch
      setopt complete_aliases

      # set up fasd
      eval "$(fasd --init auto zsh-hook zsh-ccomp zsh-ccomp-install zsh-wcomp zshwcomp-install)"

      # initialize atuin shell integration
      eval "$(atuin init zsh)"

      # initialize workenv shell integration
      eval "$(we shell zsh)"

      fpath=(~/.config/zsh/functions "$fpath[@]")
      autoload -Uz \
        compinit \
        codex \
        edit-interactive \
        findenv mkenv \
        kill-spotify \
        path-append path-prepend path-edit path-ls \
        palette \
        pg-connect \
        snowsql-json \
        build-nix-osx-app-symlinks

      compinit

      zstyle ':completion:*:*:git:*' script ~/.zsh/git-completion.bash

      eval "$(gs shell completion zsh)"

      # load 'wt' worktree manager autocomplete
      source ~/.local/.venv/bin/activate
      eval "$(register-python-argcomplete wt)"
    '';

    # Written to ~/.config/zsh/.zshenv, so it applies to non-interactive shells
    # and scripts too -- not just interactive ones like initContent.
    envExtra = ''
      # Machine-local environment, deliberately NOT managed by Nix and NOT in
      # the (public) dotfiles repo. Edit it directly; no rebuild needed, picked
      # up by the next shell. Keep real secrets in the Keychain instead --
      # see `use_keychain` in programs.direnv.stdlib.
      [[ -f ''${HOME}/.config/zsh/local.zsh ]] && source ''${HOME}/.config/zsh/local.zsh

      # Long-lived parents (tmux server, terminal) cache __HM_SESS_VARS_SOURCED and
      # block the guarded source above. Re-apply from the stable profile path.
      if [[ -r ''${HOME}/.nix-profile/etc/profile.d/hm-session-vars.sh ]]; then
        unset __HM_SESS_VARS_SOURCED
        . ''${HOME}/.nix-profile/etc/profile.d/hm-session-vars.sh
      fi
      typeset -U path fpath manpath
    '';

    # TODO: peruse https://github.com/unixorn/awesome-zsh-plugins and add anything that looks useful
    plugins = [
      {
        name = "zsh-nix-shell";
        file = "nix-shell.plugin.zsh";
        src = pkgs.fetchFromGitHub {
          owner = "chisui";
          repo = "zsh-nix-shell";
          rev = "v0.7.0";
          sha256 = "149zh2rm59blr2q458a5irkfh82y3dwdich60s9670kl3cl5h2m1";
        };
      }
      {
        name = "zsh-syntax-highlighting";
        file = "zsh-syntax-highlighting.plugin.zsh";
        src = pkgs.fetchFromGitHub {
          owner = "zsh-users";
          repo = "zsh-syntax-highlighting";
          rev = "0.7.1";
          sha256 = "03r6hpb5fy4yaakqm3lbf4xcvd408r44jgpv4lnzl9asp4sb9qc0";
        };
      }
    ];
  };
  home.file.".zsh"                  = { source = zsh/dot-zsh; recursive = true; };
  home.file.".config/zsh/scripts"   = { source = zsh/scripts; recursive = true; };
  home.file.".config/zsh/themes"    = { source = zsh/themes; recursive = true; };
  home.file.".config/zsh/functions" = { source = zsh/functions; recursive = true; };

  programs.ghostty = {
    enable = true;
    # the source-built `ghostty` package is Linux-only
    package = pkgs.ghostty-bin;
    settings = {
      theme = "Soft Server";
      font-family = "SauceCodePro NF";
      font-size = 12;
      font-thicken = true;
      background-opacity = 0.9;
      macos-option-as-alt = true;
      quit-after-last-window-closed = true;
      macos-titlebar-style = "hidden";
      # square corners; also drops the border, shadow, and native tabs
      window-decoration = "none";
    };
  };

  # starship multi-shell theme builder
  programs.starship = {
    enable = true;
    # some interesting themes to crib from:
    # https://starship.rs/presets/tokyo-night.html
    # https://starship.rs/presets/pastel-powerline.html
    # some useful symbols:                
    settings = {
      add_newline = false;
      # format = "$all";
      format = "[»](fg:#d08770 bold) ";
      continuation_prompt = "։ ";
      right_format = ''
        [](fg:#d08770)
        $directory
        [](bg:#d08770 fg:#81a1c1)
        ($git_branch$git_commit)
        [](bg:#81a1c1 fg:#8fbcbb)
        $rust
        $java
        $python
        $golang
        $nodejs
        ($character)
        [](fg:#8fbcbb)
      '';

      directory = {
        style = "fg:#3b4252 bg:#d08770";
        format = "[›$path ]($style)";
        truncation_length = 3;
        truncation_symbol = "…/";
      };

      git_branch = {
        symbol = "";
        style = "fg:#3b4252 bg:#81a1c1";
        format = "[$symbol $branch]($style)";
      };

      git_commit = {
        style = "fg:#3b4252 bg:#81a1c1";
        only_detached = false;
        format = "[ \\($hash$tag\\) ]($style)";
      };

      python = {
        style = "fg:#3b4252 bg:#8fbcbb";
        format = "[py$version ]($style)";
      };

      java = {
        style = "fg:#3b4252 bg:#8fbcbb";
        format = "[$symbol$version ]($style)";
      };

      nodejs = {
        symbol = "";
        style = "fg:#3b4252 bg:#8fbcbb";
        format = "[$symbol($version) ]($style)";
      };

      rust = {
        style = "fg:#3b4252 bg:#8fbcbb";
        format = "[$symbol($version) ]($style)";
      };

      character = {
        success_symbol = "";
        error_symbol = "[◉](bold fg:#bf616a bg:#8fbcbb)";
        format = "$symbol";
      };
    };
  };

  home.sessionVariables.EDITOR = "nvim";

  programs.fzf = {
    enable = true;
  };

  # Configure programs; https://rycee.gitlab.io/home-manager/options.html to see options
  programs.git = {
    enable = true;
    settings = {
      user.email = "d@vidhughes.com";
      user.name = "David Hughes";
      init.defaultBranch = "main";
      rebase.autosquash = true;
      gpg.ssh.allowedSignersFile = "${config.xdg.configHome}/git/allowed_signers";
    };
    # A literal key, not a path: Secretive's agent (SSH_AUTH_SOCK) holds the private half.
    signing = {
      format = "ssh";
      key = if signingKey == null then null else "key::${signingKey}";
      signByDefault = signingKey != null;
    };
  };

  # Hand-rolled: signing.allowedSigners is missing from home-manager 26.05 (Intel)
  xdg.configFile."git/allowed_signers".text = lib.concatMapStrings
    (key: lib.concatMapStrings (email: ''${email} namespaces="git" ${key}'' + "\n")
      [ "d@vidhughes.com" "dave@critical.ai" ])
    allowedSigningKeys;

  # Language environment zsh hooks
  home.file.".irbrc".source = ./irbrc;

  home.file.".ipython/profile_default/startup/autoreload.ipy".text = ''
    %load_ext autoreload
    %autoreload 2
  '';

  home.file.".clojure/deps.edn".source = ./clojure-deps.edn;
  home.file.".lein/profiles.clj".source = ./lein-profiles.clj;

  # Claude Code policy. Out-of-store symlinks, deliberately: sessions edit these files
  # (with approval) as corrections land, so they must stay writable. The repo copy is
  # the file itself, not a snapshot of it -- edits are visible in git immediately and
  # take effect without a rebuild.
  home.file.".claude/CLAUDE.md".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/home-manager/claude/CLAUDE.md";
  home.file.".claude/project-notes".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/home-manager/claude/project-notes";
  home.file.".claude/tools.md".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/home-manager/claude/tools.md";

  home.file.".config/zsh/scripts/rust.zsh".text = ''
    # Rust and Cargo come from Nix; keep cargo-installed utilities available.
    path-append ''${HOME}/.cargo/bin
  '';

  home.file.".config/zsh/scripts/golang.zsh".text = ''
    # TODO: select default golang version/package set
  '';

  # Desktop automation
  # Whole directory, not just karabiner.json: Karabiner saves via temp file + rename, which would replace a file symlink
  home.file.".config/karabiner".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/home-manager/karabiner";

  home.file.".config/skhd/skhdrc".text = ''
    # NOTE: for this to work, the `dave` CLI tool needs to be on skhd's PATH. This can be configured in the .plist file
    # that configures how the skhd service operates, which should be in `~/Library/LaunchAgents/com.koekeishiya.skhd.plist`
    # (when installed via `skhd --install-service`)
    fn + cmd - h : dave odc-move-space left
    fn + cmd - j : dave odc-move-space down
    fn + cmd - k : dave odc-move-space up
    fn + cmd - l : dave odc-move-space right

    fn + alt + cmd - h : dave odc-move-window left --follow
    fn + alt + cmd - j : dave odc-move-window down --follow
    fn + alt + cmd - k : dave odc-move-window up --follow
    fn + alt + cmd - l : dave odc-move-window right --follow

    # ctrl + alt - j : dave odc-invert-space vertical
    # ctrl + alt - k : dave odc-invert-space vertical
    # ctrl + alt - h : dave odc-invert-space horizontal
    # ctrl + alt - l : dave odc-invert-space horizontal

    ctrl + alt - s : dave odc-set-space-layout stack
    ctrl + alt - b : dave odc-set-space-layout bsp
    ctrl + alt - f : dave odc-set-space-layout float

    # USB keyboard with [Ctrl][Cmd][Alt]
    ctrl + alt - h : dave odc-move-space left
    ctrl + alt - j : dave odc-move-space down
    ctrl + alt - k : dave odc-move-space up
    ctrl + alt - l : dave odc-move-space right

    ctrl + alt + cmd - h : dave odc-move-window left --follow
    ctrl + alt + cmd - j : dave odc-move-window down --follow
    ctrl + alt + cmd - k : dave odc-move-window up --follow
    ctrl + alt + cmd - l : dave odc-move-window right --follow

    alt - tab : skhd -k "cmd - tab"

    # Make basic browser actions work similarly across platforms
    ctrl - t [
      "Firefox" : skhd -k "cmd - t"
    ]
    ctrl - w [
      "Firefox" : skhd -k "cmd - w"
    ]
    ctrl - l [
      "Firefox" : skhd -k "cmd - l"
    ]

    # Experimental
    f7: dave odc-log 'f7'
  '';

  # GPG signing
  home.file.".gnupg/gpg.conf".text = ''
    use-agent
  '';

  home.file.".gnupg/gpg-agent.conf".text = ''
    default-cache-ttl 86400
    max-cache-ttl 86400
  '';

  home.file.".config/zsh/scripts/gpg.zsh".text = ''
    export GPG_TTY=''$(tty)
    gpgconf --launch gpg-agent
  '';

  home.file.".local.bazelrc".text = ''
    build --local_ram_resources=HOST_RAM*.5 --local_cpu_resources=HOST_CPUS-1
  '';
}

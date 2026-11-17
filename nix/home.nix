{ pkgs, pkgs-unstable, lib, ... }:

{
  home.username = "bard";
  home.homeDirectory = "/home/bard";
  home.stateVersion = "26.05";

  home.packages = (with pkgs; [
    gh
    lazygit
    jq
    ripgrep
    btop
    tmux
    zellij
    vim
    nano
    micro
    curl
    wget
    rsync
    unzip
    zip
    ffmpeg
    socat
    lsof
    dig
    terraform
    google-cloud-sdk
    stripe-cli
    android-tools
    awscli2
    python3Packages.huggingface-hub
  ]) ++ (with pkgs-unstable; [
    # stable (nixos-26.05) ships 6.13, whose session selector drops hyphenated session names;
    # fixed upstream in https://github.com/dustinkirkland/byobu/commit/188553682509e5f31dfab33109b95f8f9e7c7138
    byobu
    claude-code
    opencode
    # stable (nixos-26.05) ships 0.3.6, far behind upstream (0.5.x); fast-moving tool
    fresh-editor
  ]);

  programs.home-manager.enable = true;

  programs.bash = {
    enable = true;
    initExtra = builtins.readFile ./home/.bashrc;
    profileExtra = builtins.readFile ./home/.profile;
  };

  programs.mise = {
    enable = true;
    # stable (nixos-26.05) ships 2026.5.12; 2026.7.5 or later is required
    package = pkgs-unstable.mise;
    enableBashIntegration = true;
    globalConfig.tools = {
      node = [ "26" "24" "22" ];
      pnpm = "latest";
      rust = "latest";
    };
  };

  home.file.".config/git/ignore".source = ./home/.config/git/ignore;
  home.file.".config/pnpm/rc".source = ./home/.config/pnpm/rc;
  home.file.".local/share/bash-completion/completions/pnpm.bash".source = ./home/.local/share/bash-completion/completions/pnpm.bash;
  home.file.".local/bin" = {
    source = ./home/.local/bin;
    recursive = true;
  };
  home.file.".claude/CLAUDE.md".text =
    builtins.readFile ./home/.agents/AGENTS.md
    + "\n"
    + builtins.readFile ./home/.claude/CLAUDE.md;
  home.file.".claude/statusline.sh" = {
    source = ./home/.claude/statusline.sh;
    executable = true;
  };
  home.file.".claude/skills" = {
    source = ./home/.agents/skills;
    recursive = true;
  };
  home.file.".claude/skills/ask-questions".source = ./home/.claude/skills/ask-questions;
  home.file.".claude/skills/import-conversation".source = ./home/.claude/skills/import-conversation;
  home.file.".agents/skills".source = ./home/.agents/skills;
  home.file.".codex/AGENTS.md".source = ./home/.agents/AGENTS.md;
  home.file.".codex/rules".source = ./home/.codex/rules;
  home.activation.claudeSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run bash -c '
      mkdir -p ~/.claude
      [ -f ~/.claude/settings.json ] || echo "{}" > ~/.claude/settings.json
      ${pkgs.jq}/bin/jq -s ".[0] + .[1]" ~/.claude/settings.json ${./home/.claude/settings.json} > ~/.claude/settings.json.tmp
      mv ~/.claude/settings.json.tmp ~/.claude/settings.json
    '
  '';
}

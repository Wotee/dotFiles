{
  config,
  pkgs,
  ...
}: {
  programs = {
    atuin = {
      enable = true;
      enableBashIntegration = false;
      enableZshIntegration = true;
      flags = ["--disable-up-arrow"];
    };
    carapace = {
      enable = true;
      enableBashIntegration = false;
      enableZshIntegration = true;
      environment.CARAPACE_BRIDGES = "zsh,fish,bash,inshellisense";
    };
    starship = {
      enable = true;
      enableBashIntegration = false;
      enableZshIntegration = true;
    };
    zoxide = {
      enable = true;
      enableBashIntegration = false;
      enableZshIntegration = true;
    };
    zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting = {
        enable = true;
      };
      shellAliases = {
        ls = "eza -la";
        asr = "atuin scripts run";
        prs = "dotnet fsi --exec $HOME/prs.fsx --";
      };
      initContent = "
        # Nix profile to get paths right
        if [ -e \"$HOME/.nix-profile/etc/profile.d/nix.sh\" ]; then
          . \"$HOME/.nix-profile/etc/profile.d/nix.sh\"
        fi

        # Dotnet tools go after the Nix profile so Nix-packaged tools win when both exist.
        export PATH=$PATH:$HOME/.dotnet/tools

        # fnm
        export PATH=$HOME/.fnm:$PATH
        eval \"$(fnm env --use-on-cd)\"

        zstyle ':completion:*' format $'\\e[2;37mCompleting %d\\e[m'
";
    };
  };
}

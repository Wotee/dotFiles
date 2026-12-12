{
  config,
  pkgs,
  adoboards,
  azureCli,
  opencodePkg,
  treeSitterCli,
  lib,
  ...
}: let
  azureSkillsSrc = pkgs.fetchFromGitHub {
    owner = "microsoft";
    repo = "azure-skills";
    rev = "v1.2.40";
    hash = "sha256-1wFp3NUT58wE8DTzDVx5ty844S94ea45VUppgCoQXlw=";
  };
  combinedDotnet = with pkgs.dotnetCorePackages;
    combinePackages [
      sdk_10_0
      sdk_11_0
      aspnetcore_8_0
    ];

  databricksCli = pkgs.databricks-cli.overrideAttrs (_: {
    doCheck = false;
  });
in {
  home.stateVersion = "24.11";

  home.packages = [
    pkgs.git
    pkgs.neovim
    pkgs.zsh
    pkgs.unzip # Unzip for Mason LSPs and stuff
    pkgs.gcc # C compiler for nvim treesitter
    pkgs.fnm # Fast node manager to install nodejs and npm for neovim plugins
    pkgs.jq
    pkgs.curl
    pkgs.cacert
    pkgs.stow
    (azureCli.withExtensions [
      azureCli.extensions.azure-devops
      azureCli.extensions.application-insights
    ])
    pkgs.eza
    pkgs.fzf
    pkgs.lazygit
    pkgs.delta # Syntax-highlightning pager for git
    combinedDotnet
    pkgs.fsautocomplete
    pkgs.dotnet-outdated
    pkgs.azure-functions-core-tools
    pkgs.bicep
    pkgs.zip
    pkgs.bruno-cli
    pkgs.bitwarden-cli
    pkgs.atuin # Better history
    pkgs.sqlcmd # Enable dadbod
    pkgs.cargo
    pkgs.gh
    pkgs.carapace # Multishell completion library
    pkgs.jujutsu
    pkgs.asciinema
    pkgs.ripgrep
    pkgs.zoxide
    pkgs.obsidian
    pkgs.netcoredbg
    adoboards.packages.${pkgs.stdenv.hostPlatform.system}.default
    opencodePkg
    pkgs.starship
    pkgs.difftastic
    pkgs.nodejs_22
    pkgs.snyk
    pkgs.cloc
    pkgs.rtk
    pkgs.uv
    treeSitterCli
    databricksCli
    pkgs.xdg-utils # Needed for Totals repos visualisation
    pkgs.lazydocker
    pkgs.tuicr
    pkgs.leaf-markdown-viewer
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    stdlib = ''
          # Define a custom layout for git auto-syncing
      layout_git_sync() {
        # 1. Only run if we are in the root of the git repo
        if [ "$PWD" != "$(git rev-parse --show-toplevel 2>/dev/null)" ]; then
          return
        fi

        # 2. Get the current branch
        local branch=$(git branch --show-current)

        # 3. Only act on master or main
        if [[ "$branch" == "master" || "$branch" == "main" ]]; then

          # Perform a quiet fetch to check for updates
          # This doesn't move your files, it just updates the remote tracking
          git fetch --quiet origin "$branch"

          local local_hash=$(git rev-parse HEAD)
          local remote_hash=$(git rev-parse @{u} 2>/dev/null)

          # 4. Compare and Pull if necessary
          if [ "$local_hash" != "$remote_hash" ] && [ -n "$remote_hash" ]; then
            echo "🚀 direnv: Local $branch is behind. Pulling updates..."
            git pull --rebase --autostash
          else
            echo "✅ direnv: $branch is up to date."
          fi
        fi
      }
    '';
  };

  home.sessionVariables = {
    EDITOR = "nvim";
    DOTNET_ROOT = "${combinedDotnet}/share/dotnet";
    MANPAGER = "nvim +Man!";
    BROWSER = "wslview";
    SNYK_API = "https://app.eu.snyk.io/api";
    OPENCODE_EXPERIMENTAL_LSP_TOOL = "true";
    RTK_TELEMETRY_DISABLED = 1;
  };

  home.file.".local/share/opencode-azure-skills".source = "${azureSkillsSrc}/skills";

  home.activation = {
    # nodeInstall = lib.hm.dag.entryAfter ["installPackages"] ''
    #   ${pkgs.fnm}/bin/fnm use --install-if-missing 22
    # '';
    # For some reason this did not work when installed as nix pkg, so use the script way.
    # Avoid re-downloading it on every switch once the plugin is already present.
    credProviderInstall = lib.hm.dag.entryAfter ["installPackages"] ''
      credProviderDir="$HOME/.nuget/plugins/netcore/CredentialProvider.Microsoft"

      if [ -e "$credProviderDir/CredentialProvider.Microsoft.dll" ]; then
        verboseEcho "Azure Artifacts credential provider already installed."
      elif [[ -v DRY_RUN ]]; then
        verboseEcho "Would install Azure Artifacts credential provider."
      else
        export PATH="${pkgs.curl}/bin:${pkgs.gnutar}/bin:${pkgs.gzip}/bin:$PATH"
        export ARTIFACTS_CREDENTIAL_PROVIDER_NON_SC=true
        sh -c "$("${pkgs.curl}/bin/curl" -fsSL https://aka.ms/install-artifacts-credprovider.sh)"
      fi
    '';
  };

  programs.home-manager.enable = true;
}

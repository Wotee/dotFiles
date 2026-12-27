{
  description = "Home Manager configuration of wote";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable-small";
    # Temporary pin for azure-cli until unstable's fabric/invoke mismatch is fixed.
    nixpkgs-azure-cli.url = "github:nixos/nixpkgs/f20cd90e28fe0403873f473b29e42662cd86e8c4";
    adoboards = {
      url = "github:Wotee/adoboards-tui";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    opencode = {
      url = "github:anomalyco/opencode";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    tree-sitter = {
      url = "github:tree-sitter/tree-sitter";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{
    nixpkgs,
    nixpkgs-azure-cli,
    home-manager,
    adoboards,
    opencode,
    ...
  }: let
    username = "wote";
    homeDirectory = "/home/${username}";
    commonModules = [
      {
        home.username = username;
        home.homeDirectory = homeDirectory;
        home.packages = [
          # Mason manages Contextive; provide its native .NET dependency via Nix.
          (pkgs.writeShellScriptBin "contextive-language-server" ''
            export LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath [pkgs.icu]}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
            exec "''${XDG_DATA_HOME:-${homeDirectory}/.local/share}/nvim/mason/bin/Contextive.LanguageServer" "$@"
          '')
        ];
      }
      ./zsh.nix
      ./ranvier-fsharp.nix
    ];
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfree = true;
    };
    azureCli = nixpkgs-azure-cli.legacyPackages.${system}.azure-cli;
    opencodePkgBase = opencode.packages.${system}.default;
    opencodePkg =
      # Apply the dependency hash fix only to the affected upstream revision.
      if opencode.rev == "81e5d488bcc24575cf27c8fd5754b70f598ff27b"
      then opencodePkgBase.override {
        node_modules = opencodePkgBase.node_modules.overrideAttrs (_: {
          outputHash = "sha256-aNv4uOHLnM2rPewQmWltyFI0DFkZywmSKCxU+lrFYG0=";
        });
      }
      else opencodePkgBase;
    treeSitterCliBase = inputs.tree-sitter.packages.${system}.cli;
    treeSitterCli =
      # The Ruby heredoc error fixture fails at these revisions; keep all other tests.
      if builtins.elem inputs.tree-sitter.rev [
        "17a48392d4555e98eaf809947ff40d42349fbf31"
        "adb80c6dcc8ab3caaae6c3e91b87a582c4830796"
        "c027b123d086f67fcdc2f4cbfb311bf113710eb8"
      ]
      then treeSitterCliBase.overrideAttrs (old: {
        checkFlags = (old.checkFlags or []) ++ [
          "--skip=tests::corpus_test::test_corpus_for_ruby_language"
        ];
      })
      else treeSitterCliBase;
  in {
    homeConfigurations = {
      "${username}@Olkkari" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = {
          inherit azureCli opencodePkg treeSitterCli;
        };
        modules = commonModules ++ [ ./home.nix ];
      };
      "${username}" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = {
          inherit adoboards azureCli opencodePkg treeSitterCli;
        };
        modules = commonModules ++ [ ./work.nix ./browse.nix ];
      };
    };
  };
}

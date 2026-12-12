{pkgs, ...}: let
  dotnetSdk = pkgs.dotnetCorePackages.sdk_10_0;
  rfs = pkgs.buildDotnetGlobalTool {
    pname = "rfs";
    nugetName = "Ranvier.FSharp.Agent";
    version = "0.1.9";
    nugetHash = "sha256-KKmRJWq0ptWxRBcUMMRHo7jhiOMFQLZs+ceC9rcZpoU=";
    dotnet-sdk = dotnetSdk;
    dotnet-runtime = dotnetSdk;
    meta = {
      description = "Incremental F# semantic tools and MCP server for coding agents";
      homepage = "https://github.com/ranvier-org/ranvier-fsharp";
      license = pkgs.lib.licenses.mit;
      mainProgram = "rfs";
      platforms = pkgs.lib.platforms.unix;
    };
  };
  ranvierautocomplete = pkgs.buildDotnetGlobalTool {
    pname = "ranvierautocomplete";
    nugetName = "Ranvier.AutoComplete";
    version = "0.1.10";
    nugetHash = "sha256-ALdi/isZsJyyn/tolUTfAgvR+WkLuT+H/wqiZb8SoRw=";
    dotnet-sdk = dotnetSdk;
    dotnet-runtime = dotnetSdk;
    meta = {
      description = "Declaration-incremental F# language server";
      homepage = "https://github.com/ranvier-org/ranvier-fsharp";
      license = pkgs.lib.licenses.mit;
      mainProgram = "ranvierautocomplete";
      platforms = pkgs.lib.platforms.unix;
    };
  };
  fantomas = pkgs.buildDotnetGlobalTool {
    pname = "fantomas";
    version = "8.1.3";
    nugetHash = "sha256-qEbMjuW7wxJib1aenmWhRFvmYeeeKK8KgYmXK83trD8=";
    dotnet-sdk = dotnetSdk;
    dotnet-runtime = dotnetSdk;
    meta = pkgs.fantomas.meta;
  };
in {
  home.packages = [rfs ranvierautocomplete fantomas];
}

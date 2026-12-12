---
name: setup-rfs
description: Use when installing, configuring, updating, or troubleshooting rfs (Ranvier.FSharp.Agent) CLI or MCP server in an F# repository or developer environment.
license: MIT
---

Set up `rfs` (`Ranvier.FSharp.Agent`) in order. Verify each `Done when:` check before moving on.

## 1. Check `.NET 10` SDK
Run `dotnet --list-sdks`. `rfs` loads MSBuild in-process and requires a `10.0.*` SDK.
- **Done when:** at least one `10.0.x` SDK is listed.

## 2. Install through Home Manager
These dotfiles manage `rfs`, `ranvierautocomplete`, and Fantomas as pinned Nix packages in `home-manager/.config/home-manager/ranvier-fsharp.nix`, shared by both Home Manager profiles.
- Run the normal `home-manager switch` to install them. Do not install or update global .NET tools alongside the Nix packages.
- To upgrade, update the package versions and NuGet hashes in the Nix module, build and verify them, then switch.
- **Done when:** `~/.nix-profile/bin/rfs --version` outputs `rfs <version>`.

## 3. Configure OpenCode Integration
These dotfiles already configure a global `rfs` MCP server in `~/.config/opencode/opencode.jsonc` using `rfs mcp --no-always-load` and `protocol: legacy`. OpenCode discovers the `rfs` usage skill alongside this skill automatically.
- Do not add a duplicate server or a `.mcp.json` for OpenCode. Native V2 MCP entries belong under `mcp.servers`.
- Leave the working directory workspace-relative (the default), so each project/worktree gets its own daemon.
- **Done when:** `opencode mcp list` reports `rfs` connected and the `rfs` skill is available. Config changes reload live; `/reload` forces a full reload.

## 4. Warm and Verify
Run `dotnet restore` on fresh checkouts, then `rfs status` and `rfs check --fail-on-error` in the F# workspace.
- **Done when:** `rfs status` reports at least one loaded project, zero failed projects, and `rfs check` succeeds or returns structured compiler diagnostics.

## 5. Recovery
If projects failed to load, restore/build once and run `rfs status --reload`. Run `rfs daemon reap` to clean stale records; ask the user before `rfs daemon kill --all`.

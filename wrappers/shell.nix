# fish (with ./fish.nix config) + every tool on PATH with their fish integrations merged.
# Wrappable: `shell.wrap { tools.tmux.module = { ... }; tools.btop.package = ...; integrations.git = { ... }; }`
{ alnPkgs, inputs }:

{
  config,
  lib,
  pkgs,
  ...
}:

let
  nvimx = inputs.nvimx.makeNvimxWithModule pkgs.stdenv.hostPlatform.system {
    nvimx.treesitter.enableAllGrammars = true;
    nvimx.preset.nix.enable = true;
    nvimx.preset.shells.enable = true;
    plugins.coil.thumbnails.enable = true;
  };
in
{
  imports = [ ./fish.nix ];

  tools = lib.mkMerge [
    # mkDefault so `shell.wrap { tools.<name>.package = ...; }` replaces a tool without mkForce
    (lib.mapAttrs (_: p: { package = lib.mkDefault p; }) {
      inherit (alnPkgs)
        btop
        comma
        delta
        direnv
        eza
        fastfetch
        git
        lazygit
        starship
        television
        tmux
        ;
      inherit nvimx;
      # coil.nvim's standalone cli from nvimx's coil plugin
      coil = nvimx.config.plugins.coil.cli.package;
      inherit (pkgs)
        bat
        fd
        fzf
        ripgrep
        just
        nix-your-shell
        claude-code
        ;
    })

    {
      git.module =
        let
          delta = lib.getExe config.tools.delta.package;
        in
        {
          settings.core.pager = delta;
          settings.interactive.diffFilter = "${delta} --color-only";
        };
    }
  ];
}

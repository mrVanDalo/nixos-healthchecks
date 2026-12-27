{ inputs, ... }:
{
  imports = [ inputs.treefmt-nix.flakeModule ];

  perSystem = _: {
    treefmt = {
      # https://flake.parts/options/treefmt-nix < for all options
      projectRootFile = "flake.nix";
      programs.nixfmt.enable = true;
      programs.deno.enable = true;
      programs.rustfmt.enable = true;
    };
  };
}

{ pkgs, ... }:
let
  chiaki-ng-paced = pkgs.chiaki-ng.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [
      ./source-paced.patch
    ];
  });

  chiaki-ng = pkgs.symlinkJoin {
    name = "chiaki-ng";
    paths = [
      chiaki-ng-paced
    ];
    nativeBuildInputs = [
      pkgs.makeWrapper
    ];
    postBuild = ''
      wrapProgram $out/bin/chiaki \
        --set NVPRESENT_ENABLE_SMOOTH_MOTION 1 \
        --set CHIAKI_SOURCE_PACED 1
    '';
  };
in
{
  home.packages = [
    chiaki-ng
  ];
}

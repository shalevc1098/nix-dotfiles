{ hyprLib, pkgs, ... }:
{
  home.packages = with pkgs; [
    grimblast
    swappy
  ];

  home.file.".config/swappy/config".text = ''
    [Default]
    save_dir=$HOME/Pictures
  '';

  wayland.windowManager.hyprland.settings.bind = [
    (hyprLib.mkBindExec "SUPER + SHIFT + S" "pkill -x hyprpicker; pkill -x slurp; pkill -x grim; grimblast --freeze copy area") # Region (freeze + copy)
    (hyprLib.mkBindExec "SUPER + SHIFT + CTRL + S" "pkill -x hyprpicker; pkill -x slurp; pkill -x grim; grimblast --freeze save area - | swappy -f -") # Region (editor)
    (hyprLib.mkBindExec "ALT + Print" "grimblast copy window") # Window screenshot
    (hyprLib.mkBindExecFlags "Print" "grimblast copy output" { locked = true; }) # Fullscreen (was bindl)
  ];
}

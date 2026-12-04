{
  hyprLib,
  inputs,
  ...
}:
{
  imports = [
    inputs.noctalia.homeModules.default
  ];

  programs.noctalia = {
    enable = true;
    settings = {
      wallpaper = {
        enabled = false;
      };

      theme = {
        source = "custom";
        custom_palette = "Matugen";
      };
    };
  };

  wayland.windowManager.hyprland.settings = {
    on = [
      (hyprLib.mkStartHook [ "noctalia" ])
    ];

    bind = [
      # keyd turns a SUPER tap into SUPER + Space; holding SUPER stays a modifier
      (hyprLib.mkBindExec "SUPER + Space" "noctalia msg panel-toggle launcher || (pgrep wofi && pkill wofi || wofi)")
      (hyprLib.mkBindExec "CTRL + SUPER + R" "pkill -f '/bin/noctalia$'; sleep 0.2 && noctalia")
    ];

    layer_rule = [
      {
        match = {
          namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$";
        };
        no_anim = true;
        ignore_alpha = 0.5;
        blur = true;
        blur_popups = true;
      }
    ];

    window_rule = [
      {
        match = {
          class = "dev.noctalia.Noctalia";
        };
        float = true;
        size = [
          1080
          920
        ];
      }
    ];
  };
}

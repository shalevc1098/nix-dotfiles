{ hyprLib, hostMonitors, ... }:
{
  monitor = hostMonitors;

  curve = [
    (hyprLib.mkCurve "spring_fast" "bezier" [ [ 0.42 1.804 ] [ 0.21 0.9 ] ])
    (hyprLib.mkCurve "spring" "bezier" [ [ 0.38 1.353 ] [ 0.22 1 ] ])
    (hyprLib.mkCurve "spring_slow" "bezier" [ [ 0.39 1.452 ] [ 0.35 0.98 ] ])
    (hyprLib.mkCurve "effects" "bezier" [ [ 0.34 0.8 ] [ 0.34 1 ] ])
    (hyprLib.mkCurve "exit" "bezier" [ [ 0.3 0 ] [ 0.8 0.15 ] ])
  ];

  animation = [
    { leaf = "windows"; enabled = true; speed = 5.4; bezier = "spring"; style = "popin 60%"; }
    { leaf = "windowsIn"; enabled = true; speed = 5.4; bezier = "spring"; style = "popin 60%"; }
    { leaf = "windowsOut"; enabled = true; speed = 2.4; bezier = "exit"; style = "popin 60%"; }
    { leaf = "windowsMove"; enabled = true; speed = 3.8; bezier = "spring_fast"; }
    { leaf = "border"; enabled = true; speed = 10; bezier = "default"; }
    { leaf = "fade"; enabled = true; speed = 2.2; bezier = "effects"; }
    { leaf = "layersIn"; enabled = true; speed = 3.8; bezier = "spring_fast"; style = "slide"; }
    { leaf = "layersOut"; enabled = true; speed = 2.4; bezier = "exit"; }
    { leaf = "fadeLayersIn"; enabled = true; speed = 2.2; bezier = "effects"; }
    { leaf = "fadeLayersOut"; enabled = true; speed = 1.4; bezier = "exit"; }
    { leaf = "workspaces"; enabled = true; speed = 7; bezier = "spring_slow"; style = "slide"; }
    { leaf = "specialWorkspace"; enabled = true; speed = 5.4; bezier = "spring"; style = "slidevert"; }
  ];

  config = {
    input = {
      kb_layout = "us,il";
      kb_options = "grp:alt_shift_toggle";
      numlock_by_default = false;
      accel_profile = "flat";
      repeat_delay = 250;
      repeat_rate = 35;

      touchpad = {
        natural_scroll = true;
        disable_while_typing = true;
        clickfinger_behavior = true;
        scroll_factor = 0.5;
      };

      special_fallthrough = true;
      follow_mouse = 1;
    };

    gestures = {
      # workspace_swipe = true;
      workspace_swipe_distance = 700;
      # workspace_swipe_fingers = 4;
      workspace_swipe_cancel_ratio = 0.2;
      workspace_swipe_min_speed_to_force = 5;
      workspace_swipe_direction_lock = true;
      workspace_swipe_direction_lock_threshold = 10;
      workspace_swipe_create_new = true;
    };

    general = {
      gaps_in = 7;
      gaps_out = 7;
      gaps_workspaces = 50;
      border_size = 1;

      # "col.active_border" = "rgba(0DB7D4FF)";
      # "col.inactive_border" = "rgba(31313600)";

      resize_on_border = true;
      no_focus_fallback = true;
      layout = "dwindle";

      allow_tearing = true;
    };

    dwindle = {
      preserve_split = true;
      smart_split = false;
      smart_resizing = false;
    };

    decoration = {
      rounding = 20;

      blur = {
        enabled = true;
        size = 14;
        passes = 6;
        new_optimizations = true;
        xray = true;
        special = true;
        noise = 0.008;
        contrast = 0.82;
        brightness = 1.12;
        vibrancy = 0.5;
        vibrancy_darkness = 0.3;
        popups = true;
        popups_ignorealpha = 0.4;
        ignore_opacity = true;
      };

      shadow = {
        enabled = true;
        range = 12;
        render_power = 3;
        color = "rgba(000000aa)";
      };

      dim_inactive = false;
      dim_strength = 0.1;
      dim_special = 0;
    };

    animations = {
      enabled = true;
    };

    misc = {
      vrr = 0;
      middle_click_paste = false;
      disable_xdg_env_checks = true;
      animate_manual_resizes = false;
      animate_mouse_windowdragging = false;
      enable_swallow = false;
      swallow_regex = "(foot|kitty)";

      disable_hyprland_logo = true;
      force_default_wallpaper = 0;
      allow_session_lock_restore = true;
      disable_watchdog_warning = true;

      initial_workspace_tracking = false;
    };

    opengl = {
      nvidia_anti_flicker = 0;
    };

    render = {
      direct_scanout = true;
    };

    debug = {
      damage_tracking = 0;
      disable_logs = 0;
      enable_stdout_logs = 1;
      colored_stdout_logs = 0;
    };

    xwayland = {
      force_zero_scaling = true;
    };

    cursor = {
      no_hardware_cursors = 0;
    };
  };
}

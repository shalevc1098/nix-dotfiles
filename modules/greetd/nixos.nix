{
  pkgs,
  username,
  ...
}:
let
  hyprland-logged = pkgs.writeShellScript "hyprland-logged" ''
    state="$HOME/.local/state/hyprland"
    mkdir -p "$state"
    ls -1r "$state"/hyprland-*.log 2>/dev/null | tail -n +5 | xargs -r rm -f --
    name="hyprland-$(date '+%F_%H-%M-%S').log"
    ln -sfn "$name" "$state/last.log"
    echo "start $(date '+%F %T') $name" >>"$state/exit.log"
    for sig in HUP INT TERM; do
      trap 'echo "wrapper got SIG'"$sig"' $(date "+%F %T")" >>"$state/exit.log"' "$sig"
    done
    HYPRLAND_NO_RT=1 Hyprland >"$state/$name" 2>&1
    echo "exit=$? $(date '+%F %T') $name" >>"$state/exit.log"
  '';
in
{
  services.greetd = {
    enable = true;
    settings = rec {
      initial_session = {
        # uwsm supervision tears the session down mid-startup
        command = "${hyprland-logged}";
        user = username;
      };
      default_session = initial_session;
    };
  };
}

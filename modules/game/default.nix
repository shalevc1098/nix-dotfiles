{
  homeModule = {
    imports = [
      ./chiaki-ng/home.nix
      ./minecraft/home.nix
      ./ppsspp/home.nix
      ./roblox/home.nix
      ./rpcs3/home.nix
      ./scanmem/home.nix
      ./steam/home.nix
    ];
  };
  nixosModule =
    { inputs, ... }:
    {
      imports = [
        inputs.nix-gaming.nixosModules.pipewireLowLatency
        # inputs.steam-presence.nixosModules.steam-presence

        ./aagl/nixos.nix
        ./chiaki-ng/nixos.nix
        ./controller/nixos.nix
        ./rpcs3/nixos.nix
        ./steam/nixos.nix
      ];

      nix.settings = {
        substituters = [ "https://nix-gaming.cachix.org" ];
        trusted-public-keys = [ "nix-gaming.cachix.org-1:nbjlureqMbRAxR1gJ/f3hxemL9svXaZF/Ees8vCUUs4=" ];
      };

      services.pipewire.lowLatency.enable = true;
    };
}

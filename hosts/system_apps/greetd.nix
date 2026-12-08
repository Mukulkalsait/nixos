# greetd.nix

{ config, pkgs, ... }:

{
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet  --cmd ${config.programs.hyprland.package}/bin/Hyprland ";
        user = "greeter";
      };
    };
  };

  # Ensure XDG_RUNTIME_DIR exists for greeter
  systemd.tmpfiles.rules = [
    "d /run/user/999 0700 greeter greeter -"
  ];
}



{ config, pkgs, lib, ... }:

let
  waypaper = pkgs.waypaper.overrideAttrs (old: {
    # Quote filenames passed to Waypaper's shell hook.
    postPatch = (old.postPatch or "") + ''
      substituteInPlace waypaper/changer.py \
        --replace-fail 'import subprocess' $'import subprocess\nimport shlex' \
        --replace-fail 'modified_image_path = str(image_path).replace(" ", "\\ ")' \
          'modified_image_path = shlex.quote(str(image_path))' \
        --replace-fail 'post_command = cf.post_command.replace("$wallpaper", modified_image_path)' \
          'post_command = cf.post_command.replace("$monitor", shlex.quote(monitor))' \
        --replace-fail 'post_command = post_command.replace("$monitor", monitor)' \
          'post_command = post_command.replace("$wallpaper", modified_image_path)'
    '';
  });
in
{
  home.packages = [
    pkgs.blueman
    pkgs.brightnessctl
    pkgs.hypridle
    pkgs.hyprshot
    pkgs.playerctl
    waypaper
    pkgs.wl-clipboard
    pkgs.wofi
  ];

  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    extraConfig = ''
      require("conf.main")
    '';
  };

  home.file.".config/hypr/conf".source = ./config/hypr/conf;
  home.file.".config/hypr/scripts".source = ./config/hypr/scripts;

  home.file.".config/hypr/colors-matugen.conf".source =
    config.lib.file.mkOutOfStoreSymlink
    "${config.home.homeDirectory}/.dotfiles/config/home-manager/modules/wm/config/hypr/colors-matugen.conf";

  home.file.".config/hypr/colors-matugen.lua".source =
    config.lib.file.mkOutOfStoreSymlink
    "${config.home.homeDirectory}/.dotfiles/config/home-manager/modules/wm/config/hypr/colors-matugen.lua";

  home.file.".config/hypr/hypridle.conf".source = ./config/hypr/hypridle.conf;
}

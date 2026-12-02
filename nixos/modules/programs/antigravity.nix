{ config, lib, ... }:
let
  cfg = config.programs'.antigravity;
in
{
  options.programs'.antigravity.enable = lib.mkEnableOption "";

  config = lib.mkIf cfg.enable {
    hm'.programs.antigravity-cli.enable = true;

    preservation'.user.directories = [
      {
        directory = ".config/antigravity";
        mode = "0700";
      }
      ".gemini"
    ];
  };
}

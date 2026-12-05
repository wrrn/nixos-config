{
  device-conf,
  pkgs,
  ...
}:
let
  inherit (device-conf) username;

  # nixpkgs builds sbarlua against Lua 5.5 (lib/lua/5.5/sketchybar.so), so the
  # interpreter must be 5.5 too. withPackages wraps `lua` with LUA_CPATH set,
  # so sketchybarrc can `require("sketchybar")` without touching package.cpath.
  sketchybarLua = pkgs.lua5_5.withPackages (_: [ pkgs.sbarlua ]);
in
{
  services.sketchybar = {
    enable = true;
    # Put on the service's PATH, where sketchybarrc's `#!/usr/bin/env lua`
    # finds it.
    extraPackages = [ sketchybarLua ];
  };

  home-manager.users.${username} = {
    wrrn.dotfiles.sketchybar.enable = true;
  };
}

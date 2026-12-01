{
  config,
  device-conf,
  lib,
  pkgs,
  ...
}:
let
  inherit (device-conf) username;
  homeDir = config.users.users.${username}.home;

  # Claude Desktop only signs into one account at a time. Each profile here is
  # a launcher .app that opens a second, fully isolated instance of the
  # Homebrew-installed Claude.app with its own Electron user-data dir (its own
  # login, history, MCP config). Plain "Claude" stays the personal account.
  mkClaudeProfile =
    {
      name,
      icon ? null,
    }:
    let
      slug = lib.toLower name;
      dataDir = "${homeDir}/Library/Application Support/Claude-${name}";
    in
    pkgs.runCommand "claude-${slug}-app" { } ''
      contents="$out/Applications/Claude ${name}.app/Contents"
      mkdir -p "$contents/MacOS" "$contents/Resources"
      ${lib.optionalString (icon != null) ''cp ${icon} "$contents/Resources/AppIcon.icns"''}

      cat > "$contents/Info.plist" <<EOF
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
      <plist version="1.0">
      <dict>
        <key>CFBundleExecutable</key><string>launcher</string>
        <key>CFBundleIdentifier</key><string>org.warrenharper.claude-${slug}</string>
        <key>CFBundleName</key><string>Claude ${name}</string>
        <key>CFBundlePackageType</key><string>APPL</string>
        ${lib.optionalString (icon != null) "<key>CFBundleIconFile</key><string>AppIcon</string>"}
        <key>LSUIElement</key><true/>
      </dict>
      </plist>
      EOF

      cat > "$contents/MacOS/launcher" <<EOF
      #!/bin/sh
      mkdir -p "${dataDir}"
      exec /usr/bin/open -n -a Claude --args --user-data-dir="${dataDir}"
      EOF
      chmod +x "$contents/MacOS/launcher"
    '';

  # Matching Claude Code profile: `claude-work` uses its own config dir/login.
  # A wrapper script rather than a shell alias, since fish config comes from
  # dotfiles and doesn't see home.shellAliases.
  mkClaudeCodeProfile =
    name:
    let
      slug = lib.toLower name;
    in
    pkgs.writeShellScriptBin "claude-${slug}" ''
      export CLAUDE_CONFIG_DIR="$HOME/.claude-${slug}"
      exec claude "$@"
    '';
in
{
  homebrew = {
    enable = true;
    casks = [
      "claude"
    ];
  };

  # Installed into ~/Applications/Home Manager Apps (copyApps is enabled in
  # modules/home-manager/darwin.nix).
  home-manager.users.${username}.home.packages = [
    (mkClaudeProfile {
      name = "Work";
      # Swap in any .icns; flakes only see git-tracked files, so `git add` it.
      icon = ./claude-work.icns;
    })
    (mkClaudeCodeProfile "Work")
  ];
}

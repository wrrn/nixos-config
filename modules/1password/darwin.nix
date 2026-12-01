{ ... }:
{
  # macOS unlocks with Touch ID through the system, so nothing to set here.
  homebrew = {
    enable = true;
    casks = [
      "1password"
      "1password-cli"
    ];
  };
}

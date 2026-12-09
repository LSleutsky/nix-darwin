{ config, lib, pkgs, ... }:

let
  user = config.system.primaryUser;
  # Menu-path shortcut keys are ESC-separated, and Nix strings have no escape for ESC.
  esc = builtins.fromJSON ''"\u001b"'';
  update-darwin = pkgs.writeShellScriptBin "update-darwin" ''
    set -euo pipefail

    USER_HOME="/Users/${user}"
    CONFIG_DIR="''${USER_HOME}/.config/nix-darwin"
    ROOT_DIR="/var/root/nix-darwin-build"
    DATE=$(date +%F)

    sudo -u ${user} nix flake update --flake "$CONFIG_DIR"

    sudo rm -rf "$ROOT_DIR"
    sudo mkdir -p "$ROOT_DIR"
    sudo cp -R "$CONFIG_DIR"/. "$ROOT_DIR"/
    sudo chown -R root:wheel "$ROOT_DIR"

    cd "$CONFIG_DIR"

    COUNT=$(git log --since="''${DATE}T00:00" --until="''${DATE}T23:59" --oneline 2>/dev/null |
      grep "build: config update ''${DATE}" | wc -l | tr -d ' ' || true)

    if [ "$COUNT" -eq 0 ]; then
      COMMIT_MSG="build: config update ''${DATE}"
    else
      VERSION=$((COUNT + 1))
      COMMIT_MSG="build: config update ''${DATE} v''${VERSION}"
    fi

    rebuild_status=0
    sudo -H env HOME=/var/root darwin-rebuild switch --impure --flake "$ROOT_DIR#mac" || rebuild_status=$?
    if [ "$rebuild_status" -ne 0 ]; then
      echo "error: darwin-rebuild exited ''${rebuild_status}; reverting flake.lock, nothing committed or pushed." >&2
      sudo -u ${user} git checkout -- flake.lock
      exit "$rebuild_status"
    fi

    sudo -u ${user} git add --all
    if sudo -u ${user} git diff --cached --quiet; then
      echo "No changes to commit."
    else
      sudo -u ${user} git commit -m "$COMMIT_MSG"
      sudo -u ${user} git push
    fi
  '';
in
{
  imports = [
    ./services/homebrew.nix
  ];

  security.pam.services.sudo_local.touchIdAuth = true;
  time.timeZone = "America/New_York";
  system.tools.darwin-uninstaller.enable = false;
  # The manual re-evaluates every nix-darwin option on each rebuild.
  documentation.enable = false;

  nix = {
    gc = {
      automatic = true;
      interval = {
        Weekday = 0;
        Hour = 3;
        Minute = 0;
      };
      options = "--delete-older-than 14d";
    };
    optimise = {
      automatic = true;
      interval = {
        Weekday = 0;
        Hour = 4;
        Minute = 0;
      };
    };
    settings = {
      trusted-users = ["@admin"];
      experimental-features = ["nix-command" "flakes"];
    };
  };

  environment = {
    shells = with pkgs; [bashInteractive zsh];
    systemPackages = [ update-darwin ];
    variables = {
      EDITOR = "nvim";
      SUDO_EDITOR = "nvim";
      PAGER = "less";
      XDG_CONFIG_HOME = "$HOME/.config";
    };
  };

  programs = {
    man.enable = true;
    nix-index.enable = true;
    zsh = {
      enable = true;
      enableBashCompletion = true;
      enableCompletion = true;
      enableSyntaxHighlighting = true;
    };
  };

  users.users.${user} = {
    description = "Lush Sleutsky";
    home = "/Users/${user}";
    shell = pkgs.zsh;
  };

  fonts = {
    packages = with pkgs; [
      nerd-fonts.comic-shanns-mono
      nerd-fonts.fira-code
      nerd-fonts.hack
      nerd-fonts.jetbrains-mono
      nerd-fonts.mononoki
      nerd-fonts.roboto-mono
    ];
  };

  system = {
    defaults = {
      CustomUserPreferences = {
        NSGlobalDomain.WebKitDeveloperExtras = true;
        NSGlobalDomain.NSUserKeyEquivalents = {
          Fill = "@~^f";
          Left = "@~^←";
          Right = "@~^→";
        };
        "com.google.Chrome".NSUserKeyEquivalents = {
          "${esc}Window${esc}Move & Resize${esc}Fill" = "@~^f";
        };
        "dev.zed.Zed".NSUserKeyEquivalents = {
          "${esc}Window${esc}Move & Resize${esc}Left" = "@~^←";
          "${esc}Window${esc}Move & Resize${esc}Right" = "@~^→";
          "${esc}Window${esc}Move & Resize${esc}Fill" = "@~^f";
        };
        "com.apple.desktopservices" = {
          DSDontWriteNetworkStores = true;
          DSDontWriteUSBStores = true;
        };
        "com.apple.finder" = {
          ShowExternalHardDrivesOnDesktop = false;
          ShowHardDrivesOnDesktop = false;
          ShowMountedServersOnDesktop = false;
          ShowRemovableMediaOnDesktop = true;
          FXDefaultSearchScope = "SCcf";
          _FXSortFoldersFirst = true;
        };
        "com.apple.print.PrintingPrefs" = {
          "Quit When Finished" = true;
        };
        "com.apple.security.authorization" = {
          ignoreArd = true;
        };
        "com.apple.SoftwareUpdate" = {
          AutomaticCheckEnabled = false;
          ScheduleFrequency = 0;
          AutomaticDownload = 0;
          CriticalUpdateInstall = 0;
        };
        "digital.twisted.noTunes" = {
          replacement = "/Applications/Spotify.app";
        };
      };
      NSGlobalDomain = {
        AppleShowAllExtensions = true;
        AppleShowAllFiles = true;
        AppleEnableSwipeNavigateWithScrolls = true;
        ApplePressAndHoldEnabled = false;
        AppleInterfaceStyle = "Dark";
        InitialKeyRepeat = 14;
        KeyRepeat = 1;
      };
      dock = {
        autohide = true;
        autohide-delay = 0.0;
        autohide-time-modifier = 0.2;
        expose-animation-duration = 0.2;
        launchanim = true;
        showhidden = true;
        show-recents = false;
        show-process-indicators = true;
        orientation = "bottom";
      };
      finder = {
        AppleShowAllExtensions = true;
        ShowPathbar = true;
        ShowStatusBar = true;
        _FXShowPosixPathInTitle = true;
      };
      loginwindow = {
        GuestEnabled = false;
      };
      trackpad = {
        Clicking = true;
        TrackpadRightClick = true;
        TrackpadThreeFingerDrag = true;
      };
    };
    stateVersion = 4;
  };
}

{ ... }:

{
  homebrew = {
    enable = true;
		global = {
			autoUpdate = false;
			brewfile = false;
		};
		onActivation = {
			autoUpdate = true;
			cleanup = "zap";
			upgrade = true;
			extraFlags = [ "--force" ];
		};
		taps = [
			{ name = "b451c/quickmd"; trusted = true; }
			{ name = "dart-lang/dart"; trusted = true; }
		];
    brews = [
      "arp-scan"
      "cbonsai"
      "dart"
      "docker-compose"
      "fortune"
      "lua"
      "luarocks"
      "mas"
      "maven"
      "tree-sitter-cli"
      "tty-clock"
      "typescript-language-server"
      "webp"
    ];
    casks = [
      "boom-3d"
      "caffeine"
      "calibre"
      "claude"
      "discord"
      "docker-desktop"
      "dropbox@beta"
      "evernote"
      "font-monaspace"
      "ghostty"
      "istat-menus"
      "notunes"
      "obsidian"
      "openmtp"
      "postman"
      "postman-cli"
      "quickmd"
      "spotify"
      "steam"
      "tailscale-app"
      "tor-browser"
      "visual-studio-code"
      "zed"
    ];
  };
}

{ config, inputs, lib, pkgs, ... }:

{
  imports = [
    ./dotfiles/fastfetch.nix
    ./dotfiles/ghostty.nix
    ./dotfiles/ignore.nix
    ./dotfiles/nanorc.nix
    ./dotfiles/tmux.nix
    ./dotfiles/vimrc.nix
    ./dotfiles/zprofile.nix
    ./packages/atuin.nix
    ./packages/bat.nix
    ./packages/btop.nix
    ./packages/eza.nix
    ./packages/fzf.nix
    ./packages/git.nix
    ./packages/ripgrep.nix
    ./packages/starship.nix
    ./packages/zoxide.nix
    ./packages/zsh.nix
  ];

  home = {
    # I track nixpkgs-unstable and home-manager master, which disagree on the release number after each nixpkgs branch-off.
    enableNixpkgsReleaseCheck = false;
    stateVersion = "26.05";
    packages = with pkgs; [
      _1password-cli
      asciinema
      asciiquarium
      awscli2
      bruno
      cloc
      cmatrix
      codecrafters-cli
      coreutils
      curl
      duf
      fastfetch
      fd
      figlet
      fnm
      go
      glow
      google-cloud-sdk
      hugo
      imagemagick
      jq
      jpegoptim
      lolcat
      mousecape
      nano
      nanorc
      neo-cowsay
      neovim
      ngrok
      nmap
      onefetch
      optipng
      pandoc
      pipes-rs
      pngquant
      postgresql
      ripgrep-all
      rustup
      scc
      scrcpy
      serie
      sqlitebrowser
      supabase-cli
      tealdeer
      tmux
      tree
      uv
      weather
      whatcable
      yamllint
      zk

      (rustPlatform.buildRustPackage {
        pname = "rmatrix";
        version = inputs.rmatrix.shortRev or "latest";
        src = inputs.rmatrix;
        cargoLock.lockFile = "${inputs.rmatrix}/Cargo.lock";
      })

      (pkgs.python3Packages.buildPythonApplication {
        pname = "gitfetch-fixed";
        version = inputs.gitfetch.shortRev or "latest";
        src = inputs.gitfetch;
        format = "pyproject";

        nativeBuildInputs = [
          pkgs.python3Packages.setuptools
          pkgs.python3Packages.wheel
        ];

        propagatedBuildInputs = [
          pkgs.python3Packages.webcolors
          pkgs.python3Packages.requests
          pkgs.python3Packages.rich
          pkgs.python3Packages.readchar
        ];

        pythonImportsCheck = [
          "gitfetch"
        ];
      })
    ];
  };

  # The manpage re-evaluates every home-manager option on each rebuild.
  manual.manpages.enable = false;

  xdg.enable = true;
}

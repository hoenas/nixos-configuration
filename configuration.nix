# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Kernel
  boot.kernelPackages = pkgs.linuxPackages_latest;
  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.edk2-uefi-shell.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  # Create extra entry for Windows
  boot.loader.systemd-boot.extraEntries = 
  { "windows.conf" = ''
  title Windows
  efi /boot/EFI/edk2-uefi-shell/shell.efi
  options -nointerrupt -nomap -noversion HD0b:EFI\Microsoft\Boot\Bootmgfw.efi
  '';};

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Berlin";

  # Select internationalisation properties.
  i18n.defaultLocale = "de_DE.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_DE.UTF-8";
    LC_IDENTIFICATION = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_NAME = "de_DE.UTF-8";
    LC_NUMERIC = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_TELEPHONE = "de_DE.UTF-8";
    LC_TIME = "de_DE.UTF-8";
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the GNOME Desktop Environment.
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  # Enable cosmic environment
  services.displayManager.cosmic-greeter.enable = true;
  services.desktopManager.cosmic.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "de";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = "de";

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Install scanner drivers through SANE
  services.udev.packages = [ pkgs.sane-airscan ];
  services.ipp-usb.enable = true;

  # Enable SANE scanner support and driverless AirScan backend
  hardware.sane = {
    enable = true;
    extraBackends = [ pkgs.sane-airscan ];
  };



  # Auto-discover network printers
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # The "Print Settings" GUI app + its D-Bus helper
  services.system-config-printer.enable = true;

  # Enable flatpak
  services.flatpak.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  # Prevent audio delay of 1-2 seconds when playing over HDMI
  services.pulseaudio.extraConfig = "unload-module module-suspend-on-idle";
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  services.libinput = {
    enable = true;
    mouse = {
      accelProfile = "flat"; # Disables acceleration
      accelSpeed = "0.0"; # Adjust speed (-1 to 1)
    };
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  nixpkgs.config.allowUnfree = true;

  # qgroundcontrol 4.4.5 builds with -Werror and trips gcc 16's
  # unused-but-set-variable. Drop when nixpkgs bumps the package.
  nixpkgs.overlays = [
    (final: prev: {
      qgroundcontrol = prev.qgroundcontrol.overrideAttrs { NIX_CFLAGS_COMPILE = "-Wno-error"; };
    })
  ];

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.jonas = {
    isNormalUser = true;
    description = "Jonas";
    extraGroups = [ "networkmanager" "wheel" "dialout" "docker" "scanner" "lp" ];
    packages = with pkgs; [
    # General stuff
    nerd-fonts.adwaita-mono
    nerd-fonts.droid-sans-mono
    rose-pine-cursor
    gparted
    # Hobby stuff
    steam
    freecad
    darktable
    gimp
    discord
    prusa-slicer
    orca-slicer
    qgroundcontrol
    bitwig-studio6
    # Dev tools
    kitty
    vscode
    sccache
    rustc
    rustup
    cargo
    gnumake
    gcc
    libiconv
    autoconf
    automake
    libtool
    pkg-config
    python3
    minicom
    claude-code
    # Misc
    thunderbird
    nextcloud-client
    telegram-desktop
    # Support NTFS of external drive
    ntfs3g
    simple-scan
    ];

    shell = pkgs.zsh;

  };

  # ArtCraft apps (from the craftapps flake input, not in nixpkgs)
  programs.craftapps = {
    enable = true;
    apps.lightcraft.enable = true;
    apps.photocraft.enable = true;
    apps.filmcraft.enable = true;
    apps.cadcraft.enable = true;
    apps.pdfcraft.enable = true;
    apps.wordcraft.enable = true;
    apps.gridcraft.enable = true;
  };

  programs.gamemode.enable = true;
  programs.git.config.core.editor = "nvim";
  programs.steam.gamescopeSession.enable = true;

  # Install firefox
  programs.firefox.enable = true;
  # Install zsh
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    syntaxHighlighting.enable = true;
  };
  # Enable Oh-my-zsh
  programs.zsh.ohMyZsh = {
    enable = true;
    plugins = [
      "git"
      "python"
      "man"
    ];
    theme = "agnoster";
  };
  programs.zsh.promptInit = "source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme";

  programs.neovim.defaultEditor = true;

  # Online Ausweis
  programs.ausweisapp.enable = true;
  programs.ausweisapp.openFirewall = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    # Util
    tree
    htop
    btop
    neovim
    kitty
    kitty-themes
    zsh
    zsh-powerlevel10k
    git
    gnumake
    docker
    gtk4
    wrapGAppsHook4
    pkgs.winePackages.yabridge
    nodejs
    pkgs.system-config-printer
  ];

  # Set nvim as system editor
  environment.variables.EDITOR = "nvim";

  # Enable docker
  virtualisation.docker.enable = true;

  # Enable flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];  
  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?

}

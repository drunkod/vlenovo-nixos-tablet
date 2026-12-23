{ config, lib, pkgs, modulesPath, withTelevision ? false, localRootDevice, localBootDevice, localSwapDevice, localHostName, localUser, ... }:
let
  base = if withTelevision then builtins.storePath "/nix/store/harf9fc8lrfkhiyvnvydlxl8l60r8qgd-television-tablet-0.1.0" else null;
  ui = if withTelevision then builtins.storePath "/nix/store/n3xi4s9l6kz6cy8im5rb32f5bb4kwvwi-television-ui-kms-0.1.0" else null;
  launch = if withTelevision then pkgs.writeShellScript "television-miix-launch" ''
    set -eu
    for i in $(seq 1 80); do
      if test -S "$TV_IPC_SOCKET"; then exec ${ui}/bin/television-ui; fi
      sleep 0.25
    done
    echo "Television IPC socket unavailable" >&2
    exit 1
  '' else null;
  daemon = if withTelevision then pkgs.writeShellScript "television-miix-daemon" ''
    set -eu
    umask 077
    mkdir -p "$TV_STATE_DIR/drafts"
    if ! test -s "$TV_STATE_DIR/dev-token"; then
      ${pkgs.coreutils}/bin/od -An -N32 -tx1 /dev/urandom | ${pkgs.coreutils}/bin/tr -d ' \n' > "$TV_STATE_DIR/dev-token.new"
      mv "$TV_STATE_DIR/dev-token.new" "$TV_STATE_DIR/dev-token"
    fi
    export TV_DEV_TOKEN="$(cat "$TV_STATE_DIR/dev-token")"
    exec ${base}/bin/televisiond
  '' else null;
  kms = {
    FONTCONFIG_FILE = "/etc/fonts/fonts.conf";
    GBM_BACKENDS_PATH = "/run/opengl-driver/lib/gbm";
    LIBGL_DRIVERS_PATH = "/run/opengl-driver/lib/dri";
    LIBSEAT_BACKEND = "seatd";
    MESA_LOADER_DRIVER_OVERRIDE = "crocus";
    SLINT_BACKEND = "linuxkms-femtovg";
    SLINT_DRM_OUTPUT = "DSI-1";
  };
in {
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];
  nixpkgs.hostPlatform = "x86_64-linux";
  boot.kernelPackages = pkgs.linuxPackages_6_12;
  boot.initrd.availableKernelModules = [ "xhci_pci" "usb_storage" "usbhid" "sd_mod" "sdhci_acpi" ];
  boot.kernelModules = [ "kvm-intel" ];
  fileSystems."/" = { device = localRootDevice; fsType = "ext4"; };
  fileSystems."/boot" = { device = localBootDevice; fsType = "vfat"; };
  swapDevices = [{ device = localSwapDevice; }];
  boot.loader.grub = { enable = true; efiSupport = true; efiInstallAsRemovable = true; device = "nodev"; forcei686 = true; };
  boot.loader.efi.canTouchEfiVariables = false;
  boot.kernelParams = [ "systemd.mask=systemd-vconsole-setup.service" "systemd.mask=dev-tpmrm0.device" ];
  boot.kernel.sysctl."vm.swappiness" = 100;
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  zramSwap = { enable = true; memoryPercent = 50; algorithm = "zstd"; priority = 100; };
  services.journald.extraConfig = "SystemMaxUse=128M\nRuntimeMaxUse=64M\nMaxRetentionSec=7day";
  systemd.coredump.extraConfig = "Storage=external\nMaxUse=128M\nKeepFree=1G";
  networking.hostName = localHostName;
  networking.useDHCP = lib.mkDefault true;
  networking.networkmanager.enable = true;
  services.upower.enable = true;
  services.pulseaudio.enable = true;
  hardware.graphics.enable = true;
  hardware.graphics.extraPackages = [ pkgs.intel-vaapi-driver ];
  services.seatd.enable = true;
  hardware.bluetooth = { enable = true; powerOnBoot = true; };
  users.mutableUsers = true;
  users.users.${localUser} = { isNormalUser = true; extraGroups = [ "networkmanager" "wheel" "input" "video" "seat" "audio" ]; shell = pkgs.bash; };
  fonts.packages = [ pkgs.noto-fonts pkgs.noto-fonts-emoji pkgs.nerd-fonts.fira-code ];
  fonts.fontconfig.defaultFonts = { serif = [ "Noto Serif" ]; sansSerif = [ "Noto Sans" ]; monospace = [ "Fira Code Nerd Font" ]; };
  services.udev.packages = [ pkgs.brightnessctl ];
  environment.systemPackages = [ pkgs.git pkgs.rsync ] ++ lib.optionals withTelevision [ base ui ];
  services.openssh = { enable = true; settings = { PermitRootLogin = "no"; KbdInteractiveAuthentication = false; }; };
  networking.firewall.enable = true;
  networking.firewall.allowedTCPPorts = [ 22 ];
  system.stateVersion = "25.05";
  nix.settings = { experimental-features = [ "nix-command" "flakes" ]; auto-optimise-store = true; max-jobs = 1; cores = 1; };
  systemd.services.televisiond = lib.mkIf withTelevision {
    description = "Television Native local MCP daemon";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" ];
    environment = { TV_STATE_DIR = "/var/lib/television-native"; TV_PORT = "0"; };
    serviceConfig = { User = localUser; Group = "users"; StateDirectory = "television-native"; StateDirectoryMode = "0700"; UMask = "0077"; ExecStart = daemon; Restart = "on-failure"; RestartSec = 5; };
  };
  systemd.services.television-native = lib.mkIf withTelevision {
    description = "Television Native 1920x1200 (LinuxKMS, Browser Lab)";
    wantedBy = [ "multi-user.target" ];
    requires = [ "televisiond.service" ];
    after = [ "systemd-user-sessions.service" "seatd.service" "NetworkManager.service" "televisiond.service" ];
    conflicts = [ "getty@tty1.service" "lenovo-slint-dashboard.service" ];
    environment = kms // { TV_BROWSER_LAB = "1"; TV_IPC_SOCKET = "/var/lib/television-native/television.sock"; TV_STICKY_DRAFT_DIR = "/var/lib/television-native/drafts"; MIIX_LADYBIRD = "${base}/bin/miix-ladybird"; };
    serviceConfig = { User = localUser; Group = "users"; SupplementaryGroups = [ "input" "video" "seat" "audio" ]; PAMName = "login"; TTYPath = "/dev/tty1"; StandardInput = "tty-fail"; TTYReset = true; TTYVHangup = true; TTYVTDisallocate = true; ExecStart = launch; Restart = "on-failure"; RestartSec = 5; };
  };
}

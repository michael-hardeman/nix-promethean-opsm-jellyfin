# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver            # VA-API (iHD) for Broadwell and newer
      intel-compute-runtime-legacy1 # OpenCL for pre-12th gen (tone mapping)
    ];
  };

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "server-jellyfin"; # Define your hostname.

  # Configure network connections interactively with nmcli or nmtui.
  networking.wireless = {
    enable = false;
    secretsFile = "/etc/nixos/wireless.secrets";
    networks."ExampleSSID".pskRaw = "ext:psk_home";
  };

  # Set your time zone.
  time.timeZone = "America/New_York";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  users.users.michael = {
    isNormalUser = true;
    extraGroups = [ "wheel" "jellyfin" ];
    openssh.authorizedKeys.keys = [
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCXfBEtNLgAO1yDLjugfVCi8M8ZjHNv+dzgwC5GsIcRwv9ORcuBg3WBmHbszVVmQblKb04J92M0kEny1aqAhSq0u5VXJXNa1EnBxzJpnzXmejJzDysjFjguD/J4UJkQcy9uQb2/x6nsP5gz8XM7Phvz2H9j7viWIkozf1fG0RDJfnV140C1He5XSvynSWE266gevlPUwmeSvyZ8zMOabrZUNMTFT+W0wro5YMUiSI9iUwOSoQjbFphsFhNQNMa5amT9pEtV4/tROItxQ7yDa3/D4m/vlMakNE9JPSITdwqJx6ZqEamBdzbNhaVx0O86uxezqwrIrAQdFieoWvrY3ns4UznBECz4MvDP8BFJsuR9llFZQkp++s+kO4MZOstcQYZEoyV9VvBuR8feqxA2/LE5NzwU5umsfWISDGaCuRf0F4FA+MYyShX0TVgqA5YuAR14kglcEUOkm+HiWcqGVs+CyJ/bxwHzos61F+OjB0g4aqitzZX4VduBUnXeg3qPe38= michael@server-jellyfin"
    ];
  };
  users.users.rada = {
    isNormalUser = true;
    extraGroups = [ "wheel" "jellyfin" ];
    openssh.authorizedKeys.keys = [
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQDOel2Xlncadvw609FLiIx2+PvnWSM0REAB6fIwqKHQp5SRuQsEfgfc4J5e+wq/hr0CsMv+HsT3F/XmGPGe0MWs/p9wWAVpXPPX6kvfHFjB02mLy2QxAcL5WBPkhCYDtTQLUhcAvjAA5TlLYlyX/rjDxU+n+fFuSJeNAV3WdhhYxZmHgouyhlXbdvQJffZMGMFaI6FyNi2BFscaqVhVpSSD92/UA86n22VpWTB5CVAq75euxYLJBM4FDby55HUJ78UihL1yYcv5rPE6J7zEcsYan8qRc0REM2T73qrNYbrDs0QluKgKhtKKEJT8K3sy1+1dzLiiNnvihqVo4gui7AwVXaKml1vcwd+6i62pN5NeileEmougZyoKbx3YuLfFuqqPw0PRSpbjJ26sTWk1YBcP5FKTKTW3ymSl5EycjMr3+hb9IcIB543DxHYqMW7/D9oX4jBI27P3HZF/hyMKQeZ+JleQjMAOSs4wHUkChAH5FrvdhaQhNvH0kHYGsmxCE9ZuZg/NykAnKvFHomSN6PC5qohJFxLcvuT21JsiFxJ04pe5tdyAXhrfpyMGcvrklR7PaXPcseCtgjjjQee0NKbma0pZ0Nf6zJAb7rFT+LvoJWCJtlawo/qioGZKhkTYmjH8/mVPCRS/B4Hn25gToTZLeYz8qHYTKP7v+So8iN63Qw== rada@server-jellyfin"
    ];
  };

  users.users.jellyfin.extraGroups = [ "render" "video" ];

  systemd.tmpfiles.rules = [
    "d /srv/media        2775 jellyfin jellyfin -"
    "d /srv/media/movies 2775 jellyfin jellyfin -"
    "d /srv/media/shows  2775 jellyfin jellyfin -"
    "a+ /srv/media        - - - - default:group:jellyfin:rwx,group:jellyfin:rwx"
    "a+ /srv/media/movies - - - - default:group:jellyfin:rwx,group:jellyfin:rwx"
    "a+ /srv/media/shows  - - - - default:group:jellyfin:rwx,group:jellyfin:rwx"
  ]; 

  nixpkgs.config.allowUnfree = true;
  
  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    tree
    vim
    wget
    claude-code
    git
    gh
    powertop
    pciutils
    lm_sensors
    linuxPackages.turbostat
  ];

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  systemd.services.jellyfin.environment.LIBVA_DRIVER_NAME = "iHD";

  services.jellyfin = {
    enable = true;
    openFirewall = true;
  };

  services.nginx = {
    enable = true;
    recommendedProxySettings = true;
    recommendedGzipSettings = true;

    appendHttpConfig = ''
      # 5r/m, not 5r/s. 5/sec permits 300 login attempts per minute from a
      # single IP, which is not a meaningful limit on a credential endpoint.
      limit_req_zone $binary_remote_addr zone=jellyfin_auth:10m rate=5r/m;
    '';

    # Catch-all. This is the only server block and it is default_server, so
    # nginx routes every request here regardless of the Host header -- the
    # public DDNS hostname was decorative and is deliberately not recorded in
    # this repo.
    virtualHosts."_" = {
      default = true;                # also answer on the bare IP
      locations."/" = {
        proxyPass = "http://127.0.0.1:8096";
        proxyWebsockets = true;
      };
      # Case-insensitive, and anchored on the shared prefix so it also covers
      # AuthenticateWithQuickConnect.
      #
      # `location =` matches case-sensitively but ASP.NET Core routing does not,
      # so POST /users/authenticatebyname previously bypassed the limit
      # completely -- verified: 20/20 requests passed with zero 429s, while the
      # capitalised path returned 429 from the 7th request on.
      #
      # Regex locations are evaluated ahead of the `location /` prefix match.
      locations."~* ^/users/authenticate" = {
        proxyPass = "http://127.0.0.1:8096";
        extraConfig = ''
          limit_req zone=jellyfin_auth burst=3 nodelay;
          limit_req_status 429;
        '';
      };
      extraConfig = ''
        add_header X-Content-Type-Options "nosniff";
        add_header X-Frame-Options "SAMEORIGIN";
      '';
    };
  };

  # nginx on 80 is what the router now forwards :8096 to.
  networking.firewall.allowedTCPPorts = [ 80 ];

  ############################################################
  # fail2ban
  ############################################################
  environment.etc."fail2ban/filter.d/jellyfin.conf".text = ''
    [Definition]
    failregex = ^.*Authentication request for .* has been denied \(IP: "<ADDR>"\)\.
    ignoreregex =
    datepattern = ^\[%%Y-%%m-%%d %%H:%%M:%%S
  '';

  # Filter for the nginx-access-log jail. fail2ban strips the timestamp before
  # applying failregex, so the [date] block must NOT appear in the pattern.
  # Verified with fail2ban-regex against synthetic combined-format lines:
  # matches 401 and 429 on both /Users/AuthenticateByName and the lowercase
  # variant, and does not match a successful (200) login.
  environment.etc."fail2ban/filter.d/jellyfin-nginx.conf".text = ''
    [Definition]
    failregex = (?i)^<HOST> .*"POST /users/authenticate[^"]*" (?:401|429)
    ignoreregex =
  '';

  services.fail2ban = {
    enable = true;
    ignoreIP = [ "127.0.0.1/8" "::1" "192.168.0.0/16" ];
    jails.jellyfin.settings = {
      enabled  = true;
      filter   = "jellyfin";
      backend  = "auto";
      logpath  = "/var/lib/jellyfin/log/*.log";
      maxretry = 5;
      findtime = 600;
      bantime  = 3600;
      port     = "80,8096";
      action   = "%(action_)s";
    };
    # Second jail, reading nginx's access log instead of Jellyfin's own.
    #
    # Jellyfin records every proxied request as 127.0.0.1 unless its "Known
    # Proxies" setting trusts the reverse proxy. Verified from the logs: 44 of
    # 48 auth denials on 2026-12-12 recorded IP "127.0.0.1", which ignoreIP
    # below then discards -- so the jellyfin jail bans nobody arriving through
    # nginx. nginx always logs the true $remote_addr, so this jail works
    # regardless of that setting.
    jails.jellyfin-nginx.settings = {
      enabled  = true;
      filter   = "jellyfin-nginx";
      backend  = "auto";
      logpath  = "/var/log/nginx/access.log";
      maxretry = 5;
      findtime = 600;
      bantime  = 3600;
      port     = "80";
      action   = "%(action_)s";
    };
  };

  ##############################################################################
  # Power management
  #
  # Promethean OPS-M (OPS2) module, Kaby Lake i5-7200U, racked and headless.
  # Goal is minimum continuous wall draw. RAPL reports PL1 = PL2 = 25W, so idle
  # package draw is roughly 3-5W; everything below targets the idle floor.
  ##############################################################################

  # Intel thermal daemon. Matters here because a 10" rack gives nowhere near the
  # airflow an OPS display slot assumes.
  services.thermald.enable = true;

  services.tlp = {
    enable = true;
    settings = {
      # This OPS module reports DMI chassis_type 9 (Laptop) and exposes no
      # power-supply device at all, so TLP's autodetection resolved to the
      # BATTERY profile via its is_laptop() fallback and read only *_ON_BAT.
      # Every _ON_AC setting below was silently inert until these two lines
      # were added -- verified: PCIE_ASPM_ON_BAT defaults to "default", which
      # is why the ASPM policy kept reverting to [default] after each boot.
      #
      # Forcing the AC profile persistently is correct here: the machine is
      # mains-powered with no battery, so there is no second profile to switch
      # to.
      TLP_DEFAULT_MODE = "AC";
      TLP_PERSISTENT_DEFAULT = 1;

      # With TLP_DEFAULT_MODE above, only the _ON_AC values are ever applied.
      CPU_SCALING_GOVERNOR_ON_AC = "powersave";

      # The main CPU lever. HWP is already active; this shifts its bias from
      # balance_performance toward power at idle and light load.
      CPU_ENERGY_PERF_POLICY_ON_AC = "balance_power";

      # Keep turbo. Capping it would slow the CPU-side work around the QSV
      # transcode pipeline for very little wattage.
      CPU_BOOST_ON_AC = 1;

      # Where most of the remaining idle saving lives: lets idle PCIe devices
      # (the unused ASMedia ASM2142 USB 3.1 controller, SATA, etc.) power down.
      RUNTIME_PM_ON_AC = "auto";

      # PCIe ASPM. Applied via sysfs rather than a pcie_aspm kernel parameter so
      # it is revertible with a generation rollback instead of physical access.
      # Deliberately "powersave" and not "powersupersave": this board has a
      # Realtek RTL8111 NIC, and aggressive ASPM on that part has a long history
      # of link instability. It is also the only path in.
      PCIE_ASPM_ON_AC = "powersave";

      # Already the running value; pinned so a future powertop --auto-tune or
      # default change cannot push it to min_power, which risks data corruption
      # on some SSDs.
      SATA_LINKPWR_ON_AC = "med_power_with_dipm";

      # Explicitly off. On a headless box, blanket USB autosuspend is how an
      # external drive drops mid-transcode.
      USB_AUTOSUSPEND = 0;
    };
  };

  # Onboard HD Audio is unusable headless and keeps its codec powered.
  boot.blacklistedKernelModules = [ "snd_hda_intel" "snd_hda_codec_hdmi" ];

  # Make the RAPL package energy counter readable by wheel so turbostat and
  # `watch` loops work without root. This re-opens the PLATYPUS side channel to
  # local wheel users, who can already sudo, so it changes no real boundary.
  services.udev.extraRules = ''
    SUBSYSTEM=="powercap", KERNEL=="intel-rapl:0", \
      RUN+="${pkgs.coreutils}/bin/chgrp wheel /sys/class/powercap/intel-rapl:0/energy_uj", \
      RUN+="${pkgs.coreutils}/bin/chmod g+r /sys/class/powercap/intel-rapl:0/energy_uj"
  '';

  system.autoUpgrade = {
    enable = true;
    dates = "04:00";
    allowReboot = true;
    rebootWindow = { lower = "03:00"; upper = "06:00"; };
  };

  nix.gc = { automatic = true; dates = "weekly"; options = "--delete-older-than 30d"; };

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

}


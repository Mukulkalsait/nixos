# nvidia.nix 

# Y: Nvidia + Gaming Setup.
{ config, pkgs, inputs, ... }: {
  # Y: x.server = OpenGL :
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      # NVIDIA DRIVERS
      nvidia-vaapi-driver
      ocl-icd

      # IMP: CUDA SEPERATED -> /home/mukuldk/1_file/NIX_DEVELOP/cuda
      # cudatoolkit
      # opencl-headers

      # INTEL DRIVERS
      intel-media-driver
      intel-gpu-tools
      libva
      mesa
    ];
    # Uncomment if you need 32-bit OpenCL (Proton/Wine/Resolve plugins)
    # extraPackages32 = with pkgs.pkgsi686Linux; [
    #   ocl-icd
    #   opencl-headers
    # ];
  };

  # Y: NVIDIA: 
  hardware.nvidia = {
    # package = config.boot.kernelPackages.nvidiaPackages.stable;   # stable version (stable 🚰)
    # package = config.boot.kernelPackages.nvidiaPackages.production; # production branch (latest ⛑️)
    package = config.boot.kernelPackages.nvidiaPackages.latest; # production beta (most cutting edge 🚀)  G: Best for new Kernal + Hyprland/Wayland
    # package = config.boot.kernelPackages.nvidiaPackages.beta; # production beta (most cutting edge ⚡)

    modesetting.enable = true;
    powerManagement.enable = true; # NvidiaPowered + Dynamic Boost Engin 
    dynamicBoost.enable = true; # NEW: Explicitly enable Dynamic Boost (this starts nvidia-powerd properly)

    # IMP: recent changes
    # powerManagement.finegrained = false; # Sometime issues in gaming laptops. => false (but latest might be fixed.) 
    # open = false; # Recommended by NVIDIA for RTX 40-series (Ada Lovelace) + Wayland sync
    # nvidiaPersistenced = true; # Turned off because breaking GPU.= {basically keep nvidia running} / we are fine without it. -> Turn OFF persistenced on laptops — it conflicts with RTD3 battery transitions

    powerManagement.finegrained = true; # Sometime issues in gaming laptops. => false (but latest might be fixed.)  -> Enable finegrained RTD3 power management (supported natively on RTX 4050 Ada)
    open = true; # Recommended by NVIDIA for RTX 40-series (Ada Lovelace) + Wayland sync
    nvidiaSettings = true;
    nvidiaPersistenced = false; #  DX: Turned off because breaking GPU.= {basically keep nvidia running} / we are fine without it. -> Turn OFF persistenced on laptops — it conflicts with RTD3 battery transitions

    forceFullCompositionPipeline = false;


    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true; # Explicitly enable nvidia-offload script
      };
      intelBusId = "PCI:0:2:0"; # Matches 00:02.0
      nvidiaBusId = "PCI:1:0:0"; # Matches 01:00.0
      # Y: bash 
      # lspci | grep -i vga
      # 0000:00:02.0 VGA compatible controller: Intel Corporation Alder Lake-S [UHD Graphics] (rev 0c)
      # 0000:01:00.0 VGA compatible controller: NVIDIA Corporation AD107M [GeForce RTX 4050 Max-Q / Mobile] (rev a1)
    };
    # package = pkgs.linuxPackages.nvidia_x11; # Ensure latest NVIDIA driver
  };

  # Y: GAME MODE
  programs.gamemode.enable = true;

  # Y: STEAM 

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    gamescopeSession = {
      enable = true;
      # Y: forces the raw gamescope session onto the RTX 4050 via PRIME — without this it can silently fall back to the Intel iGPU when
      #    launched directly from greetd (no Hyprland/nvidia-offload wrapper around it to set these normally).
      # env = {
      #   __NV_PRIME_RENDER_OFFLOAD = "1";
      #   __NV_PRIME_RENDER_OFFLOAD_PROVIDER = "NVIDIA-G0";
      #   __GLX_VENDOR_LIBRARY_NAME = "nvidia";
      #   __VK_LAYER_NV_optimus = "NVIDIA_only";
      # };
    };
  };

  # Desktop entry for STEAM BigPicture 
  # environment.systemPackages = [
  #   (pkgs.writeTextDir "share/wayland-sessions/steam.desktop" ''
  #     [Desktop Entry]
  #     Name=Steam
  #     Comment=Steam Big Picture (gamescope session)
  #     Exec=steam-gamescope
  #     Type=Application
  #   '')
  # ];

  environment.sessionVariables = {
    STEAM_EXTRA_COMPAT_TOOLS_PATHS =
      "/home/mukuldk/.steam/root/compatibilitytools.d";
  };

  # environment.systemPackages = [
  #   (pkgs.symlinkJoin {
  #     name = "ghostty-nvidia";
  #     paths = [ inputs.ghostty.packages.${pkgs.stdenv.hostPlatform.system}.default ];
  #     nativeBuildInputs = [ pkgs.makeWrapper ];
  #     postBuild = ''
  #       wrapProgram $out/bin/ghostty \
  #         --set __NV_PRIME_RENDER_OFFLOAD 1 \
  #         --set __NV_PRIME_RENDER_OFFLOAD_PROVIDER NVIDIA-G0 \
  #         --set __GLX_VENDOR_LIBRARY_NAME nvidia \
  #         --set __VK_LAYER_NV_optimus NVIDIA_only
  #     '';
  #   })
  # ];


  # FLAKE: Generated from flakes
  # IMP: Rerndering Ghostty with nvidia for better optimisation on shreaders.
  environment.systemPackages = [
    (pkgs.symlinkJoin {
      name = "ghostty-nvidia";
      paths = [ inputs.ghostty.packages.${pkgs.stdenv.hostPlatform.system}.default ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/ghostty \
          --set __NV_PRIME_RENDER_OFFLOAD 1 \
          --set __NV_PRIME_RENDER_OFFLOAD_PROVIDER NVIDIA-G0 \
          --set __GLX_VENDOR_LIBRARY_NAME nvidia \
          --set __EGL_VENDOR_LIBRARY_FILENAMES /run/opengl-driver/share/glvnd/egl_vendor.d/10_nvidia.json \
          --set __VK_LAYER_NV_optimus NVIDIA_only
      '';
    })
  ];

}

/* G: command avialable
  ------------------------
        nvidia-offload <game>
        nvidia-offload <cmd>
        gamemodrun  <cmd>
        mangohud <cmd>
        gamescope <cmd>

   # hardware.graphics.extraPackages32 = with pkgs.pkgsi686Linux; [
   #   ocl-icd
   #   opencl-headers
   # ];
*/


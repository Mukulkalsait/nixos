# boot_and_Kernal.nix
# Y:  define the users
{ config, pkgs, ... }: {

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 8; # Keep Recent 8 Entries.
  boot.loader.efi.canTouchEfiVariables = true;
  # boot.loader.systemd-boot.editor = false; # optional: hide editor

  boot.kernelPackages = pkgs.linuxPackages_latest; # latest Kernal Pkg. 

  boot.extraModulePackages = [ ];


  # Temperory for RealmiX3 Superzoom
  # boot.blacklistedKernelModules = [ "qcserial" ];

  boot.kernelModules = [
    # Y:  Enable Kernal MODULES
    "intel_rapl_common" # intel information of watteg and all
    "intel_rapl_msr"
    "thunderbolt" # thunderbolt
    "usb_storage" # usb
    "uas" # dont know
    "ec_sys" # EC fan controls.
    "ntsync" # ntsync Better for Windows Games on linux 6.14+
    # "acer_wmi_battery" DX: Kernal has DEFAULT "acer_wmi" =>  fan profile so this will now load no matter what.

  ];
  boot.kernelParams = [
    # "acpi_ec.gpe_debug=1" # Enable Kernal parameters
    "preempt=full" # Enamble PREE_MTP=LOW LETENCY FOR MUSIC PRODUCITON => PREMTP_RT 
    "i915.enable_psr=0" # for Hyprland running on mesa intel.

    # Y: we dont need zswap because we hve zram which is better for persnol systems. so NO ZSWAP
    # "zswap.enabled=1" # z-swap on
    # "zswap.compressor=lz4" # compressor type = LZ4 => best
    # "zswap.zpool=z3fold" # Efficient memory packing
    # "zswap.max_pool_percent=20" # Caps => limit 20% VVVIMP
  ];

  # Blacklist Ram Temperatur checking module. 
  # to remove errors "journalctl -b -k | grep spd5118"
  # while opening the screen.
  boot.blacklistedKernelModules = [ "spd5118" ];

}


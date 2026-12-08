# Fortnite (Easy Anti-Cheat Linux v2) on NixOS with openSUSE's signed kernel.
#
# EAC v2 needs a kernel signed by a distribution key on Epic's list, booted
# through a measured, signed chain. NixOS has no such key, so a second NixOS
# system (the same config plus the EAC settings below) is booted through
# openSUSE's chain instead:
#
#   firmware -> openSUSE shim (Microsoft-signed, trusted by our db as-is)
#            -> openSUSE grub.efi (measures into the TPM)
#            -> openSUSE kernel + signed nvidia-open -> this NixOS system
#
# No Secure Boot keys need enrolling. The files live in /boot/limine/fortnite
# and get their own firmware boot entry; `fortnite-boot` reboots into it once.
# It is not a Limine entry: booted from Limine, EAC rejects the boot chain.
{
  config,
  lib,
  pkgs,
  extendModules,
  ...
}:
let
  cfg = config.fortnite;

  suse = import ./opensuse.nix {
    inherit lib pkgs;
    inherit (pkgs)
      stdenvNoCC
      fetchurl
      rpm
      cpio
      kmod
      ;
  };

  eac = (extendModules { modules = [ { fortnite.isEacSystem = true; } ]; }).config;
  eacSystem = eac.system.build.toplevel;

  grubCfg = pkgs.writeText "fortnite-grub.cfg" ''
    set timeout=0
    menuentry "NixOS (Fortnite EAC)" {
      linux $cmdpath/vmlinuz init=${eacSystem}/init ${lib.concatStringsSep " " eac.boot.kernelParams}
      initrd $cmdpath/initrd
    }
  '';

  # Paths are relative to /boot
  bootFiles = {
    "limine/fortnite/shim.efi" = "${suse.shim}/shim.efi";
    "limine/fortnite/MokManager.efi" = "${suse.shim}/MokManager.efi";
    "limine/fortnite/grub.efi" = "${suse.grub}/grub.efi";
    "limine/fortnite/grub.cfg" = grubCfg;
    "limine/fortnite/vmlinuz" = "${eac.system.build.kernel}/${eac.system.boot.loader.kernelFile}";
    "limine/fortnite/initrd" = "${eac.system.build.initialRamdisk}/${eac.system.boot.loader.initrdFile}";
  };

  entryLabel = "Fortnite (openSUSE EAC)";
  loaderPath = "\\limine\\fortnite\\shim.efi";

  fortnite-boot = pkgs.writeShellApplication {
    name = "fortnite-boot";
    runtimeInputs = with pkgs; [
      coreutils
      gnugrep
      gnused
      efibootmgr
      util-linux
      systemd
    ];
    text = ''
      # Reboot once into the Fortnite system. The next normal reboot goes back to Limine.
      [ "$(id -u)" = 0 ] || exec sudo "$0" "$@"
      die() { echo "fortnite-boot: $*" >&2; exit 1; }
      # Match the label as plain text (it contains parentheses)
      find_entry() {
        efibootmgr | grep -F "* ${entryLabel}	" | grep -oE "^Boot[0-9A-F]{4}" | head -n1 | cut -c5-
      }

      [ -f /boot/limine/fortnite/shim.efi ] || die "/boot/limine/fortnite is missing (run nixos-rebuild boot/switch)"

      num=$(find_entry)
      if [ -z "$num" ]; then
        # First run: add a firmware entry without touching BootOrder
        part=$(findmnt -no SOURCE /boot)
        disk=/dev/$(lsblk -no PKNAME "$part")
        partnum=$(cat "/sys/class/block/$(basename "$part")/partition")
        echo "Creating firmware entry '${entryLabel}' on $disk partition $partnum"
        efibootmgr --quiet --create-only --disk "$disk" --part "$partnum" \
          --label "${entryLabel}" --loader '${loaderPath}' || die "could not create the firmware entry"
        num=$(find_entry)
        [ -n "$num" ] || die "firmware entry did not stick"
      fi

      efibootmgr --quiet --bootnext "$num" || die "could not set BootNext"
      efibootmgr | grep -qx "BootNext: $num" || die "BootNext did not stick"
      echo "Rebooting into NixOS (Fortnite EAC)..."
      systemctl reboot
    '';
  };
in
{
  options.fortnite = {
    enable = lib.mkEnableOption "a second boot entry that can play Fortnite";
    isEacSystem = lib.mkOption {
      type = lib.types.bool;
      default = false;
      internal = true;
      description = "Set in the openSUSE-kernel system built by this module.";
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      # Things both systems need
      {
        # Epic's EAC installer puts easyanticheat_eos in /usr/local/bin and its
        # units in /usr/lib/systemd/system. The binary runs through nix-ld.
        systemd.tmpfiles.rules = [
          "d /usr/local/bin 0755 root root -"
          "d /usr/lib/systemd/system/sockets.target.d 0755 root root -"
        ];

        # In both, so you can reboot into Fortnite again from the Fortnite system
        environment.systemPackages = [ fortnite-boot ];
      }

      (lib.mkIf (!cfg.isEacSystem) {
        assertions = [
          {
            assertion = config.boot.loader.limine.enable;
            message = "fortnite: the boot files are installed through Limine's additionalFiles.";
          }
        ];

        # Copied byte-for-byte: re-signing with our sbctl keys would break the openSUSE chain
        boot.loader.limine.additionalFiles = bootFiles;
        boot.loader.limine.secureBoot.signAdditionalFiles.skip = builtins.attrNames bootFiles;

        # Switching to this system while booted into the Fortnite one would load
        # our NVIDIA userspace on top of openSUSE's older kernel module, and
        # nothing using the GPU starts. `boot` is fine: it only updates /boot.
        system.preSwitchChecks.notBootedIntoFortnite = ''
          case "$2" in
            switch | test)
              case "$(readlink /run/booted-system)" in
                *-fortnite-eac-*)
                  echo "Booted into the Fortnite system: use 'nixos-rebuild boot' instead of '$2', then reboot." >&2
                  exit 1
                  ;;
              esac
              ;;
          esac
        '';
      })

      (lib.mkIf cfg.isEacSystem {
        system.nixos.tags = [ "fortnite-eac" ];

        boot.kernelPackages = lib.mkForce suse.linuxPackages;
        boot.kernelPatches = lib.mkForce [ ];
        # Only signed modules load, and nvidia comes from openSUSE's signed package
        boot.extraModulePackages = lib.mkForce [ suse.nvidiaModules ];
        hardware.nvidia.package = lib.mkForce suse.nvidia;
        hardware.nvidia.nvidiaSettings = lib.mkForce false;

        # EAC Linux v2 requirements (BPF LSM, lockdown, signed modules, IOMMU, no kexec)
        security.lsm = lib.mkForce [
          "landlock"
          "lockdown"
          "yama"
          "integrity"
          "bpf"
        ];
        boot.kernelParams = [
          "lockdown=integrity"
          "module.sig_enforce=1"
          "iommu.passthrough=0"
          # EAC checks for this literally, even on AMD (where it is ignored)
          "intel_iommu=on"
          "sysctl.kernel.kexec_load_disabled=1"
        ];
        boot.kernel.sysctl."kernel.kexec_load_disabled" = 1;
      })
    ]
  );
}

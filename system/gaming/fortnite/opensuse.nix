# openSUSE Tumbleweed's prebuilt, signed boot chain, unpacked verbatim:
#
#   firmware -> shim (signed by Microsoft, already trusted by our db)
#            -> grub.efi (signed by openSUSE, measures into the TPM)
#            -> vmlinuz + modules (signed by openSUSE)
#
# Easy Anti-Cheat Linux v2 only accepts kernels signed by a distribution key
# on Epic's list, so nothing here may be rebuilt, patched or re-signed.
#
# Everything comes from one dated openSUSE history snapshot, because the live
# Tumbleweed repo deletes superseded RPMs. To update: pick a newer snapshot
# where kernel-default and nvidia-open-driver-G06-signed-kmp-default match,
# bump the versions and hashes below, and set nvidiaVersion to the kmp's
# driver version.
{
  lib,
  pkgs,
  stdenvNoCC,
  fetchurl,
  rpm,
  cpio,
  kmod,
}:
let
  snapshot = "https://download.opensuse.org/history/20261204/tumbleweed/repo/oss";

  kernelVersion = "7.3.7";
  kernelRelease = "1";
  modDirVersion = "${kernelVersion}-${kernelRelease}-default";
  nvidiaVersion = "580.196.11";

  unpackRpm =
    {
      name,
      url,
      hash,
      install,
    }:
    stdenvNoCC.mkDerivation {
      inherit name;
      src = fetchurl { inherit url hash; };
      nativeBuildInputs = [
        rpm
        cpio
        kmod
      ];
      dontConfigure = true;
      dontBuild = true;
      # Fixup would strip or patch the signed binaries
      dontFixup = true;
      unpackPhase = ''
        rpm2cpio "$src" | cpio -idm --quiet
      '';
      installPhase = install;
    };

  shim = unpackRpm {
    name = "opensuse-shim-16.1";
    url = "${snapshot}/x86_64/shim-16.1-4.2.x86_64.rpm";
    hash = "sha256-MzjEV2ecSBuI6AcM5yF9ns49SjWQy0Sk51z9ogOBuVw=";
    # shim.efi is the Microsoft-signed one; it trusts openSUSE's key built into it
    install = ''
      mkdir -p $out
      cp usr/share/efi/x86_64/{shim.efi,MokManager.efi} $out/
    '';
  };

  grub = unpackRpm {
    name = "opensuse-grub2-x86_64-efi-2.16";
    url = "${snapshot}/noarch/grub2-x86_64-efi-2.16-6.1.noarch.rpm";
    hash = "sha256-f5UXcUOju+46wl8z9iczk2R0REMboTW+3DeXZYzhB64=";
    # Signed standalone image; reads grub.cfg from the directory it was loaded from
    install = ''
      mkdir -p $out
      cp usr/share/grub2/x86_64-efi/grub.efi $out/
    '';
  };

  kernel = import ./kernel.nix {
    inherit
      lib
      unpackRpm
      kernelVersion
      modDirVersion
      ;
    url = "${snapshot}/x86_64/kernel-default-${kernelVersion}-${kernelRelease}.1.x86_64.rpm";
    hash = "sha256-rzTrJPPTmngeekJbvsuPhP4r0C8mvjOgWnUcUka3lNA=";
  };

  # lib/modules/<ver>/updates/nvidia*.ko.zst, signed by openSUSE. Turing and newer only.
  nvidiaModules = unpackRpm {
    name = "opensuse-nvidia-open-kmp-${nvidiaVersion}-k${modDirVersion}";
    url = "${snapshot}/x86_64/nvidia-open-driver-G06-signed-kmp-default-${nvidiaVersion}_k${kernelVersion}_${kernelRelease}-1.1.x86_64.rpm";
    hash = "sha256-zyYYDi40oWhf5ICtWqxvYB0RMoIDsCSils1oOC0HBnU=";
    install = ''
      mkdir -p $out/lib/modules/${modDirVersion}
      cp -a usr/lib/modules/${modDirVersion}/updates $out/lib/modules/${modDirVersion}/
      # nixpkgs' module aggregator appends a .ko.cer for each out-of-tree module
      find $out/lib/modules/${modDirVersion}/updates -name '*.ko*' -exec sh -c 'touch "''${1%.ko*}.ko.cer"' _ {} \;
    '';
  };

  # NVIDIA userspace at exactly the version the signed modules were built for.
  # nixpkgs builds kernel modules in passthru.open, so swap in the signed ones.
  # NVIDIA never tagged nvidia-settings/persistenced for this version, so leave them out.
  nvidia =
    (pkgs.linuxPackages.nvidiaPackages.mkDriver {
      version = nvidiaVersion;
      sha256_64bit = "sha256-/8mehS0xzA0B0kajU3TI/xgDW0rbMo6tTNBu+HjaxX4=";
      # Never fetched (.open is replaced), but non-null so the GSP firmware is extracted
      openSha256 = lib.fakeHash;
      useSettings = false;
      usePersistenced = false;
    }).overrideAttrs
      (old: {
        passthru = old.passthru // {
          open = nvidiaModules;
        };
      });
in
{
  inherit
    shim
    grub
    kernel
    nvidia
    nvidiaModules
    ;

  linuxPackages = lib.makeExtensible (_: {
    inherit kernel;
    inherit (pkgs) stdenv;
    kernelAtLeast = lib.versionAtLeast kernel.version;
    kernelOlder = lib.versionOlder kernel.version;
    # Only so option defaults that read nvidiaPackages still evaluate
    inherit (pkgs.linuxPackages) nvidiaPackages;
  });
}

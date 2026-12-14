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
# Tumbleweed repo deletes superseded RPMs. To update: pick a newer snapshot,
# then bump the versions and hashes below.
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
in
{
  inherit
    shim
    grub
    kernel
    ;

  linuxPackages = lib.makeExtensible (_: {
    inherit kernel;
    inherit (pkgs) stdenv;
    kernelAtLeast = lib.versionAtLeast kernel.version;
    kernelOlder = lib.versionOlder kernel.version;
  });
}

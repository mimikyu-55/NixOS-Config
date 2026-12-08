# openSUSE's prebuilt kernel-default, in the shape NixOS expects from
# boot.kernelPackages.kernel. vmlinuz and every module keep openSUSE's
# signatures; the only additions are depmod index files and an empty
# modules.cer (nixpkgs' module aggregator expects one) next to them.
# Same approach as github:nonetrix/nix-cachyos-kernel-eac.
{
  lib,
  unpackRpm,
  kernelVersion,
  modDirVersion,
  url,
  hash,
}:
let
  drv = unpackRpm {
    name = "opensuse-kernel-default-${modDirVersion}";
    inherit url hash;
    install = ''
      mkdir -p $out/lib/modules
      cp -a usr/lib/modules/${modDirVersion} $out/lib/modules/
      # rpm runs depmod at install time; NixOS' initrd builder needs the index
      depmod -b "$out" ${modDirVersion}
      touch $out/lib/modules/${modDirVersion}/modules.cer
      ln -s lib/modules/${modDirVersion}/vmlinuz $out/bzImage
    '';
  };

  # Read at evaluation time (import-from-derivation), so bumping the kernel
  # needs no vendored copy of its config.
  configText = builtins.readFile "${drv}/lib/modules/${modDirVersion}/config";
  configAttrs = builtins.listToAttrs (
    lib.concatMap (
      line:
      let
        m = builtins.match "CONFIG_([^=]+)=(.*)" line;
      in
      lib.optional (m != null) (lib.nameValuePair (builtins.elemAt m 0) (builtins.elemAt m 1))
    ) (lib.splitString "\n" configText)
  );
in
drv.overrideAttrs (
  final: old: {
    # Only passthru changes, so this is the same store path as drv
    passthru = (old.passthru or { }) // {
      version = kernelVersion;
      inherit modDirVersion;
      baseVersion = kernelVersion;
      kernelOlder = lib.versionOlder kernelVersion;
      kernelAtLeast = lib.versionAtLeast kernelVersion;
      target = "bzImage";
      buildDTBs = false;
      # All three are set in openSUSE's config (EFI_STUB, IP_NF_MATCH_RPFILTER, IA32_EMULATION)
      features = {
        efiBootStub = true;
        netfilterRPFilter = true;
        ia32Emulation = true;
      };
      configfile = "${drv}/lib/modules/${modDirVersion}/config";
      config = rec {
        isSet = attr: configAttrs ? ${attr};
        getValue = attr: configAttrs.${attr} or null;
        isYes = attr: getValue attr == "y";
        isNo = attr: getValue attr == "n";
        isModule = attr: getValue attr == "m";
        isEnabled = attr: isModule attr || isYes attr;
        isDisabled = attr: !(isSet attr) || isNo attr;
      };
      # A patched kernel would be unsigned and fail EAC, so refuse instead of rebuilding
      override =
        args:
        if (args.kernelPatches or [ ]) != [ ] then
          throw "The openSUSE EAC kernel is a prebuilt signed binary; boot.kernelPatches must be empty."
        else
          final.finalPackage;
    };
  }
)

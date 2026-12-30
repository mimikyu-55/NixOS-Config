{ ... }:
{
boot.loader.limine.secureBoot.enable = true;

# Unlock the disk with the TPM, falls back to the passphrase
boot.initrd.luks.devices."cryptroot".crypttabExtraOpts = [ "tpm2-device=auto" ];
}
{ ... }:
{
  # Games and media partition (label "library"), in the space the old Windows
  # install used. Its games/ and media/ folders are bind-mounted to
  # /mnt/games and /mnt/media. nofail: still boot if it is missing.
  fileSystems."/mnt/.library" = {
    device = "/dev/disk/by-uuid/312a6931-c1b0-4a06-bf9d-5ec597b116bb";
    fsType = "ext4";
    options = [
      "nofail"
      "noatime"
    ];
  };

  fileSystems."/mnt/games" = {
    device = "/mnt/.library/games";
    fsType = "none";
    options = [
      "bind"
      "nofail"
    ];
    depends = [ "/mnt/.library" ];
  };

  fileSystems."/mnt/media" = {
    device = "/mnt/.library/media";
    fsType = "none";
    options = [
      "bind"
      "nofail"
    ];
    depends = [ "/mnt/.library" ];
  };
}

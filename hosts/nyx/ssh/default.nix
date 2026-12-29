{ ... }:
{
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };

  users.users.mimikyu.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEuDBzbHOXIodzXzyotmTaqSPfeowQ1QQIAdgj4RDsfi mimikyu@hermes"
  ];
}
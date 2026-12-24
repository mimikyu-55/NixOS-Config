{ ... }:
{
  systemd.tmpfiles.rules = [
    "d /var/lib/gluetun 0700 root root -"
  ];

  virtualisation.oci-containers = {
    containers.gluetun = {
      image = "qmcgaw/gluetun:v3.41.3";
      environmentFiles = [ "/var/lib/gluetun/proton.env" ];
      environment = {
        TZ = "Europe/London";
        VPN_SERVICE_PROVIDER = "protonvpn";
        VPN_TYPE = "wireguard";
        PORT_FORWARD_ONLY = "on";
        VPN_PORT_FORWARDING = "on";
        VPN_PORT_FORWARDING_UP_COMMAND = "/bin/sh -c 'wget -O- --retry-connrefused --post-data \"json={\\\"listen_port\\\":{{PORTS}}}\" http://127.0.0.1:8080/api/v2/app/setPreferences 2>&1'";
        SERVER_COUNTRIES = "United Kingdom";
      };
      ports = [
        "127.0.0.1:8080:8080"
      ];
      extraOptions = [
        "--cap-add=NET_ADMIN"
        "--device=/dev/net/tun:/dev/net/tun"
      ];
    };
  };
}

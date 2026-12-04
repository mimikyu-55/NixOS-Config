{ lib, pkgs, ... }:
let
  # Each profile is a Proton WireGuard config (account.protonvpn.com -> Downloads -> WireGuard).
  # The repo is public, so every config value (key, server, addresses) lives in
  # ~/.config/protonvpn/env (outside the repo, one KEY=value per line) and is
  # substituted in at activation. See the variable names used in `profile` below.
  profile = name: var: autoconnect: {
    connection = {
      id = name;
      type = "wireguard";
      interface-name = "pvpn-${name}";
      autoconnect = lib.boolToString autoconnect; # toggle with `nmcli connection up/down <name>`
    };
    wireguard.private-key = "\$${var}_PRIVATE_KEY";
    "wireguard-peer.\$${var}_PEER_PUBLIC_KEY" = {
      endpoint = "\$${var}_ENDPOINT";
      allowed-ips = "0.0.0.0/0;::/0;";
      persistent-keepalive = "25";
    };
    ipv4 = {
      method = "manual";
      address1 = "\$${var}_ADDRESS4";
      dns = "\$${var}_DNS4;";
      dns-priority = "-1";
    };
    ipv6 = {
      method = "manual";
      address1 = "\$${var}_ADDRESS6";
      dns = "\$${var}_DNS6;";
      dns-priority = "-1";
    };
  };

  vpn2Killswitch = pkgs.writeShellApplication {
    name = "vpn2-killswitch";
    runtimeInputs = [
      pkgs.networkmanager
      pkgs.nftables
      pkgs.gnugrep
      pkgs.coreutils
    ];
    text = ''
      # NetworkManager dispatcher: $1 = interface, $2 = action; CONNECTION_ID is set.
      # The profiles share an address and server, so only one can be up at a time:
      # bringing either up takes the other down.
      case "''${CONNECTION_ID:-}:''${2:-}" in
        gaming:up)
          nmcli connection down vpn2 &>/dev/null || true
          ;;
        vpn2:up)
          nmcli connection down gaming &>/dev/null || true
          # The endpoint is a secret, so read it from the env file rather than the repo.
          endpoint=$(grep -m1 "^VPN2_ENDPOINT=" /home/ollie/.config/protonvpn/env | cut -d= -f2-)
          host=''${endpoint%:*}
          port=''${endpoint##*:}
          nft delete table inet vpn2_killswitch 2>/dev/null || true
          nft -f - <<EOF
      table inet vpn2_killswitch {
        chain output {
          type filter hook output priority 0; policy accept;
          oifname "lo" accept
          oifname "pvpn-vpn2" accept
          ip daddr $host udp dport $port accept
          udp sport 68 udp dport 67 accept
          meta l4proto ipv6-icmp accept
          ip daddr { 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16, 169.254.0.0/16 } accept
          ip6 daddr { fc00::/7, fe80::/10 } accept
          drop
        }
      }
      EOF
          ;;
        vpn2:down)
          nft delete table inet vpn2_killswitch 2>/dev/null || true
          ;;
      esac
    '';
  };
in
{
  # Needed for a full-tunnel WireGuard VPN
  networking.firewall.checkReversePath = false;

  environment.systemPackages = [ pkgs.wireguard-tools ];

  # Kill switch for vpn2: while the profile is up, drop everything that does not leave
  # through the tunnel (or go to the WireGuard endpoint, the LAN or DHCP). `nmcli connection
  # down vpn2` removes it again; if the tunnel dies the table stays and traffic is blocked.
  # Stuck without internet: `sudo nft delete table inet vpn2_killswitch`.
  networking.networkmanager.dispatcherScripts = [
    {
      type = "basic";
      source = lib.getExe vpn2Killswitch;
    }
  ];

  environment.shellAliases = {
    vpn-gaming = "nmcli connection down vpn2 &>/dev/null; nmcli connection up gaming";
    vpn-2 = "nmcli connection down gaming &>/dev/null; nmcli connection up vpn2";
    vpn-off = "nmcli connection down gaming &>/dev/null; nmcli connection down vpn2 &>/dev/null; echo vpn off";
    vpn-status = "nmcli -t -f NAME,DEVICE connection show --active | grep pvpn || echo 'no vpn active'";
  };

  # Create an empty file if it is missing so the ensure-profiles unit does not fail.
  systemd.tmpfiles.rules = [ "f /home/ollie/.config/protonvpn/env 0600 ollie users -" ];

  networking.networkmanager.ensureProfiles = {
    environmentFiles = [ "/home/ollie/.config/protonvpn/env" ];
    profiles = {
      gaming = profile "gaming" "GAMING" true; # connects at boot
      vpn2 = profile "vpn2" "VPN2" false;
    };
  };
}

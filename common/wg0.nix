{
  pkgs,
  config,
  libs,
  ...
}: {
  networking.wireguard.interfaces.wg0 = {
    ips = ["10.0.0.2/24"];
    listenPort = 51820;
    privateKeyFile = "/home/joke/privatekey";

    peers = [
      {
        publicKey = "1i6fEQiE/T4Zgrlps54b810socTal52qacg3ejihwWY=";
        allowedIPs = ["10.0.0.1/32"];
      }
    ];
  };

  networking.firewall.allowedUDPPorts = [51820];
}

# Tailscale client: joins the tailnet (our Headscale). Tailscale SSH is opt-in: it bypasses sshd and authorized_keys.
{
  config,
  lib,
  ...
}:
let
  cfg = config.services.tailscaleClient;
in
{
  options.services.tailscaleClient = {
    enable = lib.mkEnableOption "Tailscale client (joins the tailnet)";

    ssh = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Accept Tailscale SSH connections from other tailnet nodes.";
    };

    loginServer = lib.mkOption {
      type = lib.types.str;
      default = "https://headscale.lab.gastrodon.io";
      description = "Control server the node logs in to.";
    };

    lab = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Reach the lab over the tailnet: accept the subnet router's routes and split DNS for gastrodon.io. Off for hosts on the LAN.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.tailscale = {
      enable = true;
      openFirewall = true;
      authKeyFile = config.passage.secrets.TAILSCALE_AUTH_KEY.path;
      # Loose rp_filter, so replies from routed subnets are not dropped.
      useRoutingFeatures = lib.mkIf cfg.lab "client";
      extraUpFlags = [ "--login-server=${cfg.loginServer}" ];
      # On the LAN, DNS is blocky via DHCP (EVA-551); off it, Headscale's split DNS sends gastrodon.io to blocky over the router.
      # The operator logs in and out without sudo.
      extraSetFlags = [
        "--accept-dns=${lib.boolToString cfg.lab}"
        "--accept-routes=${lib.boolToString cfg.lab}"
        "--ssh=${lib.boolToString cfg.ssh}"
        "--operator=${config.identity.username}"
      ];
    };

    passage.secrets.TAILSCALE_AUTH_KEY.restartUnits = [ "tailscaled-autoconnect.service" ];

    # Skipped until passage-sync has put the key on disk.
    systemd.services.tailscaled-autoconnect.unitConfig.ConditionFileNotEmpty =
      config.passage.secrets.TAILSCALE_AUTH_KEY.path;
  };
}

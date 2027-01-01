{
  config,
  ...
}:
let
  fqdn = "photos.${domain}";
  domain = config.networking.domain;
  port = toString config.services.immich.port;
in
{
  sops = {
    secrets."immich/smtppass" = { };
  };

  services = {
    caddy.hosts.${fqdn} = {
      reverseProxies."http://${fqdn}:${port}" = { };
    };

    immich = {
      enable = true;
      port = 8093;
      host = "::1";
      machine-learning.environment = {
        "MPLCONFIGDIR" = "${config.services.immich.mediaLocation}/matplotlib";
        "HF_HOME" = "${config.services.immich.mediaLocation}/huggingface";
      };
      settings = {
        newVersionCheck.enabled = false;
        server.externalDomain = "https://${fqdn}";
        notifications = {
          smtp = {
            enabled = true;
            from = "immich@${domain}";
            replyTo = "immich@${domain}";
            transport = {
              ignoreCert = false;
              host = "mail.${domain}";
              port = 465;
              secure = true;
              username = "immich@${domain}";
              password = {
                _secret = config.sops.secrets."immich/smtppass".path;
              };
            };
          };
        };
      };
    };
  };
}

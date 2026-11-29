{
  pkgs,
  config,
  ...
}:
let
  domain = config.networking.domain;
  rootName = config.users.users.root.name;
  authorizedKeys = config.environment.etc."ssh/authorized_keys.d/${rootName}".source;
  ssh = pkgs.runCommand "ssh" { } ''
    mkdir -p "$out"
    ln -s ${authorizedKeys} "$out"/ssh
  '';
in
{
  services = {
    caddy = {
      enable = true;
      hosts = {
        "*.${domain}" = {
          extraConfig = ''
            redir * https://${domain}/ temporary
          '';
        };
        "drasl.${domain}" = {
          reverseProxies."https://[fd64::3]" = {
            hostHeader = "drasl.${domain}";
            serverName = "drasl.${domain}";
          };
        };
        "options.${domain}" = {
          rootDirs.manual.dir = "${config.system.build.manual.manualHTML}/share/doc/nixos";
          fileServers = [ { } ];
          index = "/options.html";
        };
        "torrent.${domain}" = {
          reverseProxies."https://[fd64::3]" = {
            hostHeader = "torrent.${domain}";
            serverName = "torrent.${domain}";
          };
        };
        ${domain} = {
          rootDirs = {
            "/var/lib/caddy/www" = { };
            "ssh" = {
              paths = [ "/ssh" ];
              dir = "${ssh}";
            };
          };
          fileServers = [
            { }
            {
              browse = true;
              paths = [ "/files/*" ];
            }
          ];
          extraConfig = ''
            redir /files /files/ permanent
            redir /private /private/ permanent
            redir /tv https://download.teamviewer.com/download/TeamViewerQS_x64.exe temporary
            redir /fb https://fritz.david-w.eu:22524/ temporary
            redir /omao https://omao.david-w.eu:40555/ temporary
            redir /servfail-update https://codeberg.org/ungeskriptet/nix-config/src/branch/master/pkgs/servfail-update/servfail-update.sh temporary
          '';
        };
      };
      virtualHosts = {
        "https://${domain}".extraConfig = ''
          handle_path /private/* {
            basic_auth {
              david $2b$05$9l2gtUS.pMa6brsBOfUl7eGOwVtifl0dbcEpg4mcr6CsG2Fk4Aqxi
            }
            root * /var/lib/caddy/private
            file_server browse
          }
        '';
      };
    };
  };
}

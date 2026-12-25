{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.nix-config.ssh;
  usersfile = config.security.pam.services.sshd.rules.auth.oath.settings.usersfile;
in
{
  options.nix-config.ssh = {
    totp = {
      enable = lib.mkEnableOption "SSH with TOTP auth";
    };
  };
  # oathtool -v -d 6 --totp $(openssl rand -hex 16)
  config = lib.mkIf cfg.totp.enable {
    services = {
      openssh = {
        settings = {
          PasswordAuthentication = true;
          KbdInteractiveAuthentication = true;
        };
      };
    };
    security = {
      pam.services = {
        sshd = {
          oathAuth = true;
        };
      };
    };
    sops = {
      secrets."ssh/totp" = { };
      templates."users.oath" = {
        owner = config.users.rootUser;
        content = ''
          HOTP/T30/6 ${config.users.userName} - ${config.sops.placeholder."ssh/totp"}
        '';
      };
    };
    systemd.services.totp-setup = {
      description = "TOTP setup";
      wantedBy = [ "multi-user.target" ];
      path = with pkgs; [ coreutils ];
      serviceConfig = {
        Type = "oneshot";
        UMask = "077";
        RemainsAfterExit = true;
      };
      restartTriggers = [ config.sops.templates."users.oath".path ];
      script = ''
        set -euo pipefail
        declare -- IFS=$' \t\n'
        read -a newfile < ${config.sops.templates."users.oath".path}
        read -a curfile < ${usersfile}
        if [[ "''${newfile[3]}" != "''${curfile[3]}" ]]; then
          cp ${config.sops.templates."users.oath".path} ${usersfile}
          chmod 600 ${usersfile}
        fi
      '';
    };
  };
}

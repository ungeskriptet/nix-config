{ lib, config, ... }:
let
  domain = config.networking.domain;
  mkSources =
    mergedName: sources:
    (lib.mapAttrs (
      name:
      {
        url,
        extraFilters ? [ ],
      }:
      {
        inherit url;
        type = "feed";
        filters = [
          "unseen"
          "includesourcetitle"
          "includelink"
          "embedimage"
        ]
        ++ extraFilters;
      }
    ) sources)
    // {
      ${mergedName} = {
        type = "merge";
        sources = lib.mapAttrsToList (name: _: name) sources;
      };
    };
in
{
  services = {
    goeland = {
      enable = true;
      schedule = "hourly";
      settings = {
        loglevel = "info";
        email = {
          host = "mail.${domain}";
          port = 465;
          username = "goeland@${domain}";
          encryption = "ssl";
          authentication = "plain";
          include-header = true;
          include-title = true;
          include-footer = false;
        };
        sources = mkSources "merged" {
          # keep-sorted start block=yes
          asahi.url = "https://asahilinux.org/blog/index.xml";
          browsery.url = "https://biskupova.televiziastb.sk/browsery_rss.php";
          calyxos.url = "https://calyxos.org/feed.xml";
          cccEvents.url = "https://events.ccc.de/feed";
          codeberg.url = "https://blog.codeberg.org/feeds/all.atom.xml";
          collabora.url = "https://www.collabora.com/feed";
          fdroid.url = "https://f-droid.org/feed.xml";
          fexEmu.url = "https://fex-emu.com/feed.xml";
          flathubNewApps.url = "https://flathub.org/api/v2/feed/new";
          fosdem.url = "https://fosdem.org/rss.xml";
          gnome.url = "https://release.gnome.org/atom.xml";
          gnomeTwig.url = "https://thisweek.gnome.org/index.xml";
          haiku.url = "https://www.haiku-os.org/index.xml";
          halalBeef.url = "https://halal-beef.github.io/steakhouse/index.xml";
          haveibeenpwned.url = "https://haveibeenpwned.com/feed/breaches";
          heiseSecurity.url = "https://www.heise.de/security/Alerts/feed.xml";
          letsEncrypt.url = "https://letsencrypt.org/feed.xml";
          limob.url = "https://linmob.net/feed.xml";
          lineageos.url = "https://lineageos.org/feed.xml";
          lineageosHudson.url = "https://github.com/LineageOS/hudson/commits/main/lineage-build-targets.atom";
          maemoLeste.url = "https://maemo-leste.github.io/feeds/all.atom.xml";
          nixosAnnouncements.url = "https://nixos.org/blog/announcements-rss.xml";
          nixosNews.url = "https://nixos.org/blog/newsletters-rss.xml";
          nixosStories.url = "https://nixos.org/blog/stories-rss.xml";
          nixosUnstable = {
            url = "https://github.com/NixOS/nixpkgs/commits/nixos-unstable.atom";
            extraFilters = [ "digest" ];
          };
          nura.url = "https://nura.eco/blog/feed.atom";
          nuraEdge.url = "https://nura.eco/edge/feed.atom";
          olTelevision.url = "https://tv.ol-worldwi.de/atom.xml";
          ownYourPhone.url = "https://www.ownyourphone.org/en/rss.xml";
          phoronix.url = "https://www.phoronix.com/rss.php";
          phosh.url = "https://phosh.mobi/posts/index.xml";
          phoshEv.url = "https://ev.phosh.mobi/index.xml";
          plasma.url = "https://blogs.kde.org/index.xml";
          plasmaMobile.url = "https://plasma-mobile.org/index.xml";
          projectOutfox.url = "https://projectoutfox.com/feed";
          reactos.url = "https://reactos.org/index.xml";
          servfail.url = "https://servfail.network/devlog/atom/";
          stalwart.url = "https://stalw.art/blog/rss.xml";
          unterschleissheim.url = "https://www.unterschleissheim.de/pressemitteilungen/rss.xml";
          vcfb.url = "https://vcfb.de/rss.xml";
          xkcd.url = "https://xkcd.com/atom.xml";
          # keep-sorted end
        };
        pipes = {
          default = {
            source = "merged";
            destination = "email";
            email_from = "Goeland <goeland@${domain}>";
            email_to = [ "rss@${domain}" ];
          };
        };
      };
    };
  };

  systemd.services.goeland = {
    environment = {
      GOELAND_EMAIL_PASSWORD_FILE = "%d/smtppass";
    };
    serviceConfig.LoadCredential = [ "smtppass:${config.sops.secrets."goeland/smtppass".path}" ];
  };

  sops.secrets = {
    "goeland/smtppass".owner = "root";
  };
}

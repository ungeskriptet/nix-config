{ config, ... }:
let
  cfg = config.nix-config.firefox;
  removeRoundness = ''
    /* Remove Nova roundness 🐈 */
    * {
      --tab-border-radius: var(--border-radius-xsmall) !important;
      --popup-border-radius: var(--border-radius-xsmall) !important;
      --button-border-radius: var(--border-radius-xsmall) !important;
      --input-border-radius: var(--border-radius-xsmall) !important;
      --card-border-radius: var(--border-radius-xsmall) !important;
      --card-border-radius-compact: var(--border-radius-xsmall) !important;
      --panel-menuitem-border-radius: var(--border-radius-xsmall) !important;

      /* These can alternatively all be replaced from `--border-radius-circle` */
      --badge-border-radius: var(--border-radius-xsmall) !important;
      --input-search-border-radius: var(--border-radius-xsmall) !important;
      --page-nav-button-border-radius: var(--border-radius-xsmall) !important;
      --page-nav-button-border-radius-focused: var(--border-radius-xsmall) !important;
    }

    .findbar-textbox,
    .findbar-closebutton,
    .findbar-find-previous,
    .findbar-find-next {
      border-radius: var(--border-radius-xsmall) !important;
    }
  '';
in
{
  programs.firefox.profiles.${cfg.defaultProfile} = {
    userChrome = ''
      /*
       * Hide "This connection is not secure" message
       */
      #PopupAutoComplete > richlistbox > richlistitem[originaltype="insecureWarning"],
      #PopupAutoComplete[resultstyles="insecureWarning"] {
        visibility: collapse;
      }
    ''
    + removeRoundness;
    userContent = removeRoundness;
  };
}

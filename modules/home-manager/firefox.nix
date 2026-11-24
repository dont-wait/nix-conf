{ pkgs, lib, inputs, ... }:

{
  programs.firefox = {
    enable = true;
    # NOTE: only pin `configPath` on Linux, never unconditionally. Overriding it
    # for every platform forced macOS onto the Linux path, which is why Firefox
    # kept opening a different/empty profile after rebuilds. macOS keeps the
    # module default ("Library/Application Support/Firefox"), where the profile
    # name "default" maps to Profiles/default (the real profile with
    # bookmarks/history/extensions).
    #
    # On Linux the module default changed to ".config/mozilla/firefox" (Firefox's
    # new XDG layout). Firefox still uses ~/.mozilla/firefox when that directory
    # already exists, so taking the new default made home-manager write the
    # profile to the XDG path and drop the old ~/.mozilla/firefox/profiles.ini.
    # Firefox then found no profiles.ini and started a brand-new empty profile.
    # Stay on the legacy path so the existing profile keeps being managed.
    configPath = lib.mkIf pkgs.stdenv.isLinux ".mozilla/firefox";
    profiles.default = {

      search.engines = {
        "Nix Packages" = {
          urls = [{
            template = "https://search.nixos.org/packages";
            params = [
              { name = "type"; value = "packages"; }
              { name = "query"; value = "{searchTerms}"; }
            ];
          }];

          icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
          definedAliases = [ "@np" ];
        };
      };
      search.force = true;

      settings = {
        "extensions.pocket.enabled" = false;
        "dom.security.https_only_mode" = false;
        "browser.download.panel.shown" = true;
        "identity.fxaccounts.enabled" = true;
        "signon.rememberSignons" = false;
        "browser.theme.toolbar-theme" = 1;
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
        # Firefox built-in VPN button (off by default, rolled out via Nimbus)
        "browser.ipProtection.enabled" = true;
        "layout.css.devPixelsPerPx" = "1.0";
      };
      userChrome = ''
        /* Menu button */
        #PanelUI-button {
          -moz-box-ordinal-group: 0 !important;
          order: -2 !important;
          margin: 2px !important;
          display: none !important;
        }

        /* Window control buttons (min, resize and close) */
        .titlebar-buttonbox-container {
          display: none !important;
          margin-right: 12px !important;
        }

        /* Page back and foward buttons */
        #back-button,
        #forward-button
        {
          display: none !important
        }

        /* Hide reload button */
        #stop-reload-button {
          display: none !important;
        }

        /* Extension name inside URL bar */
        #identity-box.extensionPage #identity-icon-label {
          visibility: collapse !important
        }

        /* All tabs (v-like) button */
        #alltabs-button {
          display: none !important
        }

        /* URL bar icons */
        #identity-permission-box,
        #star-button-box,
        #identity-icon-box,
        #picture-in-picture-button,
        #tracking-protection-icon-container,
        #reader-mode-button,
        #translations-button
        {
          display: none !important
        }

        /* "This time search with:..." */
        #urlbar .search-one-offs {
          display: none !important
        }

        /* Firefox VPN button: keep it visible (id unverified, check in Browser Toolbox) */
        #ipprotection-button:not([hidden]) {
          display: -moz-box !important;
        }

        /* --- ~END~ element visibility section --- */

        /* Navbar size calc */
        :root{
        --tab-min-width: 140px;
        --tab-max-width: 400px;
        --3tab-border-radius: 6px !important; /*  Tab border radius -- Changes the tabs rounding  *//*  Default: 6px  */
        --NavbarWidth: 43; /*  Default values: 36 - 43  */
        --TabsHeight: 36; /*  Minimum: 30  *//*  Default: 36  */
        --TabsBorder: 8; /*  Doesnt do anything on small layout  *//*  Default: 8  */
        --NavbarHeightSmall: calc(var(--TabsHeight) + var(--TabsBorder))  /*  Only on small layout  *//*  Default: calc(var(--TabsHeight) + var(--TabsBorder))  *//*  Default as a number: 44  */}


        @media screen and (min-width:1325px)    /*  Only the tabs space will grow from here  */
        {:root #nav-bar{margin-top: calc(var(--TabsHeight) * -1px - var(--TabsBorder) * 1px)!important; height: calc(var(--TabsHeight) * 1px + var(--TabsBorder) * 1px)} #TabsToolbar{margin-left: calc(1325px / 100 * var(--NavbarWidth)) !important} #nav-bar{margin-right: calc(100vw - calc(1325px / 100 * var(--NavbarWidth))) !important; vertical-align: center !important} #urlbar-container{min-width: 0px !important;  flex: auto !important} toolbarspring{display: none !important}}

        @media screen and (min-width:950px) and (max-width:1324px)    /*  Both the tabs space and the navbar will grow  */
        {:root #nav-bar{margin-top: calc(var(--TabsHeight) * -1px - var(--TabsBorder) * 1px) !important; height: calc(var(--TabsHeight) * 1px + var(--TabsBorder) * 1px)} #TabsToolbar{margin-left: calc(var(--NavbarWidth) * 1vw) !important} #nav-bar{margin-right: calc(100vw - calc(var(--NavbarWidth) * 1vw)) !important; vertical-align: center !important} #urlbar-container{min-width: 0px !important;  flex: auto !important} toolbarspring{display: none !important} #TabsToolbar, #nav-bar{transition: margin-top .25s !important}}

        @media screen and (max-width:949px)    /*  The window is not enough wide for a one line layout */
        {:root #nav-bar{padding: 0 5px 0 5px!important; height: calc(var(--NavbarHeightSmall) * 1px) !important} toolbarspring{display: none !important;} #TabsToolbar, #nav-bar{transition: margin-top .25s !important}}
        #nav-bar, #PersonalToolbar{background-color: #0000 !important;background-image: none !important; box-shadow: none !important} #nav-bar{margin-left: 3px;} .tab-background, .tab-stack { min-height: calc(var(--TabsHeight) * 1px) !important}

        /*  Removes urlbar border/background  */
        #urlbar-background {
          border: none !important;
          outline: none !important;
          transition: .15s !important;
        }

        /*  Urlbar: square, styled like the tabs  */
        :root {
            --urlbar-container-radius: 0px !important;
            --urlbar-toolbar-radius: 0px !important;
            --toolbarbutton-border-radius: 0px !important;
        }

        /* surfaces: bar, expanded dropdown, result rows, search-mode button */
        #urlbar-background,
        #urlbar[breakout][breakout-extend] > #urlbar-background,
        #urlbar-searchmode-switcher,
        .urlbarView-row,
        .urlbarView-row-inner {
            border-radius: 0 !important;
        }

        /* idle: flat, faint underline */
        #urlbar:not([focused]):not([breakout-extend]) > #urlbar-background {
            box-shadow: inset 0 -1px 0 color-mix(in srgb, var(--tab-accent) 25%, transparent) !important;
        }

        /* hover: tint like a hovered tab */
        #urlbar:hover:not([focused]) > #urlbar-background {
            background: color-mix(in srgb, var(--tab-accent) 7%, transparent) !important;
        }

        /* focused / open: same look as the selected tab */
        #urlbar[focused] > #urlbar-background,
        #urlbar[breakout][breakout-extend] > #urlbar-background {
            background: color-mix(in srgb, var(--tab-accent) 14%, var(--toolbar-bgcolor, #1e1e2e)) !important;
            outline: 1px solid var(--tab-accent) !important;
            outline-offset: -1px !important;
            box-shadow: 0 0 10px color-mix(in srgb, var(--tab-accent) 35%, transparent) !important;
        }

        /* search-mode button: flat, accent on hover */
        #urlbar-searchmode-switcher {
            transition: background .2s ease !important;
        }
        #urlbar-searchmode-switcher:hover {
            background: color-mix(in srgb, var(--tab-accent) 18%, transparent) !important;
        }

        /* dropdown rows: accent highlight on selection */
        .urlbarView-row[selected] > .urlbarView-row-inner,
        .urlbarView-row:hover > .urlbarView-row-inner {
            background: color-mix(in srgb, var(--tab-accent) 16%, transparent) !important;
        }

        /*  Removes the background from the urlbar while not in use  */
        #urlbar:not(:hover):not([focused]):not([breakout][breakout-extend]) > #urlbar-background {
            background: #0000 !important;
        }

        /*  Removes annoying border  */
        #navigator-toolbox {
            border: none !important
        }

        /* Fades window while not in focus */
        #navigator-toolbox-background:-moz-window-inactive {
          filter: contrast(90%)
        }

        /* Remove fullscreen warning border */
        #fullscreen-warning {
          border: none !important;
          background: -moz-Dialog !important;
        }



        /* tabs */
        :root { --tab-accent: #89b4fa; } /* catppuccin blue; try #cba6f7 (mauve) or #a6e3a1 (green) */

        .tabbrowser-tab:not(:hover):not([selected], [multiselected]) {
            transition: .5s !important;
            filter: opacity(50%) !important;
        }

        #TabsToolbar #firefox-view-button[open] > .toolbarbutton-icon, .tabbrowser-tab:is([selected], [multiselected]) {
            background: none !important;
            filter: none !important;
            & .tab-background {
                background: color-mix(in srgb, var(--tab-accent) 14%, transparent) !important;
                box-shadow: 0 0 10px color-mix(in srgb, var(--tab-accent) 35%, transparent) !important;
                /*border-bottom: 2px solid AccentColor !important;*/
                border-bottom-right-radius: 0 !important;
                border-bottom-left-radius: 0 !important;
                /* focused tab: rectangular border instead of rounded */
                border-radius: 0 !important;
                outline: 1px solid var(--tab-accent) !important;
                outline-offset: -1px !important;
            }
        }

        .tabbrowser-tab:hover:not([selected]) .tab-background {
            background: color-mix(in srgb, var(--tab-accent) 7%, transparent) !important;
            border-radius: 0 !important;
        }

        /* focused tab: accent-colored bold title */
        .tabbrowser-tab:is([selected], [visuallyselected]) {
            --tab-selected-textcolor: var(--tab-accent) !important;
            color: var(--tab-accent) !important;
        }
        .tabbrowser-tab:is([selected], [visuallyselected]) .tab-label,
        .tabbrowser-tab:is([selected], [visuallyselected]) .tab-text {
            color: var(--tab-accent) !important;
            font-weight: 600 !important;
        }

        /* no rounded corners on any tab */
        :root { --tab-border-radius: 0px !important; --3tab-border-radius: 0px !important; }
        .tabbrowser-tab,
        .tab-background,
        .tab-stack,
        .tab-content {
            border-radius: 0 !important;
        }

        /* focused tab keeps a fixed width; other tabs shrink/grow normally */
        .tabbrowser-tab[selected]:not([pinned]) {
            flex: none !important;
            width: 200px !important;
            min-width: 200px !important;
            max-width: 200px !important;
        }

        /* tab animations (colors/opacity only, no size changes) */
        .tabbrowser-tab .tab-background {
            transition: background .25s ease, outline-color .25s ease, box-shadow .25s ease !important;
        }
        .tabbrowser-tab .tab-label {
            transition: color .25s ease !important;
        }
        .tabbrowser-tab:hover:not([selected]) .tab-label {
            color: var(--tab-accent) !important;
        }
        .tabbrowser-tab[selected] .tab-close-button {
            transition: opacity .2s ease, transform .2s ease !important;
        }
        .tabbrowser-tab[selected] .tab-close-button:hover {
            transform: rotate(90deg) !important;
        }

        /* remove gap after pinned tabs */
        #tabbrowser-tabs[haspinnedtabs]:not([positionpinnedtabs])
          > #tabbrowser-arrowscrollbox
          > .tabbrowser-tab:nth-child(1 of :not([pinned], [hidden])) { margin-inline-start: 0 !important; }


        /* show favicon when media is playing but tab is hovered */
        .tab-icon-image:not([pinned]) { opacity: 1 !important; }

        /* Makes the speaker icon to always appear if the tab is playing (not only on hover) */
        .tab-icon-overlay:not([crashed]),
        .tab-icon-overlay[pinned][crashed][selected] {

          top: 5px !important;
          z-index: 1 !important;

          padding: 1.5px !important;
          inset-inline-end: -8px !important;
          width: 16px !important; height: 16px !important;

          border-radius: 10px !important;
        } 

        .tabbrowser-tab:not([image]) .tab-icon-overlay:not([pinned], [sharing], [crashed]) {

          top: 0 !important;

          padding: 0 !important;
          margin-inline-end: 5.5px !important;
          inset-inline-end: 0 !important;

        }

        /* style and position speaker icon */
        .tab-icon-overlay:not([sharing], [crashed]):is([soundplaying], [muted], [activemedia-blocked]) {

          stroke: transparent !important;
          background: transparent !important;
          opacity: 1 !important; fill-opacity: 0.8 !important;

          color: currentColor !important;

          stroke: var(--toolbar-bgcolor) !important;
          background-color: var(--toolbar-bgcolor) !important;

          margin-right: 15px !important;
        } 


        /*  Tabs close button: only the focused tab shows the x  */
        .tabbrowser-tab:not([selected]) .tab-close-button {
            display: none !important;
        }
        .tabbrowser-tab[selected] .tab-close-button {
            display: -moz-box !important;
            opacity: 70% !important;
            background: none !important;
            cursor: pointer;
            transition: 0.3s !important;
        }
        .tabbrowser-tab[selected] .tab-close-button:hover {
            opacity: 100% !important;
        }
      '';
    };
  };
}

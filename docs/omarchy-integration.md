# Omarchy integration notes

## Web apps do not open in OmaBrowse (Omarchy 4.6)

Omarchy's web app launcher, `bin/omarchy-launch-webapp`, decides whether the
default browser can take `--app=<url>` by matching the name of its desktop
file against a fixed list: chromium, google-chrome, brave, microsoft-edge,
opera, vivaldi and helium. OmaBrowse installs as `omabrowse.desktop`, which
matches none of them, so the launcher falls back to looking for Chrome or
Chromium and, finding neither, shows "Web apps need a Chromium-based browser".
The browser is never started. Ordinary launches use `omarchy-launch-browser`,
which has no such list, so everything else works.

Confirmed on Omarchy 4.6.0rc3. The list is still in the `quattro` branch:
<https://github.com/omacom/omarchy/blob/quattro/bin/omarchy-launch-webapp>

Upstream already has the same report for another Chromium fork and an open
fix that judges the browser by its desktop entry instead of its name:

- Issue: <https://github.com/omacom/omarchy/issues/21549>
- Pull request: <https://github.com/omacom/omarchy/pull/17985>

Plan: report OmaBrowse on that issue rather than renaming the launcher file.
Until it lands, a user can work around it by naming the launcher
`helium-omabrowse.desktop` and setting it as the default browser.

## App icon follows the theme

Omarchy 4.6 draws app icons from templates in the theme's colours. An icon
set is a directory of `<icon name>.svg.tpl` files, where `<icon name>` is the
`Icon=` of the desktop entry. `omarchy-theme-set-icons` fills the `{{ icon_* }}`
tokens from the current theme and links the result over the packaged icon in
`~/.local/share/icons/hicolor/scalable/apps/`. The roles come from
`bin/omarchy-theme-icon-palette`:

| Token | Role |
|---|---|
| `icon_main`, `icon_main_end` | the accent and the far end of its gradient |
| `icon_mark` | the second hue: violet, else amber, else the most vivid colour |
| `icon_paper` | the lightest neutral |
| `icon_body` | the background |
| `icon_edge` | outlines, a muted mix of body and foreground |
| `icon_ink` | text and fine detail |
| `icon_shadow` | the hard shadow under every piece |
| `icon_contrast`, `icon_red`, `icon_orange` | extras |

Two sets ship: `papercraft` (default, flat shapes with one hard shadow) and
`arcade` (16 by 16 pixel grid of 28 unit squares). Browser examples:

- <https://github.com/omacom/omarchy/blob/quattro/icons/papercraft/chromium.svg.tpl>
- <https://github.com/omacom/omarchy/blob/quattro/icons/arcade/chromium.svg.tpl>
- <https://github.com/omacom/omarchy/blob/quattro/icons/papercraft/omarchy-browser.svg.tpl>
- <https://github.com/omacom/omarchy/blob/quattro/icons/papercraft/brave-desktop.svg.tpl>

Two-tone examples using main and mark together:

- <https://github.com/omacom/omarchy/blob/quattro/icons/papercraft/omacut.svg.tpl>
- <https://github.com/omacom/omarchy/blob/quattro/icons/papercraft/hype.svg.tpl>
- <https://github.com/omacom/omarchy/blob/quattro/icons/arcade/omacut.svg.tpl>

OmaBrowse ships `branding/icons/<style>/omabrowse.svg.tpl` for both styles.
The frame takes the accent gradient, lighter at the top; the block is the
paper tinted with the accent, as Chromium's right segment. The desktop entry
names its icon `omabrowse`, so the theme can supply it. The local install puts
the templates in `~/.config/omarchy/icons/<style>/`, where a user's file of
the same name lays over the built-in set, and the plain logo at the top level
of `~/.local/share/icons/`, which lookups fall back to only when no theme has
the name. A package should install the plain logo as
`/usr/share/icons/hicolor/scalable/apps/omabrowse.svg` instead, and the
templates belong in Omarchy's own sets once contributed.

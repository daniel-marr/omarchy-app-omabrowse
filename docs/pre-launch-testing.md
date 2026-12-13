# Pre-launch testing

What to check before the first public release, in the order that finds the
worst problems first. Each item says how to check and what passing looks
like. Record results in the table at the end, one row per item, and file
anything that fails as an issue with the item number.

## 0. Set-up

Test on two machines, or one machine and one VM:

- **Dev machine**: the one it was built on. Finds nothing about install.
- **Clean Omarchy**: a fresh Omarchy install (or a VM) that has never had
  OmaBrowse, Helium or Chromium on it. This is the one that counts.

On each, use a fresh profile for every section unless it says otherwise:

```sh
rm -rf ~/.config/net.imput.omabrowse
```

Themes to rotate through, because they cover the corners of the palette
logic. Switch with `omarchy theme set <name>`:

| Theme | Why |
|---|---|
| Tokyo Night | dark, blue accent, rounded corners, the common case |
| Solitude | dark, grey accent, where accents fall back and icons go mono |
| Catppuccin Latte | light theme, every surface role inverts |
| Matte Black | square corners, near-black surfaces |
| A custom theme with a non-slug name | site theme must ignore it |

Never leave the test machine on a theme the user did not pick; put it back
when done.

Headless checks from this file use the remote debugging port:

```sh
~/.local/opt/omabrowse/OmaBrowse --headless=new --remote-debugging-port=9333 \
  --user-data-dir=/tmp/omabrowse-test --no-first-run about:blank &
```

## 1. Build and install from a clean clone

1.1 `git clone`, `./scripts/docker-build.sh` on the clean machine. Pass:
builds to the end with no manual steps, no files written outside the repo
and the Docker cache. Note the wall-clock time for the README.

1.2 `python3 helium-chromium/devutils/lint.py -t .` passes, and every patch in
`omarchy-patches/series` applies in order from a pristine tree with no
fuzz or offsets reported.

1.3 `./scripts/install-local.sh` with no arguments. Pass: installs to
`~/.local/opt/omabrowse`, launcher in `~/.local/bin`, desktop entry in
`~/.local/share/applications/omabrowse.desktop`, plain icon at
`~/.local/share/icons/omabrowse.svg`, templates under
`~/.config/omarchy/icons/`, and the themed icon linked at
`~/.local/share/icons/hicolor/scalable/apps/omabrowse.svg`.

1.4 Run `install-local.sh` a second time while the browser is running. Pass:
the running browser keeps working (open a new tab, play a video), the new
version directory is used on next launch, the old one is removed once no
process uses it.

1.5 Launch from the Omarchy launcher (Super+Space), from the dock, from a
terminal with `omabrowse`, and with a URL argument. Pass: a window opens on
Wayland (check `omabrowse://gpu` says Ozone platform wayland), the URL
loads, the process shows as `OmaBrowse` in `ps`.

1.6 Side by side with stock Helium installed. Pass: both launch, separate
profiles, separate launcher entries and icons, neither changes the other's
default browser setting.

1.7 `omarchy default browser omabrowse`, then open a link from another app
(a terminal, Signal, a PDF viewer). Pass: opens in OmaBrowse, in the
existing window as a new tab.

## 2. Branding

2.1 Window title, about page (`omabrowse://settings/help`), `omabrowse://version`,
`omabrowse://flags`, `omabrowse://credits`: product name is OmaBrowse,
version is shown, no "Helium" in user-visible text. Known and accepted:
internal identifiers, paths and the `net.imput.omabrowse` profile directory.

2.2 Search every visible string once. In Settings, type "Helium" into the
search box. Pass: no results. Open the three-dot menu, the context menus,
the first-run new tab page, a permission prompt, a download bubble, and the
crash page (`omabrowse://crash` in a tab). Pass: no Helium wording.

2.3 `omabrowse://` scheme works everywhere `chrome://` does, and `chrome://`
still redirects.

2.4 The desktop notification for a crash, if one happens, names OmaBrowse.

## 3. Theme following

For each theme in the table, with one window in the horizontal layout and
one in the vertical layout:

3.1 Colours: frame, tab strip, active tab (accent with inverted text and
icon), inactive tabs, new tab button and its press ripple, toolbar icons,
omnibox field, omnibox dropdown, three-dot menu, context menu, bookmarks
bar, side panel and its cards and header, download and permission bubbles,
find bar, infobars. Pass: every one takes its colour from the theme, no
stock blue or white left anywhere, text readable on every surface.

3.2 Live switch: with all of the above open, switch theme. Pass: everything
repaints without closing anything, within a second, no flicker to stock
colours, no crash. Switch ten times in a row.

3.3 Corners: on a rounded theme everything is rounded; on a square theme
every corner is square, including tabs, omnibox, menus, bubbles, the
window frame seam, the side panel and the Settings controls. Toggle
"Always use rounded corners" in Appearance. Pass: applies live both ways,
survives restart, and the row is hidden when no Omarchy theme is present.

3.4 Hover: hover a Settings card row, a menu item, a toolbar button, a tab.
Pass: visible against the surface it sits on, text still readable.

3.5 Default favicon on tabs with no icon follows the accent on inactive tabs
and the inverted colour on the active tab.

3.6 No theme: on a machine without Omarchy (or with the state directory
moved aside), the browser is stock Helium: stock colours, rounded corners,
Helium's own corners row in Settings, no site theme toggle.

## 4. Internal pages

Open each on a dark and a light theme, rounded and square:

Settings (every section, including Appearance and behaviour, Privacy and
security, OmaBrowse services), History, Downloads, Bookmarks, Extensions
and shortcuts, Password manager, New tab, Flags, Version, Credits,
Components, Crashes, Policy, About, the profile picker
(`--profile-directory` or Manage profiles).

4.1 Page background, cards, raised surfaces, outlines, text, links and
accents match Settings. Flags matches Settings: page-coloured toolbar,
raised search field, experiments in a card, dividers, hover tint.

4.2 Every page has space below its last card (overscroll), including
Appearance.

4.3 Dropdown menus open on the card colour; their options are readable.

4.4 Search fields, buttons, inputs, nav items and layout preview tiles
follow the corner setting.

4.5 Layout preview tiles in Appearance draw in theme colours.

4.6 Flags: every permalink starts with `#omabrowse-` or a Chromium name,
none with `#helium-`. Setting a flag and restarting keeps it.

## 5. Site theme

5.1 omarchy.org: open it. Pass: within a second of load the page is in the
desktop theme (check `document.documentElement.dataset.theme` in DevTools).
Switch theme. Pass: the page wipes to the new theme. Switch to a theme with
a custom name. Pass: the page keeps its last theme.

5.2 Active tab favicon on omarchy.org is drawn in the page background
colour while the tab is in front, and in the brand colour when another tab
is in front.

5.3 Turn off "Make omarchy.org and omabrowse.com follow the desktop theme".
Pass: reloading the page gives the site's own default, switching theme
does nothing to it. Turn it back on. Pass: next load follows again.

5.4 omabrowse.com, once it serves the `html[data-theme]` rules and
`/brand/omabrowse-logo.svg`: same checks as 5.1 and 5.2. Until then, test
with a local HTTPS stand-in and `--host-resolver-rules="MAP omabrowse.com
127.0.0.1" --ignore-certificate-errors`.

5.5 Any other site: `dataset.theme` is undefined and localStorage has no
`omarchy-site-theme` key. Subframes on omarchy.org are not touched.

5.6 Reduced motion on (`gsettings set org.gnome.desktop.interface
gtk-enable-animations false` or the equivalent): switch has no wipe.

## 6. Network and privacy

Fresh profile. Capture every host the browser contacts:

```sh
omabrowse --log-net-log=/tmp/netlog.json --net-log-capture-mode=Default
# browse for ten minutes, open Settings, Extensions, a few sites, then quit
grep -o '"host":"[^"]*"' /tmp/netlog.json | sort | uniq -c | sort -rn
```

6.1 Idle for ten minutes on the new tab page. Pass: no host contacted other
than the four toggled fetches below, and nothing at `*.imput.net`,
`*.helium.*`, Google's update servers beyond component updates, or any
crash endpoint.

6.2 Each services toggle stops its fetch. Turn off one at a time, restart,
repeat the capture. Expected hosts per toggle:

| Toggle | Host |
|---|---|
| Extensions | `clients2.google.com`, `chromewebstore.googleapis.com` |
| Component updates | `update.googleapis.com`, `edgedl.me.gvt1.com` |
| Spell-check dictionaries | `redirector.gvt1.com` |
| Ad-block filter lists | `raw.githubusercontent.com` |

The master toggle off stops all four.

6.3 Self-hosted services address: point it at a helium-services instance
(see `docs/self-hosted-services.md`). Pass: the four fetches go to that
host only, extensions still install and update, dictionaries still
download, filter lists still refresh. An invalid address is rejected with
the validation message.

6.4 Crash reporting, default build (no upload address): the setting is
absent from Settings, `omabrowse://crashes` shows no upload controls, and
after a forced crash (`omabrowse://crash`) nothing is uploaded and no
dialog asks.

6.5 Crash reporting, build with an address: setting present, default "Ask
after a crash", the dialog appears once after a crash, "Send automatically"
and "Disabled" behave as named, and a report arrives at the server with
product OmaBrowse.

6.6 No update check: no request to any update endpoint for the browser
itself, and no "update available" UI anywhere.

6.7 First run: no onboarding, no consent screen, no "services updated"
notice, lands on the new tab page.

## 7. Browser functionality

7.1 Install an extension from the Chrome Web Store, use it, check it
updates (Extensions page, Update button). Install an unpacked extension.

7.2 uBlock Origin blocks on a known ad-heavy page; its filter lists show a
recent update time in its dashboard; Helium's annoyance and unbreak lists
are present.

7.3 Spell check underlines a misspelling in a textarea; a second language
can be added and its dictionary downloads.

7.4 DRM: a Netflix, Spotify web or Prime Video page plays (Widevine arrives
through component updates, so allow a minute on a fresh profile).

7.5 Video: YouTube 4K plays smoothly; `omabrowse://media-internals` shows
hardware decode in use on a machine with a supported GPU.

7.6 Downloads, print to PDF, zoom, find in page, reader mode, picture in
picture, fullscreen video, screen share in a video call (PipeWire portal
dialog appears), microphone and camera permission prompts, notifications
permission, clipboard, drag a link into the tab strip, drag a file onto a
page.

7.7 Incognito window from the launcher action and from the menu.

7.8 `!bangs` work in the omnibox offline (`!w test`), with no network
request for the list.

7.9 Memory saver: the setting and its tab-freezing control behave as
labelled; a frozen tab resumes when activated.

7.10 Web app mode: `omabrowse --app=https://example.com` opens a window
without browser chrome, themed, with the site's icon.

7.11 Vertical layout, zen mode, pinned sidebar, centred and minimal location
bar, progress bar: each still works and follows the theme.

7.12 Keyboard: Ctrl+T, Ctrl+W, Ctrl+Shift+T, Ctrl+L, Ctrl+Tab, Alt+Left,
F11, Ctrl+Shift+N, Ctrl+H, Ctrl+J, Ctrl+Shift+B.

7.13 Fractional scaling (1.25, 1.5, 2) and a second monitor at a different
scale: sharp text, correct window placement, no blurry icons.

## 8. Omarchy integration

8.1 Launcher shows OmaBrowse with the themed icon. Switch theme: icon
follows. Switch icon set to Arcade, then Original: pixel icon, then the
plain gradient logo. Back to Papercraft.

8.2 Dock and window switcher show the same icon for a running window
(app id matches the desktop entry).

8.3 Light theme: icon reads correctly (frame darker than the block).

8.4 Web apps: with OmaBrowse as default browser and no Chrome or Chromium
installed, launching a web app shows the known notice. This is the open
upstream issue; confirm the README's known issues text matches what the
user sees. With Chromium installed, confirm web apps open in Chromium, not
in OmaBrowse, and nothing crashes.

8.5 `xdg-open https://example.com` and a `mailto:` link behave.

8.6 Screenshots and screen recording via Omarchy's capture bindings include
the browser window.

8.7 Notifications from a site arrive through the Omarchy notification
system.

8.8 Lock screen and resume: the browser is still responsive, media still
plays after unlock, a video call still has camera access.

## 9. Stability

9.1 Theme switch loop: a script switching themes every two seconds for
five minutes with twenty tabs open, including omarchy.org and Settings.
Pass: no crash, no leak beyond a few MB, no stuck colours.

9.2 Open and close fifty windows; close the last window while a theme
switch is in progress; quit while omarchy.org is open. Pass: no crash on
exit, nothing in `coredumpctl list` for OmaBrowse.

9.3 A hundred tabs, then quit and relaunch with session restore. Note peak
memory and start time against stock Helium on the same machine.

9.4 Sleep and resume with video playing; network drop and reconnect.

9.5 GPU process kill (`omabrowse://gpucrash`) and renderer kill
(`omabrowse://crash` in one tab): the browser recovers, theme intact.

## 10. Upgrade and removal

10.1 Install over a previous local install with the profile populated.
Pass: profile, extensions, settings and flags all kept.

10.2 Removal: delete `~/.local/opt/omabrowse*`, `~/.local/bin/omabrowse`,
the desktop entry, the icon and templates. Pass: nothing else left, stock
Helium unaffected, the Omarchy icon link disappears on the next icon draw.

## 11. Repository and package

11.1 README is accurate against the build just tested: every claim in it
is something checked above, the install commands work verbatim on the
clean machine.

11.2 No secrets, tokens or personal paths in the repo (`git grep -n
"/home/"`, `git grep -n -i "token"`).

11.3 LICENSE and NOTICE cover everything shipped; `omabrowse://credits`
loads and lists Helium and ungoogled-chromium.

11.4 Helium leftovers decided: `package/`, `.github/workflows/`,
`docs/omarchy-survey.md` either removed or adapted. Actions on the public
repo either disabled or green.

11.5 Unit tests that the patches add compile and pass (`omarchy_theme_unittest`,
the supplier tests).

11.6 PKGBUILD (when it exists): builds from a release tarball, installs
the plain icon to `/usr/share/icons/hicolor/scalable/apps/omabrowse.svg`,
the desktop entry to `/usr/share/applications/`, and the templates where
Omarchy's sets live; `pacman -R` leaves no file behind; `namcap` clean.

## 12. Sign-off

Ready to publish when every item in sections 1, 2, 3, 5, 6 and 8 passes on
the clean machine, section 7 has no regression against stock Helium, and
section 9 has no crash. Anything else open goes into the README's known
issues before the push.

| Item | Machine | Theme | Result | Notes / issue |
|---|---|---|---|---|
| | | | | |

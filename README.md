# OmaBrowse

A web browser for [Omarchy](https://omarchy.org/). OmaBrowse is a fork of
[Helium](https://github.com/imputnet/helium), a privacy-focused build of
[Chromium](https://www.chromium.org/), with two changes: it follows the
Omarchy theme, and its few background requests go through OmaBrowse's own
privacy proxy instead of reaching Google from your address.

## It follows the theme

Switch Omarchy themes and every open window switches with you, live.

- Colours come from the theme's `colors.toml`: background, accent, foreground
  and the rest, for the frame, tabs, toolbar, menus and side panels.
- Corners follow the theme's corner radius, down to square when the theme is
  square. A setting overrides it when you want rounded corners anyway.
- The internal pages follow too: Settings, History, Downloads, Extensions,
  Flags, Version and the others take the same surfaces and controls.
- Pages on omarchy.org and omabrowse.com take the desktop theme as well.
  This can be turned off at the end of the Behavior card in Appearance.

## It keeps Google at arm's length

Like Helium, OmaBrowse sends its few background requests through a proxy, so
Google and the filter-list publishers see the proxy's address, not yours.
OmaBrowse runs its own, OmaBrowse services at `services.omabrowse.com`.

- Extension installs and updates, component updates, spell-check
  dictionaries and ad-block filter lists go through OmaBrowse services. Each
  has its own switch under Settings, Privacy and security, OmaBrowse
  services, and you can point them at a server of your own instead; see
  [Self-hosting a services proxy](docs/self-hosted-services.md).
- !bangs are built in, so they need no network at all.
- Crash reports go to `crash.omabrowse.com`, and only if you say yes after a
  crash.
- No update checks. Updates come from the package, not the browser.
- No first-run setup, no consent screens.

What each server receives and keeps is in the
[privacy notice](PRIVACY.md).

Everything Helium removed from Chromium stays removed: no Google account
sign-in, no Safe Browsing, no telemetry, no field trials.

## Install

OmaBrowse is early. For now it is built from source; an Omarchy package is
the next step.

```sh
git clone https://github.com/daniel-marr/omarchy-app-omabrowse.git
cd omarchy-app-omabrowse
./scripts/docker-build.sh      # builds Chromium in a container; this takes hours
./scripts/install-local.sh     # installs for the current user, no root needed
```

The local install goes to `~/.local/opt/omabrowse`, with a launcher in
`~/.local/bin` and a desktop entry, and leaves a stock Helium untouched.

## How it is built

The Omarchy changes are patches on top of Helium, in `omarchy-patches/`, one
per change with its order in `series`. Helium's own patches under
`helium-chromium/` are not modified. Every Omarchy behaviour is gated on a
theme being present, so without one the browser is stock Helium.

## Known issues

- Omarchy's web app launcher does not recognise OmaBrowse as a Chromium
  browser, because it matches browsers by the name of their desktop file.
  Web apps show "Web apps need a Chromium-based browser" until that is fixed
  upstream. Tracked at
  [omacom/omarchy#21549](https://github.com/omacom/omarchy/issues/21549).

More in [docs/omarchy-integration.md](docs/omarchy-integration.md).

## Licence

OmaBrowse is distributed under the GNU General Public License v3.0. See
[`LICENSE`](LICENSE). Third-party components keep their own licences, listed in
[`NOTICE.md`](NOTICE.md).

## Credits

- Chromium, by The Chromium Authors and Google LLC.
- ungoogled-chromium, by The ungoogled-chromium Authors.
- Helium, by The Helium Authors (imput).

## Disclaimer

OmaBrowse is not affiliated with, endorsed by, or sponsored by Google LLC,
The Helium Authors, imput, or the Omarchy project. The name refers to the
desktop it is built for. It is provided as is, without warranty of any kind.

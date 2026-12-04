# Self-hosting a services proxy for OmaBrowse

OmaBrowse fetches extension installs and updates, component updates,
spell-check dictionaries and uBlock Origin filter lists through OmaBrowse
services at `https://services.omabrowse.com`. That server fetches from
Google and the filter-list publishers on the browser's behalf, so they see
the server's address instead of the user's. Each feature has its own toggle
under Settings, Privacy and security, OmaBrowse services.

The default server is a copy of Helium's
[helium-services](https://github.com/imputnet/helium-services), deployed on
Coolify from
[omarchy-app-omabrowse-services](https://github.com/daniel-marr/omarchy-app-omabrowse-services)
(see its `COOLIFY.md`). Anyone who would rather not trust it can run their
own copy, as below, and point OmaBrowse at that instead.

## What the proxy does

helium-services is a Docker Compose stack, licensed AGPL-3.0, made of:

- **nginx**: the front door. Terminates HTTPS and also serves spell-check
  dictionaries.
- **extension-proxy**: proxies extension downloads and updates from the
  Chrome Web Store.
- **ubo**: mirrors the uBlock Origin filter lists plus Helium's own filters.
- **bangs**: the `!bang` list. OmaBrowse ships this built in, so it does
  not need the proxy for bangs.
- **acme.sh**: fetches and renews a Let's Encrypt certificate.

The repository also holds a crash-report service (`svc/minidumpster`) and a
push service. Neither is part of the main compose stack. The push service
can be ignored; the crash service is covered under
[Crash reports](#crash-reports) below.

Component updates go through `/com`, which nginx forwards to Helium's
component server (`components.helium.computer`); it serves the components
Helium allows.

## Requirements

- A Linux host with Docker and Docker Compose.
- A hostname you control, such as `services.example.org`, with an `A` record
  (and `AAAA` if you have IPv6) pointing at the host.
- Ports 80 and 443 free and reachable from the internet. Port 80 is needed
  for the certificate challenge even after setup.
- An email address for Let's Encrypt expiry notices.

## Setup

1. Clone the repository on the host and copy the example environment file:

   ```sh
   git clone https://github.com/imputnet/helium-services
   cd helium-services
   cp .env.example .env
   ```

2. Edit `.env`:

   | Variable | Value |
   |---|---|
   | `SERVICES_HOSTNAME` | `services.example.org` |
   | `SSL_CERT_EMAIL` | your email address |
   | `HMAC_SECRET` | output of `openssl rand -hex 32` |
   | `PROXY_BASE_URL` | `https://services.example.org/ext/` |
   | `UBO_PROXY_BASE_URL` | `https://services.example.org/ubo/` |

3. Run the setup script. It builds the images, starts the stack, creates a
   temporary self-signed certificate so nginx can start, then obtains the
   real certificate from Let's Encrypt:

   ```sh
   ./setup.sh
   ```

4. Check that `https://services.example.org/` answers over HTTPS with a
   valid certificate.

5. In OmaBrowse, open Settings, Privacy and security, OmaBrowse services,
   and enter `https://services.example.org` under "Use your own instance of
   OmaBrowse services". Extension installs and updates, component updates,
   dictionaries and filter lists now go through your server instead of
   `services.omabrowse.com`.

## Running alongside Coolify or another reverse proxy

The stack expects to own ports 80 and 443 with its own nginx and its own
certificate handling. On a host where Traefik, Caddy or Coolify already
owns those ports you have three options, in order of least effort:

1. **Separate host.** Run it on its own small VPS without anything else in
   front. This is the path the project is built for.
2. **Different ports.** Keep the stack as is but publish nginx on other
   ports (for example `8080:80` and `8443:443` in a
   `compose.override.yml`) and have the existing proxy forward to them.
   The acme.sh HTTP-01 challenge then needs port 80 forwarded to 8080 for
   the `/.well-known/acme-challenge/` path.
3. **Behind the existing proxy.** Drop nginx's port bindings, let the
   existing proxy terminate TLS, and route to the nginx container on the
   Docker network. This works but means hand-tuning the stack's nginx to
   run behind another proxy, and disabling its acme.sh container.

## Crash reports

Crash reports are separate from the services setting above. Users do not
choose where they go: the address is fixed when OmaBrowse is built, so that
every copy of a release reports to whoever publishes it.

OmaBrowse's `flags.linux.gn` sets `https://crash.omabrowse.com/crash`, so
official builds report there. A fork should change or empty it.

- **Builds without an address** never upload. The post-crash
  dialog, the crash-reporting setting and the upload buttons on
  `omabrowse://crashes` are hidden, and crash dumps stay on the machine.
- **Builds with an address** show the "Crash reporting" setting under
  Settings, Privacy and security, OmaBrowse services. The default is "Ask
  after a crash": OmaBrowse asks before sending anything. Users can switch to
  "Send automatically" or "Disabled".

### Running the crash service

The service is `svc/minidumpster` in the helium-services repository, with
its own compose file. It needs its own hostname (for example
`crash.example.org`) behind a reverse proxy that terminates HTTPS and
overwrites `X-Forwarded-For`, since that header is used for rate limiting.

1. In `svc/minidumpster`, copy `.env.example` to `.env` and fill it in:

   | Variable | Value |
   |---|---|
   | `PUBLIC_BASE_URL` | `https://crash.example.org` |
   | `GITHUB_CLIENT_ID`, `GITHUB_CLIENT_SECRET` | a GitHub OAuth app with callback `https://crash.example.org/auth/callback` |
   | `GITHUB_ORG` | the GitHub organisation whose members may read reports |
   | `SESSION_SECRET` | output of `openssl rand -hex 32` |
   | `SYMBOL_UPLOAD_TOKEN` | output of `openssl rand -hex 32` |

   Leave `GITHUB_ARTIFACT_TOKEN` empty; its crawler fetches Helium's own CI
   builds.

2. Start it:

   ```sh
   mkdir -p data
   docker compose up -d --build
   ```

3. Check that `https://crash.example.org/` shows the sign-in page.

Reports are kept for 30 days by default (`RETENTION_DAYS`). They can hold
fragments of browser memory, so publish a privacy notice with the release
and limit who is in `GITHUB_ORG`.

### Building OmaBrowse to report there

Set the upload address in `flags.linux.gn` before building:

```gn
omabrowse_crash_upload_url="https://crash.example.org/crash"
```

The path must end in `/crash`. For a one-off test without rebuilding, the
`--custom-crash-server-url=https://crash.example.org/crash` launch flag
overrides the built-in address.

### Uploading symbols

Without symbols, reports show bare addresses. After each release build,
upload the unstripped binary for that exact version. Reports name the
product `OmaBrowse`:

```sh
zip symbols.zip out/Default/helium
curl -sS -X POST \
  -H "Authorization: Bearer $SYMBOL_UPLOAD_TOKEN" \
  --data-binary @symbols.zip \
  "https://crash.example.org/api/symbols?product=OmaBrowse&version=<version>"
```

`<version>` is the Helium version OmaBrowse is built on, shown in
`omabrowse://version` (for example `0.20.1.1`). Upload symbols before
publishing the build, so the first crash reports can be read.

The zip is about 350 MB and can take several minutes to upload. If a reverse
proxy in front of the crash service limits how long a request may take to
arrive (Traefik's default is 60 seconds), the upload fails with `Bad
Gateway`; raise that limit to around 15 minutes.

## Notes

- The compose file enables an IPv6 Docker network. On a host without IPv6,
  add a `compose.override.yml` that sets `enable_ipv6: false` on the
  default network.
- Only point OmaBrowse at OmaBrowse's server or one you run yourself.
  Whoever runs the server sees every extension, dictionary and filter-list
  request the browser makes, along with its IP address.
- For one person on a home connection the privacy gain is small if the
  server shares your home IP. It pays off on a VPS, or when several people
  share one instance.
- The stack has no database. State is the certificate directory
  (`./private/certs`) and the acme.sh volume. Back those up if you care
  about certificate continuity; otherwise `./setup.sh` can recreate
  everything.

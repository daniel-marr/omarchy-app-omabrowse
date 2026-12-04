# OmaBrowse privacy notice

<!--
Before changing this notice:
- Re-check "What gets stored" if `--accesslog` is ever added to Coolify's
  Traefik proxy configuration.
- Small businesses are often exempt from Australia's Privacy Act, but have
  someone check the wording if it applies to you or if you have users in
  Europe (GDPR).
-->

_Effective 4 December 2026_

OmaBrowse is a web browser built on Helium and Chromium, made by Think Three
Pty Ltd ("we"). This notice explains
what information leaves your computer because of OmaBrowse itself, who
receives it, and how to turn each part off.

## The short version

- OmaBrowse has no accounts, no analytics and no usage tracking.
- A few browser features (extension installs and updates, component updates,
  spell-check dictionaries and ad-blocker filter lists) go through OmaBrowse
  services, a server run by Think Three Pty Ltd. It fetches those files for you, so
  Google and the filter-list publishers see our server's address, not yours.
- Crash reports are only sent if you agree, after a crash, and are deleted
  after 30 days.
- You can turn each feature off, or use your own copy of the server instead
  of ours.

## What OmaBrowse does not collect

OmaBrowse does not collect your browsing history, the pages you visit, what
you search for, your bookmarks, passwords or form data, or any usage
statistics. There is no OmaBrowse account and no sync service. Nothing here
changes what websites themselves collect when you visit them.

## OmaBrowse services

OmaBrowse services runs at `services.omabrowse.com`. It is a copy of Helium's
open-source [helium-services](https://github.com/imputnet/helium-services),
and its source and setup are public at
[omarchy-app-omabrowse-services](https://github.com/daniel-marr/omarchy-app-omabrowse-services).

**What it is used for, and what it receives:**

| Feature | What the browser sends to OmaBrowse services | Who our server asks on your behalf |
|---|---|---|
| Extension installs and updates | The IDs and versions of your installed extensions, your browser version, operating system and processor type | The Chrome Web Store (Google) |
| Component updates | The IDs and versions of built-in components, your browser version, operating system and processor type | Helium's component server (imput) |
| Spell-check dictionaries | The language of each dictionary you add | None: the server keeps its own copy of the dictionaries |
| uBlock Origin filter lists | Which of the default filter lists to refresh | The sites that publish those lists |

Like any server you connect to, OmaBrowse services also sees your IP
address while it handles each request.

**What gets stored:** OmaBrowse services does not keep logs of these
requests. Its software only records technical errors, such as an upstream
site being unreachable. The proxy server in front of it does not keep
request logs either. It does not build a profile of you or link requests to
one another.

**What the companies behind it see:** Google, imput and the filter-list
publishers receive our server's requests, not yours. Update checks passed on to
Google can still list the extensions being updated, but they arrive from our
server's address rather than your own.

**Your choices:** in OmaBrowse, open Settings, Privacy and security,
OmaBrowse services. You can:

- turn off any of the features above, or all of them at once (they then stop
  working, and OmaBrowse makes none of these requests), or
- enter the address of your own copy of helium-services, so these requests
  go to your server instead of ours.

## Crash reports

If OmaBrowse crashes, it asks the next time you open it whether to send a
crash report to `crash.omabrowse.com`. Nothing is sent unless you agree. In
Settings, Privacy and security, OmaBrowse services, "Crash reporting", you
can change this to send reports automatically or never.

**What a crash report contains:** the OmaBrowse version, your operating
system and version, processor type, technical details about the crash, and
part of the browser's memory at the moment it crashed. Because of that last
part, a report can accidentally include fragments of what the browser was
doing, such as part of a web address or page.

**How it is used:** only to find and fix crashes.

**Who can see it:** only the OmaBrowse maintainers, who sign in to view
reports.

**How long it is kept:** 30 days, then it is deleted automatically.

**Your IP address:** used briefly to stop the server being flooded with
reports. It is not stored with the report.

Unsent crash reports stay on your computer. You can see them at
`omabrowse://crashes`.

## What still goes directly from your computer

These connections are not made by OmaBrowse services and are outside this
notice:

- the websites you visit, including your search engine and the Chrome Web
  Store website itself when you browse it;
- optional uBlock Origin filter lists you turn on yourself;
- anything an extension you install does on its own.

## Where the servers are

OmaBrowse services and the crash report server run on a server rented from
Vultr in Sydney, Australia.

## Changes

If this notice changes, the new version will be published here with a new
effective date. Changes that collect more information will be called out in
the release notes.

## Contact

OmaBrowse is run by Think Three Pty Ltd. Questions or requests about your
data: daniel@think3.co.

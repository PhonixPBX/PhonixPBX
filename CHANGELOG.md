# Changelog

All notable changes to PhonixPBX are documented in this file. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/).

## [Unreleased]

## [1.13.0] - 2026-12-05

### Changed

- The web interface is built on Tabler 1.8.1 and Tabler Icons 3.55.0. Success and warning colours are darker (the
  pending changes banner is a deeper orange), text on coloured backgrounds has more contrast, and code blocks are
  light in light mode.
- Uploads list every file below the upload box with its size and progress: under *Services → Media*, in *Dialplan →
  IVR Menus → Announcement*, the update file under *System → Firmware* and the backup and `config.xml` under *System →
  Backup/Restore*. A file that cannot be used is marked with the reason, for example an unsupported audio format or a
  rejected update, instead of an error replacing the file list or the result. Several music on hold files or IVR
  announcements can be dropped at once.
- More choice fields can be searched by typing: the *DNS provider* under *Advanced → Certificate*, the phone under
  *Ring phone* (*Services → Media* and the IVR editor) and the uploaded file under *Announcement* in the IVR editor.
  The text-to-speech *Voice* also accepts the name of a voice that is not in the list.

### Fixed

- After an upload under *Services → Media* the pending changes banner did not appear until the page was reloaded.
- After a rejected or interrupted update, *System → Firmware* shows the upload field again, so another file can be
  uploaded without reloading the page.
- After an update, the browser could keep using the cached style sheets and scripts of the previous version for up
  to an hour, which could show missing icons. They are now reloaded whenever they change.

## [1.12.1] - 2026-11-30

### Security

- The disk images, the LXC/Incus images and the container image `ghcr.io/phonixpbx/phonix` include the current
  Alpine Linux 3.24 security updates: nginx 1.30.8, OpenSSL 3.5.9-r1, libxml2 2.13.9-r5, krb5 1.22.3 and
  expat 2.11.0. nginx serves the web interface over HTTPS, so updating is recommended. The disk images also get
  Linux 6.18.65 (Raspberry Pi: 6.18.64).

## [1.12.0] - 2026-11-07

### Changed

- Several accounts at the same provider can use the same dial pattern, so each phone can call out through its own
  account: give the accounts the same pattern and, on each phone, select the other accounts under *Accounts → Phones →
  Outgoing calls → Block providers*. A provider or phone is refused only when a phone could use two providers with the
  same pattern; the message names the phone or the providers.

### Fixed

- Two providers could have dial patterns that differ only in the prefix to add or strip (for example `0|X.` and
  `49+0|X.`), and Asterisk then used only one of them. Such patterns now count as the same pattern. An existing
  configuration with them keeps working, but saving one of these providers, or a phone that may use both, asks you to
  block one of them on the phone first.
- Music on hold files uploaded or deleted under *Services → Media* while your own music on hold was already in use
  were only picked up after Asterisk restarted: callers kept hearing the old selection, and deleted files were still
  tried. Applying the change now reloads music on hold.

## [1.11.2] - 2026-11-07

### Security

- The container image `ghcr.io/phonixpbx/phonix` and the disk images are based on Alpine Linux 3.24.4, which fixes
  a crash in apk-tools on malformed package data. The OpenSSH password authentication bypass fixed in the same Alpine
  release does not affect PhonixPBX: it uses Dropbear for SSH, and the container image runs no SSH server.

## [1.11.1] - 2026-10-28

### Added

- *System → General Setup* shows the current time of the system in the saved time zone below the time zone field.

### Changed

- Placeholder text in form fields is fainter (lighter in the light theme, darker in the dark theme), so it is easier to tell apart from entered values.

### Fixed

- E-mail with SMTP authentication now works: the test message in *Services → Notifications* and the voicemail and missed
  call notifications failed with "msmtp: /etc/phonix/msmtprc: contains secrets and therefore must have no more than
  user read/write permissions". The SMTP password is now kept in a separate file; no action is needed after the
  update.

### Security

- The SMTP username in *Services → Notifications* no longer accepts line breaks or other control characters. A
  username with a line break could add commands to the mail configuration that ran on the system when a
  notification or test message was sent. A stored username with a line break is cleared on update; enter it again if
  e-mail stops working.

## [1.11.0] - 2026-10-27

### Added

- Announcements can be created from text with a text-to-speech server that offers the RestfulTTS API. Set the
  server under *Services → Media* → **Text-to-speech server**; then **Create from text** on the same page speaks an
  IVR announcement or the voicemail greeting, with a choice of voice and speed and **Listen** to check it first. In
  *Dialplan → IVR Menus* (**Announcement** tab) **Create announcement** turns the menu's recording script into its
  announcement. Scripts use `POST /api/v1/media/tts` and `GET /api/v1/tts/voices` (settings group `tts`), assistants
  the MCP tools `create_media_from_text` and `list_tts_voices`. The text is sent to that server. Configuration
  backups (`config.json`) now contain the settings group `tts`, so backups of this version cannot be restored on
  PhonixPBX 1.10 or older; older backups restore unchanged.

- Announcements can be recorded by phone: under *Services → Media* (IVR announcement or voicemail greeting) and on
  the **Announcement** tab of *Dialplan → IVR Menus*, **Record by phone** rings a SIP or IAX phone. Speak after the
  tone, press `#`, listen to the recording and press `1` to save it. The recording is stored like an uploaded file,
  and in the IVR editor it is chosen as the menu's announcement right away.

- Announcements, music on hold and the voicemail greeting can be managed through the REST API: upload a file with
  `POST /api/v1/media?kind=ivr_prompt&filename=welcome.wav` (the audio as the request body, e.g.
  `curl --data-binary @welcome.wav`), list, download and delete them under `/api/v1/media`. An IVR menu uses an
  uploaded announcement through `prompt_media_id`. MCP has the new tools `list_media` and `delete_media`. The
  manual chapter *REST API and MCP* describes the endpoints.

### Changed

- *Services → Media* is organised in tabs: **Upload**, **Record by phone** and **Create from text**, with the list of
  all files always below them. IVR announcements can now also be uploaded here, not only in the IVR editor. The
  text-to-speech server settings are at the bottom of the **Create from text** tab and folded away once a server is
  set up.

### Fixed

- Business hours ignored a time zone changed under *System → General Setup* until the next reboot and kept
  running in the previous one (usually UTC), in call routing as well as in the status on *Dialplan → Business
  Hours* and the out-of-office lamps. They now use the configured time zone as soon as it is applied. Times in
  voicemail messages and call records still follow a changed time zone only after a reboot.

## [1.10.0] - 2026-10-26

### Changed

- The ACME client lego is updated from version 4.35 to 5.5. The ACME account and the certificates under `/data/acme`
  are converted to the new layout before the first request after the update, so the existing account is kept. The
  **lego output** on *Advanced → Certificate* uses lego 5's log format. Restoring an older backup works as well: its
  ACME files are converted the same way.
- *Advanced → Certificate* is easier to read: a card at the top shows the names of the certificate in use, how many
  days it is still valid and whether it is renewed automatically, with subject, issuer and fingerprint under
  **Details**. The three ways to get a certificate are tabs below it (**Automatic (ACME)**, **Upload**,
  **Self-signed**); the tab of the current certificate is marked *active* and opens first. Uploading or creating a
  self-signed certificate warns when that turns off automatic certificates.
- *Dialplan → IVR Menus*: the edit page is split into the tabs **General**, **Announcement**, **Keys** and, for a
  saved menu, **Call flow & test**. Everything about key presses is on the **Keys** tab, including the new section
  **No or invalid input** (wait time, repeats, no key, unknown key, direct dialling). A saved menu opens on **Keys**;
  when saving fails, the tab with the error opens. **Save and stay** keeps the page open on the same tab, e.g. to
  look at the call flow right after saving.
- *PhonixPBX* in the footer of the web interface links to the project website [phonixpbx.org](https://phonixpbx.org/).
- The graphs on *Status → Summary* and *Status → Graphs* are drawn with uPlot instead of ApexCharts. The ApexCharts
  version that came with the web interface is no longer under an open source license (it is free only for
  organisations with less than USD 2 million revenue and may not be redistributed in platforms). The graphs show the
  same values; pointing at a graph shows the time and the values in the line below it, and the time axis shows whole
  seconds.
- The container image `ghcr.io/phonixpbx/phonix` is based on Alpine Linux 3.24.3.

### Fixed

- *Advanced → Certificate*: requesting a certificate over DNS-01 with the Infomaniak provider failed with
  `cannot unmarshal number into Go struct field APIResponse[string].data`, because Infomaniak changed its API. The
  newer lego client supports the current API. If a failed request left a `_acme-challenge` TXT record in your
  Infomaniak zone, delete it.
- *Advanced → Certificate*: the empty **DNS resolvers for the propagation check** field showed `1.1.1.1:53` as its
  placeholder, which looked like a stored value, so the propagation check silently used the system resolver. The
  placeholder now reads *e.g. 1.1.1.1:53*. Check that the field really contains your resolvers.

## [1.9.0] - 2026-10-25

### Added

- Every list (phones, providers, applications, call groups, IVR menus, business hours, conference rooms, media,
  manager users, administrators, API tokens, backups) can be searched as you type and is paged (25/50/100/all per
  page); the address keeps the view. *Status → Audit Log*: search over user, action and object; page links
  (25/50/100 per page) instead of Newer/Older.
- REST API: list endpoints accept `q` (search), `limit` and `offset`; the `X-Total-Count` header carries the number
  of matches.
- MCP: the `list_*` tools accept `q` (search), `limit` and `offset`, and their result carries `total`, the number of
  matches.
- *Dialplan → Call Groups*: a call group can now contain other call groups as members, next to phones. With
  *Ring all at once* all their phones ring together; with *One after another* a contained group is one step in which
  all its phones ring at once. A phone that is in several of the groups rings only once, and a group cannot contain
  itself, directly or through another group.
- *Dialplan → Call Groups*: drag the **Members** into a new order instead of removing and adding them again. With
  *One after another* this is the order in which they ring.
- *Dialplan → Business Hours*: an out-of-office key with a lamp. A phone key on the feature code of business hours
  is lit while they are closed and dark while they are open, whatever the reason (opening hours, holiday, special
  period, key or manual mode), and pressing it switches to the opposite state. On Snom phones, set up a function key
  of type **BLF** with the feature code as its number.
- *Dialplan → Business Hours*: **Special periods**, an ordered list per business hours that takes precedence over
  holidays and the weekly hours. Each period can be switched on and off, optionally applies only between two dates
  (also every year, e.g. 24.12.–02.01.), has its own destination, which may also be other business hours (e.g.
  shorter opening hours over Christmas), and can have its own feature code that switches it on and off, with a lamp
  that is lit while the period is on (BLF key on Snom phones). The first period in the list that is on and whose
  dates include today applies. Periods are switched on the list page, on the edit page, through the REST API and
  through MCP immediately, without applying the configuration. The list page shows why business hours are open or
  closed right now.
- *Dialplan → Business Hours*: **Year at a glance** on the edit page shows the next twelve months (or 24, 36, up to 60)
  as calendars, with each day coloured by what applies: the weekly hours, closed all day, a holiday or a special
  period. It shows the entries in the form, also before they are saved, and is available for new business hours too.
- *Accounts → Providers*: the list has a **Status** column with the registration state of each provider
  (e.g. *Registered*, *Rejected*), or for providers without registration and IAX providers whether they can be
  reached. It updates every 15 seconds.
- Phones can dial numbers in the international form with a leading `+` (for example `+41 44 123 45 67` from an
  address book or call list), also through click-to-call. The `+` is replaced with `00` before the dial patterns of
  the providers are matched; set **Replace a leading + with** in the card **Numbers with +** on
  *Dialplan → Transfers & Parking* to `000` with an outside line prefix `0`, to `011` in North America, or leave it
  empty to switch it off.

### Changed

- REST API and MCP: call groups have a new `members` field, the ordered list of `phone:<id>` and `callgroup:<id>`.
  `member_ids` still works for phones.
- The export to the legacy `config.xml` writes a contained call group as its phones.
- *Dialplan → Business Hours*: the edit page is organised in tabs (General, Weekly hours, Holidays, Special periods,
  Year at a glance). A tab with a wrong entry opens and is marked after saving, and `#tab-…` links open a tab directly.
  **Save and stay** saves without leaving the page and returns to the open tab.
- *Dialplan → Business Hours*: the feature code no longer switches between “Closed” and “Automatic”. It now switches
  to the opposite of the current state until the next change, at midnight at the latest, so a forgotten press never
  keeps the office open or closed over a weekend. Pressed again, it returns to “Automatic”; it also ends a permanent
  mode set on the web interface, REST API or MCP.
- Restoring a backup (*System → Backup/Restore*, `phonix backup restore`), `phonix config import` and a legacy
  import that replaces the configuration set all business hours back to **Automatic**: permanent modes and the
  state of the out-of-office key are cleared, and special periods are switched on or off as saved in the backup.
  Before, the mode of the replaced configuration could stick to restored business hours with the same number.
- The help button at the top right of each page is bigger.
- The pages of the web interface use the full width of the browser window.
- The sidebar marks the open page more clearly: a solid background, bold text and a bar on the left.
- The **Apply changes** button in the pending changes banner is dark amber instead of black.
- The top bar and the banners for pending changes and a pending reboot stay at the top while the page scrolls.
- Links in the sidebar load only the page content instead of the whole page, so switching pages is quicker.
- The web interface is built on Tabler 1.7.1: buttons, switches, small selects and some dark mode surfaces look
  slightly different, and dark mode has better contrast.
- Configuration backups (`config.json`) are now version 5 and contain the call groups in call groups and the special
  periods. Older backups are upgraded on restore; backups of this version cannot be restored on PhonixPBX 1.8 or
  older.

### Fixed

- *Accounts → Phones* and *Accounts → Providers*: the **Codecs** can now be dragged into order of preference, as
  the manual describes.
- *Services → Voicemail*: the text of the mail previews was light grey on grey and could hardly be read.

## [1.8.0] - 2026-10-21

### Changed

- OCI container (Docker, Podman): all logs (Asterisk, web interface, security monitor, nginx errors) now go only
  to the container output, read them with `docker logs -f <container>`. No log files are written in the container
  any more, and *Status → Logs* shows a notice instead. Limit the size with the log driver of the container engine
  (e.g. `--log-opt max-size=10m`).
- The log of an LXC/Incus container update is now kept in `/var/lib/phonix/update.log`, so it survives the restart into
  the new version.
- Logs are checked every 15 minutes instead of once a day and rotated at 1–2 MB, so a SIP scan can no longer fill
  the RAM with a huge security log.

### Fixed

- LXC/Incus system containers wrote every log line (Asterisk, web interface, nginx, syslog) to the host's disk. Now
  `/var/log` and `/tmp` are kept in RAM, as on the appliance; the logs are lost when the container restarts. Takes
  effect with the update and a restart of the container.

## [1.7.0] - 2026-10-18

### Changed

- *System → Firmware* refuses an update bundle whose version is not newer than the running one, right after the
  upload and before anything is written; the uploaded file is deleted. To install the same or an older version
  (recovery, test builds), use `phonix update install <file> --force` on the console.

### Fixed

- Uploading a file in *System → Firmware* and *System → Backup/Restore* now shows a progress bar; before, nothing
  visible happened until the upload had finished.

## [1.6.0] - 2026-10-18

### Added

- After a firmware update has been installed, every page shows a *Reboot required* banner with a **Reboot now**
  button until the system (or the LXC container) has been restarted into the new version.

### Changed

- *System → Firmware → Check now*: a newer release comes with a **Download** button for the update bundle of
  this board (`phonix-<version>-<board>.update`) and a **Release notes** link, instead of the address of the
  release page as plain text. The page keeps showing the last result until the version is installed.

### Fixed

- LXC containers: between installing an update and restarting the container, pages of the web interface no
  longer fail with an error (*Internal Server Error*). This takes effect for updates installed from this version
  on: when you update an LXC container from 1.5.0 or older, restart the container right after the installation.

## [1.5.0] - 2026-10-18

### Added

- On the console, `phonix update install <file>` installs an update bundle. It runs one installation at a time, also
  against an upload in *System → Firmware*.

### Changed

- *System → Firmware*: after the upload, the page shows the progress of the installation in steps (check, backup
  on LXC, install) with the elapsed time, instead of an upload field that stays at 100 %. You can leave and come
  back; the update continues in the background, and another upload is refused until it has finished. After
  *Reboot into the new firmware* the page waits for the system and then confirms that the new version runs, or
  reports that the previous version was started again.
- *System → Firmware*: rebooting and resetting to factory defaults are refused while a firmware update is being
  installed. An installation that was cut off by a crash or power loss is shown as interrupted.

### Fixed

- Installing a firmware update on a slow SD card no longer ends with an error page while the update itself
  succeeded: the installation no longer runs inside the upload request.

## [1.4.0] - 2026-10-17

### Added

- User manual in English and German, available on the PBX under `/help/` without logging in. It explains
  every page of the web interface and has a chapter for phone users with all dial codes (transfer, pickup,
  parking, voicemail, call forwarding, conference rooms).
- A help button (?) in the header of every page opens the matching chapter of the manual in a new tab, in
  German when German is your interface language and in English otherwise. Create and edit forms jump straight
  to the description of their fields. The footer and the login page link to the manual too.
- *System → Firmware → Check automatically* now works: once a day the PBX asks the update information URL
  for the newest release. When a check (daily or *Check now*) finds a newer version, *Status → Summary*
  shows a notice with a link to *System → Firmware*. Nothing is downloaded or installed automatically.
  `phonix update check` runs the check from the command line.
- REST API for AskoziaPBX configurations: `POST /api/v1/legacy/import` (preview by default,
  `?dry_run=false&mode=replace|merge` to import) and `GET /api/v1/legacy/export`. The export contains
  plaintext secrets and is refused for read-only tokens.
- When a `config.xml` on the boot partition was imported at first boot, *Status → Summary* now shows the
  import report until you dismiss it.

### Changed

- The SIP registration timers under *Advanced → SIP* now take effect: phones that ask for a registration
  interval outside *Minimum expiry*–*Maximum expiry* get the nearest limit, and phones that ask for none
  get *Default expiry*. Check the values after upgrading if your phones use unusual intervals.
- Turning off *Use DNS SRV lookups* under *Advanced → SIP* now works: providers without a port are
  contacted directly on port 5060 (TLS: 5061) instead of looking up DNS SRV records.
- Changes to the automatic blocking under *Advanced → Firewall* apply within about a minute; before, they
  needed a restart of the security monitor.

### Removed

- *Advanced → GUI Options → Always expand advanced sections*: it had no effect, since the forms show all
  fields in tabs. The value is still accepted in `config.json`.

### Fixed

- The disconnect code (*Dialplan → Transfers & Parking*, default `*0`) now ends the call; it had no effect
  before. On calls from providers only the internal phone can use it.
- Manager (AMI) users with permitted networks other than localhost can connect with the firewall enabled:
  port 5038 is now opened for those IPv4 networks (after *Apply changes*).

## [1.3.0] - 2026-10-17

### Added

- LXC/Incus/Proxmox VE system containers can be updated in place. Each release has an update
  bundle per container board (`phonix-<version>-lxc-<arch>.update`); uploading it under
  *System → Firmware* saves a configuration backup and upgrades the packages, and the new
  version starts when the container restarts. There is no automatic rollback: the page asks
  you to take a snapshot on the container host first. OCI containers are still updated by
  replacing the image. Containers created from 1.2.0 or older must be replaced once to get
  this feature.
- Click-to-call: `POST /api/v1/calls` and the MCP tool `originate_call` ring a phone and, when
  it is answered, dial a number from it with the phone's outgoing rules and caller ID. Only
  API tokens with the new *May place calls* option can use them (off by default, also on
  read-only tokens; `phonix token create --allow-calls`).
- IVR menus (Dialplan → IVR Menus): an announcement, uploaded or one of Asterisk's sounds, then
  one destination per key (0-9, `*`, `#`), such as a phone, call group, voicemail box,
  conference, another menu or business hours. Drag the options (or use the arrows) to change
  the order in which they are announced; *Write from options* turns that order into a
  recording script. Each menu sets the wait time, the repeats, where calls go when no key or
  an unknown key is pressed, and whether callers may dial extensions directly. The editor
  shows the call flow and can ring your phone to test the menu.
- Business hours (Dialplan → Business Hours): weekly opening hours with several ranges per day,
  holidays (once or every year), and a destination while open and while closed. They can be
  used as the destination of a provider's incoming route or of an IVR key. The page, the REST
  API, the MCP tool `set_business_hours_mode` and an optional feature code dialled on a phone
  switch between automatic, open and closed at once, without applying the configuration.
- Provider incoming routes can lead to IVR menus and business hours.

### Changed

- Lower memory use. Web passwords are hashed with argon2id at 19 MiB instead of 64 MiB per
  hash (existing hashes are upgraded at the next login), so the web application peaks at
  about 90 MB instead of 150 MB. nginx runs one worker process instead of one per CPU core.
  Containers now need at least 256 MB RAM (512 MB recommended) instead of 512 MB (1 GB).
- The `pc-x86` image needs a CPU with SSE2. PC Engines ALIX boards (AMD Geode) are not
  supported; move their AskoziaPBX `config.xml` to supported hardware.
- Configuration files (`config.json`, also in backups) are now version 3: they include IVR
  menus, business hours and the *May place calls* option of API tokens. Older systems refuse
  them; version 1 and 2 files are still imported.
- The AskoziaPBX `config.xml` export leaves out IVR menus, business hours and the incoming
  routes that lead to them, and lists them in the export report.

## [1.2.0] - 2026-10-14

### Added

- Status → Logs shows the logs of the web application and the security monitor
  (`/var/log/phonix/web.log`, `monitor.log`), live like the Asterisk and system logs. The MCP
  `tail_log` tool reads them too.
- The console menu can view the Asterisk, system, web application and monitor logs and
  follows them live until Ctrl-C.
- The OCI image writes the web and monitor output to `/var/log/phonix` as well as to the
  container output.
- The appliance and the LXC images announce themselves on the LAN with mDNS:
  `https://<hostname>.local/` opens the web interface, and discovery tools find it as an
  HTTPS service. It is on by default and can be turned off under System → General. The
  firewall lets mDNS through, and new self-signed certificates include the `.local` name.
- Voicemail and missed call e-mails are sent in the language of the phone, with the date
  formatted for that language and the reason of a missed call spelled out ("Busy", "No
  answer"). Phones get an *E-mail language* setting (default: the phone's language). Under
  Services → Voicemail the subject and text of both e-mails can be changed per language,
  with a preview and a reset to the built-in text.

### Changed

- The custom voicemail e-mail subject and text are kept as the texts of the default prompt
  language. Configuration files (`config.json`) are now version 2; version 1 files are
  upgraded on import.
- `/usr/libexec/phonix/notify` replaces `notify-missed-call`.

### Fixed

- Saving a call group that keeps some of its members failed with a database error
  (`UNIQUE constraint failed: callgroup_members.group_id, callgroup_members.phone_id`).

## [1.1.0] - 2026-10-14

### Added

- MCP (Model Context Protocol) server at `/api/mcp` for AI assistants such as Claude. It uses
  the API bearer tokens; read-only tokens can only use the read tools. The tools cover phones,
  providers, call groups, conferences, applications, AMI users, settings, system and Asterisk
  status, logs, and previewing and applying pending changes. The API tokens page shows an
  example client command.
- `phonix config export|import|schema` to export and import the configuration as a
  versioned `config.json`. Its JSON Schema is in `docs/config-schema.json`. Settings groups
  missing from an imported file keep their current values.
- Restoring a backup first shows a preview of its contents. Stored backups can be restored
  directly from the list.
- A restore can keep parts of the current system: the network, firewall and SSH settings
  (kept by default, so a backup from another system cannot lock you out), the web users and
  API tokens, and the TLS certificate with the ACME settings. On the command line:
  `phonix backup restore --restore-network|--keep-users|--keep-certificate`.

### Changed

- Backups contain the configuration as a versioned, schema-validated `config.json` instead
  of a copy of the database. A restore validates everything and does a dry run first, then
  replaces the configuration in one transaction and applies it right away. Backups from
  older releases restore on newer ones; backups made with 1.0.0 can no longer be restored.
- The Asterisk database is no longer part of backups. Backup files are only readable by
  the `phonix` user.
- Web sessions end if their user was replaced or their password changed, e.g. by a restore
  or a password reset on the console. Changing your own password keeps the current session.
  All users are logged out once after updating.
- The console menu shows a spinner instead of the prompt while the system reboots or shuts
  down, and ignores further input. If the system is still up after five minutes, the menu
  comes back.
- Read-only API tokens no longer get the voicemail and conference PINs.

### Fixed

- Uploading a firmware update larger than 128 MiB (e.g. on the Raspberry Pi) failed with
  "Server responded with 0 code." and nothing was installed: the upload was buffered in the
  small `/tmp` RAM disk. Uploads are now buffered on the data partition, and the web
  interface stays responsive while an update is installed. A failed upload no longer leaves
  the partial bundle on the data partition.
- Restoring a backup could leave the system broken: the database was replaced under
  running processes, a backup from a newer release failed halfway through, and media,
  TLS and ACME directories lost their permissions.
- With two backups created within the same second, removing old backups could delete the
  newer one.
- The online update check offered any release that differed from the running version, even
  an older one (e.g. 1.0.1 on a 1.1.0 development build). Versions are now compared by
  PEP 440 (release candidates, post and development releases) and only newer releases are
  offered. An update check response without a version is reported as an error.

## [1.0.0] - 2026-10-13

First release of PhonixPBX, the successor of AskoziaPBX, rebuilt on Alpine Linux 3.24,
Asterisk 22 (PJSIP), Python (FastAPI) and SQLite.

### Platforms

- Bootable disk images for Raspberry Pi (`rpi-arm64`: 3B+, 4, 5, Zero 2 W), PCs and VMs
  (`pc-amd64`, UEFI and BIOS) and `pc-x86` (BIOS, best effort), with a read-only squashfs
  root, A/B slots and automatic rollback.
- LXC/Incus/Proxmox VE system containers (`lxc-amd64`, `lxc-arm64`).
- Multi-arch OCI image `ghcr.io/phonixpbx/phonix` for Docker and Podman.
- Signed (ed25519) update bundles, uploaded in the web interface or checked online.

### Telephony

- Phones (PJSIP, IAX, external) and providers (PJSIP trunks with registration, IAX).
- Call groups, dialplan applications with server-side validation, feature codes,
  transfers and call parking.
- Voicemail with voicemail-to-email, conferencing (ConfBridge), music on hold, custom
  greetings and prompt languages.
- PJSIP transports, NAT/external IP, TLS and SRTP, RTP port range, AMI users.

### Administration

- Web interface (Tabler + htmx) with the AskoziaPBX menu structure and colours, available
  in 12 languages.
- REST API (`/api/v1`) with bearer tokens, and the `phonix` command line tool.
- Status dashboard with registrations, active calls, live logs and CPU/network graphs.
- Backup and restore of the database and media.
- TLS certificates, including ACME.
- Import of AskoziaPBX 2.x `config.xml` (dry run, replace or merge) and best-effort export
  back to the old format; a `config.xml` on the boot partition is imported at first boot.
- Console menu on tty1: show IP, set LAN IP, reset password, factory reset, reboot.
- Privilege separation: the web app runs unprivileged and root actions go through a
  whitelisted helper.

### Upgrading from nightly builds

The pre-release database migrations were squashed into a single initial revision.
Nightly installs at the latest pre-release schema are upgraded automatically; older
nightly databases must be recreated (factory reset).

[1.13.0]: https://github.com/PhonixPBX/PhonixPBX/compare/v1.12.1...v1.13.0
[1.12.1]: https://github.com/PhonixPBX/PhonixPBX/compare/v1.12.0...v1.12.1
[1.12.0]: https://github.com/PhonixPBX/PhonixPBX/compare/v1.11.2...v1.12.0
[1.11.2]: https://github.com/PhonixPBX/PhonixPBX/compare/v1.11.1...v1.11.2
[1.11.1]: https://github.com/PhonixPBX/PhonixPBX/compare/v1.11.0...v1.11.1
[1.11.0]: https://github.com/PhonixPBX/PhonixPBX/compare/v1.10.0...v1.11.0
[1.10.0]: https://github.com/PhonixPBX/PhonixPBX/compare/v1.9.0...v1.10.0
[1.9.0]: https://github.com/PhonixPBX/PhonixPBX/compare/v1.8.0...v1.9.0
[1.8.0]: https://github.com/PhonixPBX/PhonixPBX/compare/v1.7.0...v1.8.0
[1.7.0]: https://github.com/PhonixPBX/PhonixPBX/compare/v1.6.0...v1.7.0
[1.6.0]: https://github.com/PhonixPBX/PhonixPBX/compare/v1.5.0...v1.6.0
[1.5.0]: https://github.com/PhonixPBX/PhonixPBX/compare/v1.4.0...v1.5.0
[1.4.0]: https://github.com/PhonixPBX/PhonixPBX/compare/v1.3.0...v1.4.0
[1.3.0]: https://github.com/PhonixPBX/PhonixPBX/compare/v1.2.0...v1.3.0
[1.2.0]: https://github.com/PhonixPBX/PhonixPBX/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/PhonixPBX/PhonixPBX/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/PhonixPBX/PhonixPBX/releases/tag/v1.0.0

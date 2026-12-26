# ruTorrent web interface

## Current packaged version

- ruTorrent: `5.3.30`
- Upstream release: `v5.3.30`
- Package recipe: `make/pkgs/rutorrent/rutorrent.mk`
- Steward: Ircama

## Package role in this tree

This package installs the full ruTorrent web interface under `/usr/mww/rutorrent` and is designed to work with the separate `rtorrent` daemon and `rtorrent-cgi` configuration UI.

The package can install:

1. ruTorrent core only.
2. ruTorrent with official base plugins.
3. Additional bundled third-party plugins selected at build time.

## Freetz-specific customizations kept on top of upstream

The ruTorrent package in this tree is not a plain upstream copy. After unpacking the upstream release, the recipe preserves and reapplies several local customizations:

1. `conf/config.php` is patched to auto-load `freetz_config.php` for dynamic SCGI and top-directory configuration.
2. `index.php` is provided locally as a WebCFG auth gate for direct `/rutorrent/` access.
3. `rtorrent_xmlrpc_proxy.php` is provided locally to expose an authenticated XMLRPC-to-SCGI proxy.
4. Local config templates and fallback `share/settings` data are copied after the upstream files.

These customizations are intentionally preserved during upgrades.

## Build-time plugin model

The package supports official/base plugin installation plus several bundled third-party plugins, including:

- `autodl-irssi`
- `mobile`
- `chat`
- `nfo`
- `hostname`
- `filemanager` or the Freetz-enhanced `freetz-filemanager`
- `mediastream`
- `fileshare`
- `logoff`
- `pausewebui`
- `instantsearch`
- `toggle_details_button`
- `trackerstatus`

## Notes for version 5.3.30

- PHP 7.4 or later is required, so the package can no longer be used with `PHP5`.
- The local override of `php/settings.php` was dropped: the upstream file supports rTorrent 0.16.32.
- `mobile` and `trackerstatus` are now taken from the ruTorrent base plugins, which contain newer versions. The bundled third-party copies are used only when the base plugins are disabled.
- The upstream `tests` directory and other development files are not installed.
- `$httpVerifyCertificates` in `conf/config.php` is enabled by default: feeds and indexers with a self-signed or expired certificate need it set to `false`.

## Related packages

1. `rtorrent` for the daemon and libtorrent stack.
2. `rtorrent-cgi` for setup wizard, save/apply handling, and config editors.
3. `php` and `httpd-webcfg` for serving the UI.

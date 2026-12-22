# Changelog

## 1.3.2-ha.3

- Security: serde_json, cookie and url updated to versions without known vulnerabilities.
- Smaller image on plain Alpine, without the tools the app does not use; it is scanned before
  every release.

## 1.3.2-ha.2

- Fixed: the browser's password manager wrote the Home Assistant user name in the search box,
  hiding every device.

## 1.3.2-ha.1

- First version as a Home Assistant app, with Tasmota Derust 1.3.2.

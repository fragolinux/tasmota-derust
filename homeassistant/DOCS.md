# Tasmota Derust

## Installation

1. *Settings > Apps > App store*, menu ⋮ > *Repositories*, add
   `https://github.com/fragolinux/tasmota-derust`.
2. Install **Tasmota Derust**, start it and turn on *Show in sidebar*.

With the Mosquitto broker app there is nothing to configure. With another broker, fill in the
MQTT options.

## Options

| Option | |
|---|---|
| Read-only | On by default: nothing is switched, changed or upgraded. Turn it off and restart the app to send commands. |
| MQTT broker, port, user, password | Only for a broker other than the Mosquitto app. |
| FullTopic patterns, single devices | Devices on a custom FullTopic that don't publish `tasmota/discovery`. |

## Notes

- Home Assistant takes care of login and HTTPS. No port is opened: the page answers only to
  Home Assistant.
- **Find…** offers the network of the Home Assistant machine; type another range if the devices
  are elsewhere.
- **Enable MQTT** offers this machine's address as the broker. Without a password it sends the
  one this app uses: type the devices' own user and password if they have one.
- *Open web UI* opens the device's own address: it works at home or through a VPN.

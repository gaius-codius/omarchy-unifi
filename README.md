# omarchy-unifi

Check your UniFi network from the Omarchy bar. Click the icon to find offline
or impaired devices, see connected clients, and browse device details. The
plugin only reads from your controller; it never changes its configuration.

Tested with a UDM Pro running UniFi Network 10.6.101, 11.0.99 and 11.1.61, with manual
checks across three Omarchy themes including one light theme.

## Screenshots

<p align="center">
  <img src="docs/images/unifi-overview.png" alt="UniFi network overview in the Omarchy bar panel" width="31%">
  <img src="docs/images/unifi-devices.png" alt="Searchable UniFi devices list in the Omarchy bar panel" width="31%">
  <img src="docs/images/unifi-clients.png" alt="Searchable UniFi clients list in the Omarchy bar panel" width="31%">
</p>

Expand a device to see its firmware, addresses, uplink, CPU and memory,
throughput, and its ports or radios. A switch shows every port as a square:
filled when up, outlined when down, and underlined when it carries PoE.
**Show** beside a device's client count opens the clients behind it.

<p align="center">
  <img src="docs/images/unifi-device-switch.png" alt="An expanded UniFi switch showing its details, its client count and its ports" width="31%">
  <img src="docs/images/unifi-device-clients.png" alt="The Clients page filtered to the clients behind one switch" width="31%">
  <img src="docs/images/unifi-device-ap.png" alt="An expanded UniFi access point showing its details and radios" width="31%">
</p>

## Before you install

You'll need:

- Omarchy **4.0.3-1** with Quickshell **0.3.1-1**, or Omarchy **4.5.0-3** with
  Quickshell **0.3.2** and Qt **6.12**.
- Python **3.9 or newer**. No pip packages are needed.
- UniFi Network **10.6.x**, **11.0.x** or **11.1.x** for hardware-tested support, with the
  Network Integration API available.
- A dedicated API key from your UniFi console: **Settings → Control Plane →
  Integrations** (older firmware: **Settings → System → Advanced**). Copy the
  key when you create it; the console won't show it again.

The helper also accepts **9.1.x**, but that line has not been validated on
hardware. A **newer** version than these still works: the panel shows a warning
naming it as untested, so a controller update doesn't take the widget down. If
that version breaks something, the error says so. Older versions are rejected.
Either way, [open an issue](https://github.com/gaius-codius/omarchy-unifi/issues)
with its `applicationVersion`.

**WAN monitoring has a limitation:** the tested UDM Pro doesn't identify itself
as a gateway through the API. On that controller, WAN status is unknown, gateway
uptime and throughput are unavailable, and the bar cannot show “all gateways
down”. Device and client monitoring still work.

## Install

```bash
omarchy plugin add https://github.com/gaius-codius/omarchy-unifi
omarchy plugin enable gaius-codius.unifi
```

The icon appears on the bar after [setup](#set-up-your-controller), which places
the widget. Enabling the plugin alone does not start it.

## Set up your controller

Run the wizard from the installed plugin:

```bash
~/.config/omarchy/plugins/gaius-codius.unifi/scripts/setup
```

It asks for your controller address (default: your gateway's IP address) and
API key, checks the connection, selects a site, saves the configuration and adds
the widget to the bar. Key input is hidden. With multiple sites, it asks which one to use.

For a self-signed certificate, the wizard retrieves it for you and displays its
SHA-256 fingerprint. Compare it through an independent trusted connection to
your controller, then paste the verified fingerprint to approve it. The wizard
saves the certificate and keeps TLS verification enabled.

Use the console's IP address. By IP, the plugin checks that the console
presents exactly the certificate you approved, so it needs no name resolution
and survives Omarchy updates. A hostname also works if it resolves and the
certificate covers it; see [choosing the address](docs/controller-setup.md).
The wizard won't change your DNS settings or accept an unapproved or expired
certificate. See [certificate troubleshooting](docs/controller-setup.md) if it
cannot verify the connection.

After setup, click the bar icon and check the site name and last-update time.
The wizard verifies API access; the panel confirms that the widget is refreshing.

Using an AI agent? Follow the [agent instructions](docs/agent-instructions.md).
For manual configuration, see the [configuration reference](docs/usage.md#controller-configuration).

## Use the widget

The bar icon follows your Omarchy theme. Its tooltip states the network
condition in words. Click it to open the panel:

- Check site health, offline devices and available WAN information in **Overview**.
- Search and filter **Devices**, then expand a row for firmware, resource usage,
  connections, ports and radios, or to open the clients behind that device.
- Browse **Clients** by name and IP address; expand a row for its connection
  type, uplink device and connection time.

Click an address, MAC address or site ID to copy it. **Open UniFi** opens the
controller dashboard. Missing metrics read “unknown”. If a list is incomplete,
the panel shows that limit rather than presenting a partial count as a total.

See the [usage and settings reference](docs/usage.md) for status indicators,
keyboard shortcuts, refresh interval, dashboard URL and other options.

To show the connected client count beside the icon:

```bash
omarchy bar set gaius-codius.unifi compactMetric clients
```

## Update

```bash
omarchy plugin update gaius-codius.unifi
omarchy restart shell
```

A shell restart is required so the new code loads. Configuration and bar-layout
changes apply live without a restart.

**Set up with `unifi.local` before?** That configuration keeps working while the
name resolves, but Omarchy updates break `.local` names. Run setup again and
accept the gateway IP address it offers. It reuses nothing from the old
configuration until the new one is verified.

## Troubleshooting

| Problem | What to do |
|---|---|
| No widget or updates | Add the widget to the bar; enabling the plugin alone doesn't start its service. |
| Unsupported controller version | The controller is older than the tested versions (10.6.x, 11.0.x and 11.1.x). Update it. |
| "Not been tested with this plugin" warning | The controller is newer than the tested versions. The widget keeps working; open an issue so the version can be checked. |
| TLS error | The console's certificate may have changed. Run setup again; see the [setup guide](docs/controller-setup.md). |
| Times out, or can't be reached, while the internet works | A VPN may be routing local traffic away; for example, a Tailscale exit node without LAN access. Turn it off, or allow LAN access, and check that `https://<console-ip>` loads. |
| Controller can't be reached, or its name won't resolve | Run setup again with the console's IP address (`ip route show default` shows the gateway). A `.local` name breaks after Omarchy updates. |
| WAN status is unknown | See the gateway limitation above. |
| Edited config files by hand | Run `~/.config/omarchy/plugins/gaius-codius.unifi/scripts/configure --commit`. |
| Duplicate widgets disagree | If the widget was added twice in `shell.json`, give both entries the same `refreshIntervalSec`, or remove the extra copy. |

## Remove

```bash
omarchy plugin disable gaius-codius.unifi
omarchy plugin remove gaius-codius.unifi
```

Your saved configuration and API key remain in `~/.config/omarchy-unifi/`.
To delete them too:

```bash
rm -rf ~/.config/omarchy-unifi
```

Revoke the API key in the UniFi console as well. Deleting the local copy doesn't
invalidate it.

## Security

Use a dedicated Integration API key for the plugin. The plugin only makes read
requests. Report vulnerabilities privately through the [security policy](SECURITY.md).

## Development

See [development and testing](docs/development.md) for the test commands,
local QML checks and project documentation.

## Licence

MIT. See [LICENSE](LICENSE).

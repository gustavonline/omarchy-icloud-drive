# iCloud Drive for Omarchy

A small Omarchy bar widget that opens and closes iCloud Drive as a standalone
Chromium web app, with configurable window dimensions and live active state.

## Features

- One bar icon toggles a single iCloud Drive window.
- Repeated taps cannot create duplicate windows.
- Opens as a floating `920×650` window in the lower-right of the active monitor.
- Adapts the size to smaller or scaled displays.
- Exposes width and height through Omarchy's plugin settings.
- Shows short-lived success feedback and keeps actionable errors visible.
- Makes no permanent changes to the user's Hyprland configuration.
- Uses Omarchy's supported web-app launcher and existing Chromium profile.

## Install

```bash
omarchy plugin add https://github.com/gustavonline/omarchy-icloud-drive.git --enable
```

The widget defaults to the right side of the bar. It can be moved with
Omarchy's bar editor. The default `920×650` dimensions can be changed in the
plugin settings and are clamped to safe bounds before use.

## Usage

Click the cloud icon to open iCloud Drive. Click it again to close the window.

Omarchy's standard floating-window controls still apply:

- `Super` + left-drag moves the window.
- `Super` + right-drag resizes it.

The icon uses its active colour while the standalone window exists.

## Requirements

The plugin requires a current Omarchy installation plus
`omarchy-launch-webapp`, `hyprctl`, `jq`, and `flock`. Missing dependencies and
launcher failures are surfaced through the widget instead of being discarded.

## Privacy

Authentication and browsing data stay inside the existing Chromium profile.
The plugin stores no Apple credentials, tokens, cookies, or private iCloud API
data.

## Update and remove

```bash
omarchy plugin update io.github.gustavonline.icloud-drive --yes
omarchy plugin remove io.github.gustavonline.icloud-drive --yes
```

Removing the plugin does not delete or modify Chromium profile data.

## Development

```bash
./test.sh
```

See [`RELEASING.md`](RELEASING.md) for the release gate.

## License

MIT

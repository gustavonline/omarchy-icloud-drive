# iCloud Drive for Omarchy

A small Omarchy bar widget that opens and closes iCloud Drive as a standalone
Chromium web app.

## Features

- One bar icon toggles a single iCloud Drive window.
- Repeated taps cannot create duplicate windows.
- Opens as a floating `920×650` window in the lower-right of the active monitor.
- Adapts the size to smaller or scaled displays.
- Makes no permanent changes to the user's Hyprland configuration.
- Uses Omarchy's supported web-app launcher and existing Chromium profile.

## Install

After this repository has been published:

```bash
omarchy plugin add https://github.com/gustavonline/omarchy-icloud-drive.git --enable
```

The widget defaults to the right side of the bar. It can be moved with
Omarchy's bar editor.

## Usage

Click the cloud icon to open iCloud Drive. Click it again to close the window.

Omarchy's standard floating-window controls still apply:

- `Super` + left-drag moves the window.
- `Super` + right-drag resizes it.

Authentication stays inside the Chromium profile. The plugin stores no Apple
credentials and uses no private iCloud API.

## Requirements

The plugin uses commands included in a normal Omarchy installation:
`omarchy-launch-webapp`, `hyprctl`, `jq`, and `flock`.

## Development

```bash
./test.sh
```

## License

MIT

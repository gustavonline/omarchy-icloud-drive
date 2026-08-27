# Release checklist

1. Update `manifest.json` and `CHANGELOG.md` to the same semantic version.
2. Run `./test.sh` on a current Omarchy installation.
3. Install from a fresh clone and verify open, close, active state, adaptive
   placement, custom dimensions, and error feedback.
4. Confirm the repository contains no credentials, browser-profile data, local
   configuration, or machine-specific paths.
5. Push `main`, tag the manifest version, and create a GitHub Release from the
   matching changelog section.

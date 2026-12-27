# notifyhub-ios

Native Swift/SwiftUI companion app to
[notifyhub](https://github.com/arb-rajab/notifyhub) — demonstrating real
APNs push notifications end-to-end against notifyhub's GraphQL API and
`notificationReceived` GraphQL subscription.

## Screenshots

![NotifyHub first launch on an iPhone simulator](docs/screenshots/launch.png)

_A real capture: the app's first launch on an iPhone simulator, produced by the manual `Screenshots` workflow (`.github/workflows/screenshots.yml`). The system notification-permission prompt covers the sign-in screen behind it, and everything past sign-in needs a backend._

## What's here

- Auth against notifyhub's JWT, Keychain-backed.
- Channel browse/search/create/subscribe.
- Notification list per channel, with live updates over notifyhub's
  GraphQL subscription while a channel is open.
- APNs device-token registration/rotation/revocation, wired to
  notifyhub's `registerDeviceToken`/`rotateDeviceToken`/
  `revokeDeviceToken` mutations.
- Push handling and deep-linking in all three app states (foreground,
  background, killed).

See [`docs/project-memory/`](./docs/project-memory/01-brief.md) for the
full brief, architecture, security posture, testing coverage, and ADRs.

## Building

This project uses [XcodeGen](https://github.com/yonaskolb/XcodeGen) -
`NotifyHubIOS.xcodeproj` is generated from `project.yml`, not committed.

```bash
brew install xcodegen
xcodegen generate
open NotifyHubIOS.xcodeproj
```

See [`docs/project-memory/06-ops.md`](./docs/project-memory/06-ops.md)
for command-line build/test invocations and CI details.

## A permanent limitation, not a bug

Real APNs delivery to a physical device can't be verified in CI or any
automated session - it requires a real Apple Developer account, a real
device, and notifyhub's own live credentials, which are never present
in either repo or their CI by design. See
[`docs/project-memory/08-risk.md`](./docs/project-memory/08-risk.md).

## License

MIT - see [LICENSE](./LICENSE).

## Releasing

After CI has passed for a commit on `main`, push a tag `vX.Y.Z` (or
`vX.Y.Z-rc.N`). `.github/workflows/release.yml` builds the app in Release,
launches it in an iOS Simulator and publishes a GitHub Release with the zipped
app, its checksum and build provenance:

```bash
gh attestation verify <file>.zip --repo <owner>/<repository>
```

**This is a Simulator build, not a device build.** It cannot be installed on an
iPhone; that needs a paid Apple Developer account and a signing setup. To try
it on a Mac, unzip it, then run `xcrun simctl install booted <name>.app`.

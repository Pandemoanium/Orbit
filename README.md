# Orbit — native iOS foundation (0.1.0)

This is a local-first SwiftUI companion prototype with a deterministic personality engine, responsive home screen, animated expression changes, local state/history, settings and reset. No cloud service, tracking, network access, or private APIs are used. The companion does not observe other apps or appear over them.

## Open and run

1. Unzip and open `Orbit.xcodeproj` in Xcode on your Mac. Requires iOS 17+ SDK and an iOS 17+ simulator/device.
2. Select Orbit and an iPhone simulator; press Cmd+R. For a real device, select your own developer team in Signing & Capabilities (automatic signing). The provisional bundle identifier is `com.boylanceaustin.orbit`; confirm availability with your team.
3. Use Home buttons to trigger reactions. Memory displays local response history; Settings lets you rename, save the quiet-mode preference, and reset. Quiet mode is currently stored as a preference, not a notification control; this version does not send notifications.

## Tests

`swift test` from this directory tests the independent personality engine, including state transitions, energy boundaries and Codable round trip. For native build validation on macOS: `xcodebuild -project Orbit.xcodeproj -scheme Orbit -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build`. The Xcode target and UI have not been compiled or run here because this environment is Linux.

## Next dependency order

1. Confirm native simulator build, signing, and device install.
2. Extend personality and event routing; add App Intents and explicit Shortcuts integrations.
3. Add widgets, optional local notifications, and Live Activities only for appropriate time-bound activities.
4. Add opt-in CloudKit synchronization, explicit privacy settings and deletion.
5. Add native UI tests, app icon, accessibility review, then Xcode Cloud and TestFlight.

No Apple account details, signing keys, entitlements, or third-party credentials are included. This is not an App Store-ready build.

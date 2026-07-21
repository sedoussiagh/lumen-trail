# Release signing handoff

Lumen Trail now has the project icon and custom splash assets wired into its Godot project and mobile export presets. These visual assets are ready for Android and iOS exports.

Cryptographic signing must remain outside version control. It cannot be created safely without the account-owned credentials:

- Android: create or select an upload keystore, then set its path, alias and passwords in Godot's Android export dialog on the release machine.
- iOS: use the Apple Developer team, certificate and provisioning profile in Godot's iOS export dialog on a macOS/Xcode machine.

Do not commit a keystore, `.mobileprovision` file, certificate, private key, password or Apple team credential to this repository. The committed presets deliberately contain no secrets.

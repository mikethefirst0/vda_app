# Android release signing

Release APKs must be signed with one persistent release key. Android only installs an update over an existing app when the signing certificate matches. Debug keys differ per machine and CI runner, so debug-signed releases cannot be updated by later releases.

**Warning:** if the release keystore or its passwords are lost, installed copies with applicationId `org.vdacompanion.vda_app` can never be updated again. Keep backups.

## 1. Create the keystore (once)

```sh
keytool -genkeypair -keystore ~/keys/opora-release.jks -storepass <password> -keypass <password> -alias opora -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Opora, O=Opora, C=RU"
```

- Store the keystore file and both passwords in a password manager and in an offline backup.
- Never commit the keystore. `*.jks`, `*.keystore` and `key.properties` are gitignored.
- Passwords must not contain backslashes or line breaks: the CI writer does not escape Java `.properties` values.

## 2. Local builds: `android/key.properties`

```properties
storeFile=C:/keys/opora-release.jks
storePassword=...
keyAlias=opora
keyPassword=...
```

- Relative `storeFile` paths are resolved from `android/app`; use an absolute path or `../../keys/...`.
- Keep the keystore outside the repository when possible.
- Without this file, `flutter build apk --release` fails with: `Release signing is not configured. Create android/key.properties as described in docs/android-release-signing.md.` Debug builds (`flutter build apk --debug`, `flutter run`) work without it.

## 3. GitHub Actions secrets

Repository → Settings → Secrets and variables → Actions → New repository secret. Add all four before pushing a `v*` tag:

| Secret | Value |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | `base64 -w 0 < ~/keys/opora-release.jks` (macOS: `base64 -i <file> \| tr -d '\n'`; PowerShell: `[Convert]::ToBase64String([IO.File]::ReadAllBytes('C:\keys\opora-release.jks'))`), no line breaks |
| `ANDROID_KEYSTORE_PASSWORD` | keystore password |
| `ANDROID_KEY_ALIAS` | key alias, e.g. `opora` |
| `ANDROID_KEY_PASSWORD` | key password |

The `release` workflow writes temporary signing material, builds the APKs, refuses to upload any APK signed with `CN=Android Debug`, and deletes the signing material in an `if: always()` step.

## 4. Migrating existing debug-signed installs

Devices that already have a debug-signed build cannot update to the release-signed APK. This is a one-time transition:

1. In the app, open Settings → «Резервная копия» and save the backup file plus the phrase or recovery key.
2. Uninstall the old app.
3. Install the release-signed APK.
4. Settings → «Резервная копия» → restore by phrase or key.

Without a backup, app data is lost. After the transition, keep the same release key for all future updates.

## 5. Verification

- Local: `flutter build apk --release`, then `apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk`. The certificate DN must be your release key, not `CN=Android Debug`.
- CI: the «Verify release APK signing certificate» step passes for all four APKs.

## Security

- Never print or commit secrets, `key.properties`, or the keystore.
- Rotate the key only with a planned migration: a new key breaks updates the same way the debug-to-release switch does.

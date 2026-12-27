# Plan 003: Sign Android release builds with a persistent release key

> **Executor instructions**: Follow this plan step by step. Run every
> verification command and confirm the expected result before moving to the
> next step. If anything in the "STOP conditions" section occurs, stop and
> report — do not improvise. When done, update the status row for this plan
> in `plans/README.md` — unless a reviewer dispatched you and told you they
> maintain the index.
>
> **Drift check (run first)**: `git diff --stat 5401370..HEAD -- android/app/build.gradle.kts .github/workflows/release.yml docs/android-release-signing.md`
> If any in-scope file changed since this plan was written, compare the
> "Current state" excerpts against the live code before proceeding; on a
> mismatch, treat it as a STOP condition.
>
> **Dirty-baseline note**: baseline SHA-256 fingerprints of the current working
> tree:
> - `android/app/build.gradle.kts`: `6efe7290b9775d3641455e32470c9a35d35b0da881c11031f48edf340affcd02`
> - `.github/workflows/release.yml`: `df050f2a83a172dc3a8748558f994cb19465d087a6cc546438ced00908188b08`
> Run in PowerShell: `Get-FileHash android/app/build.gradle.kts,.github/workflows/release.yml -Algorithm SHA256`.
> If a fingerprint differs, STOP and report drift before editing.

## Status

- **Priority**: P1
- **Effort**: M
- **Risk**: MED
- **Depends on**: none
- **Category**: security
- **Planned at**: commit `5401370`, 2026-12-27

## Why this matters

Release APKs are currently signed with the Android debug keystore. Debug keys
are generated independently per machine and CI runner, are not secret, and are
often installed already on test devices. Android only allows updating an
installed app with an APK whose signing certificate matches; a debug-signed
release therefore blocks updates from a properly signed future release, and a
release published from CI cannot update a local debug-signed install. The fix
is to configure a persistent release keystore locally and in the tag-release
workflow, and to verify that CI never uploads a debug-signed "release" APK.

This plan prepares code, workflow, and documentation. The repository owner must
create and back up the real keystore and add its values as GitHub Actions
secrets out of band; never commit or print secret values.

## Current state

`android/app/build.gradle.kts` (50 lines) applies AGP and Flutter plugins,
targets Java 17, and signs release with debug:

```kotlin
// android/app/build.gradle.kts:1-5
plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}
```

```kotlin
// android/app/build.gradle.kts:32-38
    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
```

```kotlin
// android/app/build.gradle.kts:41-50
kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
```

Repository Gradle facts (verified):
- Gradle wrapper: `9.5.0-all` (`android/gradle/wrapper/gradle-wrapper.properties`).
- Android Gradle Plugin `9.3.1`, Kotlin `2.4.20`
  (`android/settings.gradle.kts`).
- `android/gradle.properties`: `org.gradle.jvmargs=-Xmx8G`, `android.useAndroidX=true`,
  `android.newDsl=false`, `android.builtInKotlin=false`.
- `.gitignore` already ignores `*.jks`, `*.keystore`, `*.p12`, `*.pem`,
  `*.key`, `key.properties`, `.env*`, `*.apk`, `*.aab`.
- No `android/key.properties` should exist in a clean checkout.

`.github/workflows/release.yml` builds four release APKs (universal plus three
ABIs) and uploads them; it has no signing configuration. The `android` job is:

```yaml
# .github/workflows/release.yml:14-31
jobs:
  android:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with: { distribution: temurin, java-version: '17' }
      - uses: subosito/flutter-action@v2
        with: { flutter-version: '${{ env.FLUTTER_VERSION }}', cache: true }
      - run: flutter build apk --release
      - run: mv build/app/outputs/flutter-apk/app-release.apk moya-opora-${{ github.ref_name }}-android-universal.apk
      - run: flutter build apk --release --split-per-abi
      - run: |
          for a in arm64-v8a armeabi-v7a x86_64; do
            mv build/app/outputs/flutter-apk/app-$a-release.apk moya-opora-${{ github.ref_name }}-android-$a.apk
          done
      - uses: actions/upload-artifact@v4
        with: { name: android, path: '*.apk' }
```

Relevant conventions:
- `android/app/build.gradle.kts` is Kotlin DSL, four-space indentation.
- Workflow YAML uses Ubuntu bash steps with compact inline `with: { ... }` maps
  where unchanged; new multi-line steps follow standard block YAML.
- App version/applicationId must not change.
- Project path on Windows is `C:\src\vda_app`; commands in this plan include
  both PowerShell local commands and workflow bash.

## Commands you will need

| Purpose | Command | Expected on success |
|---|---|---|
| Check gitignore | `git check-ignore -v android/key.properties build/release-signing-check/release.jks` | both paths ignored, exit 0 |
| Analyze | `flutter analyze` | exit 0, `No issues found!` |
| Flutter tests | `flutter test` | exit 0, baseline 86 passed / 7 skipped, no failures |
| Verify ignored files | `git status --short` | no `key.properties`, `*.jks`, APK, or `build/` files listed |
| Local release build (after temp key setup) | `flutter build apk --release` | exit 0, APK built with release certificate |
| Inspect APK cert | `apksigner verify --print-certs build\app\outputs\flutter-apk\app-release.apk` | cert DN is the test/real release key, not `CN=Android Debug` |
| YAML sanity | `git diff --check` | no whitespace errors |

## Scope

**In scope** (the only files you may modify):
- `android/app/build.gradle.kts`
- `.github/workflows/release.yml`
- `docs/android-release-signing.md` (create if `docs/` does not exist)

**Out of scope**:
- Generating or storing the real production keystore in the repository; the
  operator does that outside version control.
- Changing app version, applicationId, build flavors, APK split policy, or
  release job artifact names.
- Configuring GitHub repository secrets from code. The plan documents secret
  names and the operator adds them in GitHub settings.
- Migrating/updating users' already installed debug-signed APKs automatically.
  Documentation explains the one-time backup/uninstall/reinstall path.
- Plan 005's native test dependencies/config; do not add them here.

## Git workflow

- Branch: create `advisor/003-configure-release-signing` only if the operator
  requested isolation; otherwise edit in place.
- Do NOT commit any keystore, `android/key.properties`, temporary signing
  material, or built APKs. Do not push or open a PR.
- Keep commits (if the operator asks for them) to the three in-scope files.
- Never print secret values or keystore passwords in logs, code, or the final
  report.

## Steps

### Step 1: Verify baseline and gitignore coverage

1. Confirm `android/key.properties` does not exist:
   `Test-Path android/key.properties` → `False`. If it exists, STOP and ask the
   operator — do not overwrite or delete an existing signing config.
2. Run:
   `git check-ignore -v android/key.properties build/release-signing-check/release.jks`.
   Expected: both paths reported as ignored.

**Verify**: `flutter analyze` → exit 0; `flutter test` → exit 0.

### Step 2: Add release signing configuration to Gradle

Edit `android/app/build.gradle.kts`:

1. Add these imports at the very top, before `plugins {`:
   ```kotlin
   import java.io.FileInputStream
   import java.util.Properties
   import org.gradle.api.GradleException
   ```
2. Keep `plugins { ... }` unchanged and first among Gradle blocks.
3. Immediately after the `plugins { ... }` block and before `android { ... }`,
   load optional signing properties and guard release tasks so the values are
   declared before the `android` block references them:
   ```kotlin
   val keystorePropertiesFile = rootProject.file("key.properties")
   val keystoreProperties = Properties()
   val hasKeystorePropertiesFile = keystorePropertiesFile.exists()
   if (hasKeystorePropertiesFile) {
       FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
   }
   val requiredKeystoreKeys = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
   val missingKeystoreKeys = requiredKeystoreKeys.filter {
       keystoreProperties.getProperty(it).isNullOrBlank()
   }
   val hasReleaseSigning = hasKeystorePropertiesFile && missingKeystoreKeys.isEmpty()
   val releaseSigningRequested = gradle.startParameter.taskNames.any {
       it.contains("release", ignoreCase = true) &&
           !it.contains("UnitTest", ignoreCase = true) &&
           !it.contains("Lint", ignoreCase = true)
   }
   if (releaseSigningRequested && !hasReleaseSigning) {
       throw GradleException(
           "Release signing is not configured. Create android/key.properties as described in docs/android-release-signing.md."
       )
   }
   ```
   The explicit `org.gradle.api.GradleException` import above avoids relying on
   Kotlin DSL default imports.
4. Inside `android { ... }`, before `buildTypes { ... }`, add:
   ```kotlin
   signingConfigs {
       if (hasReleaseSigning) {
           create("release") {
               keyAlias = keystoreProperties.getProperty("keyAlias")
               keyPassword = keystoreProperties.getProperty("keyPassword")
               storeFile = file(keystoreProperties.getProperty("storeFile"))
               storePassword = keystoreProperties.getProperty("storePassword")
           }
       }
   }
   ```
5. Replace the release `buildTypes` entry with:
   ```kotlin
   buildTypes {
       release {
           signingConfig = if (hasReleaseSigning) {
               signingConfigs.getByName("release")
           } else {
               signingConfigs.getByName("debug")
           }
       }
   }
   ```
   The release-task guard above prevents a release build from falling back to
   debug signing when configuration is missing. Debug builds still work without
   `key.properties`.

Do not change `namespace`, `applicationId`, SDK values, Java/Kotlin targets,
or `flutter { source = "../.." }`.

**Verify**: `flutter build apk --debug` → exit 0 (debug signing must still
work without `key.properties`). This may take several minutes on a cold build.

### Step 3: Fail fast when release signing is missing

With no `android/key.properties` present, run:
`flutter build apk --release`.

**Verify**: command exits non-zero and output includes the message
`Release signing is not configured. Create android/key.properties as described in docs/android-release-signing.md.`
If the build unexpectedly succeeds, STOP: the guard or signing config is wrong.

### Step 4: Configure the release workflow

Edit `.github/workflows/release.yml`, only inside the `android` job. Insert a
signing configuration step after `subosito/flutter-action@v2` and before the
first `flutter build apk --release`:

```yaml
      - name: Configure Android release signing
        env:
          ANDROID_KEYSTORE_BASE64: ${{ secrets.ANDROID_KEYSTORE_BASE64 }}
          ANDROID_KEYSTORE_PASSWORD: ${{ secrets.ANDROID_KEYSTORE_PASSWORD }}
          ANDROID_KEY_ALIAS: ${{ secrets.ANDROID_KEY_ALIAS }}
          ANDROID_KEY_PASSWORD: ${{ secrets.ANDROID_KEY_PASSWORD }}
        run: |
          set -euo pipefail
          : "${ANDROID_KEYSTORE_BASE64:?ANDROID_KEYSTORE_BASE64 secret is required}"
          : "${ANDROID_KEYSTORE_PASSWORD:?ANDROID_KEYSTORE_PASSWORD secret is required}"
          : "${ANDROID_KEY_ALIAS:?ANDROID_KEY_ALIAS secret is required}"
          : "${ANDROID_KEY_PASSWORD:?ANDROID_KEY_PASSWORD secret is required}"
          umask 077
          printf '%s' "$ANDROID_KEYSTORE_BASE64" | base64 --decode > "$RUNNER_TEMP/release.keystore"
          printf 'storeFile=%s\nstorePassword=%s\nkeyAlias=%s\nkeyPassword=%s\n' \
            "$RUNNER_TEMP/release.keystore" \
            "$ANDROID_KEYSTORE_PASSWORD" \
            "$ANDROID_KEY_ALIAS" \
            "$ANDROID_KEY_PASSWORD" > android/key.properties
          chmod 600 android/key.properties "$RUNNER_TEMP/release.keystore"
```

After the split-APK rename loop and before `actions/upload-artifact@v4`, add a
verification step:

```yaml
      - name: Verify release APK signing certificate
        run: |
          set -euo pipefail
          APKSIGNER="$(find "$ANDROID_HOME/build-tools" -name apksigner -type f | sort -V | tail -n 1)"
          test -n "$APKSIGNER"
          for apk in moya-opora-*-android-*.apk; do
            certs="$("$APKSIGNER" verify --print-certs "$apk")"
            printf '%s\n' "$certs"
            if printf '%s\n' "$certs" | grep -q 'CN=Android Debug'; then
              echo "Refusing debug-signed release APK: $apk" >&2
              exit 1
            fi
          done

      - name: Remove Android signing material
        if: always()
        run: rm -f android/key.properties "$RUNNER_TEMP/release.keystore"
```

Rules:
- Never echo base64, passwords, or full `android/key.properties`.
- Keep the existing `android` job steps and artifact name/path unchanged, and
  do not change other platform jobs or the `release` job.
- Passwords used in `key.properties` must not contain backslashes or newlines
  because Java `.properties` escaping is not performed by this minimal writer;
  document this in the signing doc.
- The workflow uses four repository secrets: `ANDROID_KEYSTORE_BASE64`,
  `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`.
  The operator must create them before running a tag release.

**Verify**: `git diff --check` → exit 0; inspect the YAML indentation
(`android` steps align at six spaces under `steps:`) and confirm the signing
step is in the `android` job only.

### Step 5: Write operator documentation

Create `docs/android-release-signing.md` (English technical documentation).
Include:
1. Why release signing is required and the warning that losing the keystore
   permanently prevents updating installed copies under the same applicationId.
2. One-time keystore generation commands:
   - Example `keytool -genkeypair -keystore ~/keys/opora-release.jks -storepass <password> -keypass <password> -alias opora -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Opora, O=Opora, C=RU"`.
   - Store the keystore and passwords in a password manager and an offline
     backup; never commit them.
3. Local `android/key.properties` format:
   ```properties
   storeFile=C:/keys/opora-release.jks
   storePassword=...
   keyAlias=opora
   keyPassword=...
   ```
   Explain that `storeFile` is resolved relative to `android/app` for relative
   paths, so an absolute path or `../../keys/...` is recommended; file is
   ignored by git; keep the keystore outside the repository when possible.
4. GitHub Actions secret setup:
   - `ANDROID_KEYSTORE_BASE64`: output of
     `base64 -w 0 < ~/keys/opora-release.jks` (macOS:
     `base64 -i <file> | tr -d '\n'`), with no line breaks.
   - `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`.
   - Repository settings → Secrets and variables → Actions → New repository
     secret; add all four before creating a `v*` tag.
5. Migration note for existing installs signed with the debug key:
   - They cannot update over the new signature. In the app, create a backup in
     Settings (phrase/key + backup file) before changing installs.
   - Uninstall the old debug-signed app, install the release-signed APK, then
     restore the backup in Settings. Without a backup, app data is lost.
   - Explain this is a one-time transition; keep the same release keystore for
     all future updates.
6. Verification commands:
   - local: `flutter build apk --release` then `apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk`;
   - CI logs show the `Verify release APK signing certificate` step passing for
     all four APKs.
7. Security note: never print or commit secrets; rotate only with a planned
   migration because a changed signing key also breaks updates.

**Verify**: `Test-Path docs/android-release-signing.md` → `True`; file contains
no real passwords or base64 secrets (only placeholders).

### Step 6: Prove a local signed build with a throwaway key

If `android/key.properties` exists at this point, STOP and coordinate with the
operator instead of overwriting it. Otherwise:

1. Create a temporary directory and keystore outside tracked paths:
   ```powershell
   New-Item -ItemType Directory -Force build\release-signing-check | Out-Null
   keytool -genkeypair -keystore build\release-signing-check\release.jks -storepass testpass123 -keypass testpass123 -alias test -keyalg RSA -keysize 2048 -validity 1 -dname "CN=Release Test,O=Test,C=US"
   ```
2. Create ignored `android/key.properties`:
   ```properties
   storeFile=../../build/release-signing-check/release.jks
   storePassword=testpass123
   keyAlias=test
   keyPassword=testpass123
   ```
3. Run `flutter build apk --release`.
4. Locate `apksigner` (for example under
   `$env:LOCALAPPDATA\Android\Sdk\build-tools\<version>\apksigner.bat`) and run
   `apksigner verify --print-certs build\app\outputs\flutter-apk\app-release.apk`.
   Expected: exit 0; certificate DN contains `CN=Release Test`; output does NOT
   contain `CN=Android Debug`.
5. Remove only the temporary files you created:
   `Remove-Item android\key.properties` and
   `Remove-Item -Recurse -Force build\release-signing-check`.
   Verify `Test-Path android/key.properties` → `False`, and `git status --short`
   shows no signing/APK files.
6. Run `flutter build apk --release` again to confirm the missing-config guard
   still fails as expected (Step 3).

If `keytool` or `apksigner`/Android SDK is unavailable on this machine, STOP
after documenting the exact missing tool; do not fabricate a signed APK or
claim this verification passed. The workflow and guard checks still apply, but
report the local build check as blocked.

**Verify**: temporary signed build succeeded, certificate check passed, and
temporary files were removed.

### Step 7: Full verification

Run `flutter analyze`, `flutter test`, `git diff --check`, and
`git status --short`.

**Verify**: analyze and tests exit 0; only the three in-scope files are changed
by this plan; no secrets, keystores, `key.properties`, or APKs appear in git
status.

## Test plan

- No Flutter behavior tests are required for signing; `flutter test` must remain
  green at baseline (86 passed / 7 skipped).
- Build-level checks:
  - debug build works without signing properties;
  - release build fails with the documented error without `android/key.properties`;
  - release build with a throwaway ignored keystore succeeds and `apksigner`
    shows a non-debug certificate;
  - workflow YAML has signing material creation in the `android` job, a
    debug-cert rejection check before upload, and an `if: always()` cleanup.
- Manual/operator verification (cannot be automated in this repository without
  secrets): after the owner adds the four GitHub secrets, run the `release`
  workflow for a test tag and confirm the "Verify release APK signing
  certificate" step passes for all four APKs and extraction includes only the
  expected artifacts.

## Done criteria

ALL must hold:
- [ ] `android/app/build.gradle.kts` reads `android/key.properties`, creates a
      `release` signing config when complete, and fails release tasks with the
      documented message when missing/incomplete.
- [ ] Debug build still succeeds without signing properties.
- [ ] `.github/workflows/release.yml` creates temporary signing material from
      the four repository secrets in the `android` job, verifies every release
      APK is not debug-signed before upload, and removes signing material in an
      `if: always()` step.
- [ ] `docs/android-release-signing.md` documents keystore generation/backup,
      local properties, GitHub secrets, backup/uninstall/reinstall migration
      for debug-signed installs, and verification commands, with no real
      secrets.
- [ ] Local throwaway-key verification passes when Android tools are available
      (otherwise recorded as blocked with exact missing tool).
- [ ] `flutter analyze` exits 0; `flutter test` exits 0 with no failures.
- [ ] `git diff --check` exits 0; `git status --short` contains only in-scope
      tracked changes and no signing material/build artifacts.
- [ ] `plans/README.md` status row for `003` is updated.

## STOP conditions

Stop and report back (do not improvise) if:
- `android/key.properties` already exists before Step 2/Step 6; do not
  overwrite, print, or delete an operator's signing configuration.
- `android/app/build.gradle.kts` or `.github/workflows/release.yml` do not
  match the excerpts above.
- Gradle 9.5.0 / AGP 9.3.1 rejects the Kotlin DSL signing configuration (for
  example due to `android.newDsl=false` incompatibilities); report the exact
  Gradle error rather than upgrading or changing Gradle/AGP versions.
- A debug build cannot run without `key.properties`, meaning the guard is too
  broad.
- The local release build accidentally succeeds with debug signing or
  `apksigner` reports `CN=Android Debug`.
- Signing cannot be verified because Android SDK tools are missing; finish the
  static checks and report the blocked step explicitly.
- Any verification command fails twice after a reasonable fix attempt.
- The work appears to require modifying files outside the in-scope list.

## Maintenance notes

- Back up the real release keystore and passwords outside the repository. If
  the key is lost or rotated, installed users cannot update; they must back up
  data, uninstall, install the new APK, and restore, just like the debug-to-
  release migration.
- If the keystore password contains characters requiring properties escaping
  (`\`, newlines, leading spaces), extend the workflow writer with proper
  Java-properties escaping instead of writing raw `printf` values.
- When adding new Android artifacts (for example an AAB), extend the workflow
  verification loop to all uploaded release binaries; an unsigned/debug-signed
  artifact must fail the job before upload.
- Plan 005 depends on this plan because it also edits
  `android/app/build.gradle.kts`; merge after 003 and keep the release guard and
  signing config intact.

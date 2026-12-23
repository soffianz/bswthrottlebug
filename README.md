# Throttle Bug

Draw a neon track, launch a tiny ship, chase a high score. See `PRD.md`.

Every push to `main` builds a signed arm64 APK and attaches it to a GitHub release.

## One-time setup: signing key (phone browser)

Android only updates an app signed with the same key, so make it once and never lose it.

1. On this repository's page, tap **Code**, **Codespaces**, **Create codespace on main**.
2. In the terminal at the bottom, run `bash tools/make_key.sh` and choose a password.
3. Run `code ~/throttlebug-key/release.base64`, then select all and copy.
4. In a new tab open **Settings**, **Secrets and variables**, **Actions**, **New repository secret**
   (https://github.com/soffianz/bswthrottlebug/settings/secrets/actions/new) and add:

   | Name | Value |
   |---|---|
   | `ANDROID_KEYSTORE_BASE64` | the text you copied |
   | `ANDROID_KEY_ALIAS` | `throttlebug` |
   | `ANDROID_KEYSTORE_PASSWORD` | your password |

5. Save all three values in a password manager too. That is your backup: GitHub never shows a secret again.
6. Delete the codespace at https://github.com/codespaces.

## Build and install

1. **Actions**, **Build APK**, open the latest run, **Re-run all jobs** (or push any change).
2. **Releases**, newest build, download `throttle-bug.apk`, open it and allow the install.

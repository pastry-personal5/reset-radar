# Troubleshoot "Reset Radar Can't Open Its Data"

Status: Active

This guide fixes the iPhone or iPad screen **Reset Radar Can't Open Its Data**. You usually see it
after a sideload that changed the app's signing identity. Reinstalling the unchanged IPA with
Sideloadly **Normal Install** fixes it.

## What the message means

When Reset Radar starts, it opens three shared stores. If any of them is missing, the app stops at
this screen. It does not fall back to private storage, because the widget couldn't see that
storage.

- the App Group container `group.com.unidentifiedstealthstartup.ResetRadar`;
- the preferences suite of the same App Group; and
- the Keychain access group `<Team ID>.group.com.unidentifiedstealthstartup.ResetRadar`.

Each store exists only when the app is installed with its original bundle identifier
`com.unidentifiedstealthstartup.ResetRadar` and the entitlements Xcode signed into it. If an
installer changes the bundle ID, re-signs the app with another profile, or strips entitlements, the
app can't reach the stores. The Watch app shows the same title when its companion installation
can't reach them.

## Common causes

| Cause | How to tell |
|---|---|
| Sideloadly used **Apple ID Sideload** | With a free account this mode requires automatic bundle-ID changes. |
| **Use automatic bundle ID** was on | The installed app has a different identifier, sometimes next to an older copy. |
| Sideloadly reverted to its default signing mode | Signing Mode resets every time Sideloadly restarts. |
| Custom bundle ID or entitlements were set | Any value in those Advanced Options fields. |
| The IPA was signed incorrectly | The IPA check below fails. |

## Fix it

1. **Keep any working copy.** If another Reset Radar installation still opens normally, keep it.
   It holds the pairing and cached readings. Remove only the copy that shows the error.
2. **Remove the broken copy.** Delete it from the Home Screen. It couldn't read the shared data, so
   nothing usable is lost. If no working copy remains, you'll have to pair again later.
3. **Reinstall with safe settings.** Follow
   [Choose the safe Sideloadly settings](user-guide-for-sideloading.md#3-choose-the-safe-sideloadly-settings),
   then [Install and trust the app](user-guide-for-sideloading.md#4-install-and-trust-the-app).
   Before you select **Start**, check that:
   - **Signing Mode** is **Normal Install**;
   - **Use automatic bundle ID** is off;
   - Sideloadly will drop zero plug-ins; and
   - custom name, bundle ID, entitlements, and tweak options are unset.
4. **Launch and check.** Unlock the device and open Reset Radar. It should show its setup screen.
   Then continue with
   [Check the installation](user-guide-for-sideloading.md#5-check-the-installation).

## If the error remains

A **Normal Install** doesn't re-sign the app. If the error survives it, check the IPA itself.

1. Inspect the package from the repository root. The command masks the Team ID in the output.

   ```sh
   dir=$(mktemp -d) && unzip -q .build/ipa/ResetRadar.ipa -d "$dir" \
     && codesign -d --entitlements :- "$dir"/Payload/ResetRadar.app 2>/dev/null \
     | plutil -p - | sed -E 's/[A-Z0-9]{10}/TEAMID/g'; rm -rf "$dir"
   ```

2. Expect `application-identifier` to end in `com.unidentifiedstealthstartup.ResetRadar`.
   `com.apple.security.application-groups` must contain
   `group.com.unidentifiedstealthstartup.ResetRadar`, and `keychain-access-groups` must contain
   `TEAMID.group.com.unidentifiedstealthstartup.ResetRadar`.
3. If the IPA check fails, rebuild it. Check
   [Release signing](user-guide-for-sideloading.md#1-configure-release-signing). Move the old
   `.build/ipa/ResetRadar.ipa` aside, because `make rel-ipa` keeps an existing file. Then run
   `make rel-ipa` and reinstall.
4. If the IPA check passes and a **Normal Install** still shows the error, stop. Don't edit bundle
   IDs, App Groups, Keychain groups, or entitlements to get past it. Report the result to the owner
   as described in the
   [owner-run installation procedure](research/personal-use-sideloading.md#p1-m14-reader-installation-procedure).

Don't share the IPA, the unmasked entitlements, the Team ID, device identifiers, or pairing
material.

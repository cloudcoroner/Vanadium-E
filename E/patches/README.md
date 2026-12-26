# Vanadium-E patches

Chromium-source patches applied *after* all Vanadium patches by `E/tools/apply-patches.sh`.
Named `E-NNNN-description.patch` (git format-patch output). Never edit `../../patches/`.
Patches for the `third_party/search_engines_data/resources` submodule live in
`../subprojects_patches/`.

When upstream changes break an E patch, rebase only that E patch.

## Settings map (ephemeral, start-clean profile)

| Requested setting | How it's met |
|---|---|
| Always open in incognito | `E-0006` (initial tab is incognito) + `E-0002` (external links open in incognito) |
| Search engine: Startpage | `E-0001` + `subprojects_patches/.../E-0001` (Startpage first on every regional list) |
| Block third-party cookies | already Vanadium `0079` |
| Do Not Track on | already Vanadium `0125` |
| Close tabs on exit on | `E-0002` |
| Clear history, site data, cache and form data when the app is closed | `E-0012` (runs once per app start, the first reliable point after the app was closed or swiped away; not when merely switching apps, which would sign users out) |
| Forget typed-text URL completions (omnibox shortcuts) at every process start | `E-0014`. `ShortcutsBackend` ignores history deletions until it has loaded, and it loads lazily, so `E-0012` running early in startup never reached them; the patch deletes the shortcuts database before it is read |
| Tablets keep regular and incognito tabs in one window | `E-0015`. On large displays Chromium opens incognito in a separate window, so the first window is regular-only and `E-0006` (start in incognito) never applied; `shouldOpenIncognitoAsWindow()` now returns false so tablets behave like phones |
| Open external links in incognito on | `E-0002` |
| Safe Browsing off | already Vanadium `0087` |
| Always use secure connections (warn on public + private sites) | already Vanadium `0119` (strict HTTPS-only; balanced mode stays off) |
| Secure DNS on, `https://security.cloudflare-dns.com/dns-query` | `E-0003` (sets "Choose another provider" with the URL filled in; strict mode, so DNS fails rather than falling back if that resolver is unreachable) |
| Access payment methods off | already Vanadium `0081` |
| Save passwords / auto sign-in off | `E-0004` |
| Save and fill payment methods / security codes off | `E-0005` |
| Save and fill addresses off | `E-0005` |
| Disable all autofill | `E-0005` + `E-0009` (also Autofill AI, buy-now-pay-later, wallet/instant payments, email verification, payment card benefits, and Android platform Autofill) |

| Distinct launcher icon (incl. themed/monochrome) | `E-0007` (violet ring with an "E"; the themed icon has the E cut out of its center; PNGs regenerate with `E/branding/generate-icons.py`) |
| "Install and create shortcut" shown in incognito menu | `E-0010` (Chromium hides it in incognito; shortcuts made in incognito open as regular, non-incognito web apps) |
| Launcher name "Vanadium-E" | `E-0008` (app label and widget titles) |
| Main ad/tracker list source | Default: one merged list from `E_MERGED_LIST_URL` (default `https://saeos.com/proxyfilters/adblock_merged.txt`), validated on a device; `E_MAIN_LIST=official` falls back to EasyList + EasyPrivacy (`E-0013`); the downloader records each list's size and SHA-256 in `E-manifest.txt`, which `publish-release.sh` puts in the release notes. **Hard limit:** the browser rejects any ruleset whose index has more than 1,000,000 flatbuffers tables and then blocks nothing. The index is a power-of-two hash table kept 25-50% full, so the limit is a cliff: the index may hold at most 262,144 distinct keys. Measured: 0.92-0.99 keys per rule, so about **265,000-285,000 blocking rules** in the main ruleset (EasyList+EasyPrivacy use about 109,000). Cloudflare's security DNS overlaps ads/tracking/scam/basic/redirect lists by only 0-6%, so those are all additive. `E/tools/measure-ruleset.sh` reports the table count and `build-ubuntu.sh sign` refuses an over-limit config app. A 489,000-rule merged list measured 1,543,430 tables (154%) and was rejected. |
| EasyPrivacy in the main ad/tracker ruleset | `E-0013` + `E/tools/download-filter-lists.sh`. The config app version is computed as upstream x 100 + `E/config-revision` (see `E/tools/build-args.sh`); **raise `E/config-revision` whenever list content changes**, otherwise phones keep the old indexed rules |
| Config app name "Vanadium-E Config" | `E-0011` (label only; the APK file name stays `VanadiumConfig.apk`) |
| In-app name "Vanadium-E" | `E/tools/rebrand-strings.py`, run by `apply-patches.sh` (rewrites visible message text only, so no patch to maintain) |


Notes
- Strings: GRIT message IDs derive from the English text, so translations of messages that contain the product name no longer match and show in English.
- Defaults only: a user can still flip any toggle in Settings.
- `E-0006` applies to windows holding both regular and incognito tabs (phones). Where the
  OS opens incognito as a separate window (some tablet/desktop modes) it is skipped.
- Incognito tabs block screenshots by default (Android `FLAG_SECURE`).

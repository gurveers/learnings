# Release rows

Checked on the release build, or watched after release. Never written into a feature ticket. Limits and dates were checked on 16 December 2026: check them again before each release.


## Does its job

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 4 | Every button, link and screen works | Walk every path in the release build. No dead ends | Must | Every app | [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) |
| 5 | No placeholder text, "coming soon" or empty sections | Search strings and layouts, then look at every screen | Must | Every app | [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) |

## Never loses data

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 16 | Updating from the live version keeps all data | Install the live version, add data, update over it, check | Must | App is already released | judgement |
| 17 | Data comes across to a new phone | Cloud backup and device transfer tested, with backup rules set | Must | App saves user data | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |

## Feels fast

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 38 | Opens quickly on a cheap phone | Shows progress if loading takes over 2 seconds. | Must | Every app | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 39 | Scrolling is smooth | Each frame within 16 ms, measured on a release build | Must | App has lists | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 42 | Speed is measured on a release build, never debug | Say which build and phone each number came from | Must | Every app | [Google android/skills](https://github.com/android/skills) |
| 43 | Baseline Profile covers launch and the main task | Generate it and compare startup with and without | Should | Every app | [Google android/skills](https://github.com/android/skills) |
| 45 | Speed is compared with the last release | Same phone, same test, both versions | Should | App is already released | judgement |
| 46 | App size is tracked | Record the download size and explain any jump | Should | Every app | judgement |

## Doesn't break

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 49 | Crash rate stays under the Play limit | User-perceived crash rate under 1.09% overall and 8% on any one phone model | Store rule | Every app | [Android vitals](https://developer.android.com/google/play/vitals) |
| 50 | Freeze (ANR) rate stays under the Play limit | User-perceived ANR rate under 0.47% overall and 8% on any one phone model | Store rule | Every app | [Android vitals](https://developer.android.com/google/play/vitals) |
| 51 | The release build itself is tested on a real phone | Install the shrunk, signed build and walk the main paths | Must | Every app | [mobile-app-release-skills](https://github.com/Ashutoshwahane/mobile-app-release-skills) |
| 52 | Works on the oldest and newest OS you support | Run the main tests on both | Must | Every app | [app-store-compliance repo](https://github.com/mjmirza/app-store-compliance) |
| 58 | Play pre-launch report is clean | Upload to internal testing and read the report | Must | Every app | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 60 | Native libraries support 16 KB memory pages | Check every .so file. Kotlin and Java only apps already pass | Store rule | App or an SDK has native code | [Android 16 KB pages](https://developer.android.com/guide/practices/page-sizes) |

## Respects the phone

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 87 | Phone is not kept awake | Excessive partial wake locks in under 5% of sessions | Store rule | App works in the background | [Android vitals](https://developer.android.com/google/play/vitals) |
| 88 | Memory stays under the Play limit | For example 2.00 GB in the foreground on a 4 GB phone. Full table in the source | Store rule | Every app | [Android vitals](https://developer.android.com/google/play/vitals) |

## Easy to change

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 103 | Library versions are pinned and kept current | Version catalog, with a regular update slot | Must | Every app | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |

## Tells you how it is doing

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 106 | Crash reporting works in the release build | Force a test crash and find it in the dashboard | Must | Every app | judgement |
| 107 | Crash reports are readable | mapping.txt uploaded for this version | Must | Every app | [mobile-app-release-skills](https://github.com/Ashutoshwahane/mobile-app-release-skills) |
| 110 | Alerts exist for crash and freeze spikes | Trigger one on purpose | Should | Every app | judgement |
| 112 | Reviews are read, and common bugs are fixed | Set a weekly time for it | Must | Every app | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 113 | Each crash or bad review becomes a new check here | Add a row to this list | Must | Every app | judgement |

## Store and release

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 114 | Targets the required Android version | targetSdk 36 (Android 16) or higher for new apps and updates | Store rule | Every app | [Play target API level](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en) |
| 116 | Shrinking and obfuscation are on | R8 on. Over 10 MB of DEX code needs at least 25% coverage from 15 Feb 2027 | Store rule | Every app | [Play policy deadlines](https://support.google.com/googleplay/android-developer/table/12921780) |
| 117 | No debug libraries, menus or test servers in the release | Inspect the built file | Must | Every app | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 119 | Signing key is backed up and out of git | Play App Signing on, and a restore tested | Must | Every app | [mobile-app-release-skills](https://github.com/Ashutoshwahane/mobile-app-release-skills) |
| 120 | Built from a clean, tagged commit | Write down the commit and build number | Must | Every app | [mobile-app-release-skills](https://github.com/Ashutoshwahane/mobile-app-release-skills) |
| 121 | Closed test is done | 12 testers for 14 days in a row, for personal accounts made after 13 Nov 2023. Start early | Store rule | New personal account | [Play testing requirements](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en) |
| 122 | Developer identity is verified and the app is registered | Already enforced in some countries, going global in 2027 | Store rule | Every app | [Android developer verification](https://support.google.com/android-developer-console/answer/16561738) |
| 123 | Trader status is declared | Play: 1 Feb 2027, or at sign-up for new accounts. | Store rule | Every app | [Play trader status](https://support.google.com/googleplay/android-developer/answer/17594752?hl=en) |
| 124 | Privacy policy is live, accurate and linked in the app | Open the link, then compare it with what the app and SDKs send | Store rule | Every app | [mobile-app-release-skills](https://github.com/Ashutoshwahane/mobile-app-release-skills) |
| 125 | Data safety form matches reality | List every SDK from the build files, then answer | Store rule | Every app | [app-store-compliance repo](https://github.com/mjmirza/app-store-compliance) |
| 128 | Age and content ratings are answered honestly | Redo them when features change | Store rule | Every app | [app-store-compliance repo](https://github.com/mjmirza/app-store-compliance) |
| 129 | Reviewers can get into everything | Working demo login, live server, and notes for hidden features | Store rule | Every app | [mobile-app-release-skills](https://github.com/Ashutoshwahane/mobile-app-release-skills) |
| 131 | Screenshots show the real app, from this build | No other brands, no claims the app cannot meet | Store rule | Every app | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 132 | Digital goods use store billing, and Restore works | Buy, cancel, restore and reinstall with a test account | Store rule | App sells something | [mobile-app-release-skills](https://github.com/Ashutoshwahane/mobile-app-release-skills) |
| 134 | You hold the rights to every font, image and sound | Keep a list with licences | Store rule | Every app | [mobile-app-release-skills](https://github.com/Ashutoshwahane/mobile-app-release-skills) |
| 135 | Roll out in stages | Small percentage first, then check crashes before each step up | Must | App update | [mobile-app-release-skills](https://github.com/Ashutoshwahane/mobile-app-release-skills) |
| 136 | You know how to stop a bad release | Written steps: halt rollout, turn off the flag, ship a fix. You cannot pull it back off phones | Must | Every app | judgement |
| 138 | Release notes say what really changed | Compare with the merged PRs | Must | Every app | [store-ready skill](https://github.com/oguzhandemiroz/store-ready) |
| 139 | Crashes and reviews are checked daily in the first week | Put it in your calendar | Must | Every app | judgement |

# Feature rows

Read by `/shape` and `/tickets`. Keep the rows whose **Applies when** fits the feature. Each becomes an acceptance criterion, even if the idea never mentioned it.

**A row can add a line to a slice. It never creates one.**


## Never loses data

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 10 | Typed text survives the app being killed in the background | Type, go to background, kill the process, reopen from Recents, check the text | Must | Screen takes input | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 11 | Rotation and folding lose nothing | Rotate in the middle of a task. Test apart from process death, they fail differently | Must | Screen holds state | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 14 | Back never throws away work silently | Press back with unsaved input: it saves or asks | Must | Screen takes input | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 15 | Every database change has a migration, and it is tested | Migration test from each released version. No destructive fallback in release builds | Must | Saved data changes | judgement |
| 19 | A save that fails says so and keeps the input | Force a failed save: full disk or no network | Must | App saves user data | judgement |
| 20 | Delete asks first or can be undone | Delete something, then get it back | Should | User can delete things | judgement |
| 21 | Sync conflicts have a rule | Edit the same item on two devices offline, then reconnect | Must | Data syncs | judgement |

## Clear and easy to use

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 26 | Empty, loading, error and offline states are designed | One screenshot of each state | Must | Any new screen | this workflow |
| 33 | Back button and back gesture both behave normally | Test both, including from a deep link | Must | Navigation changes | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 35 | Error messages say what happened and what to do | Read each one aloud. No codes, no blame | Must | Screen can fail | judgement |
| 37 | Dates, times and time zones are right | Test 12 and 24 hour, a time zone change and daylight saving | Must | App shows or schedules times | judgement |

## Doesn't break

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 53 | Works offline, or says clearly that it cannot | Airplane mode at launch and in the middle of a task | Must | App uses the network | judgement |
| 54 | Handles slow, failing and malformed server answers | Fake server: timeout, 500 error, empty and wrong data | Must | App uses the network | judgement |
| 55 | Retries do not repeat the action | Lose the connection during a send and check it happened once | Must | App sends data | judgement |
| 56 | Saying no to a permission does not break the app | Deny, then revoke in settings while the app is open | Must | App asks for permissions | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 57 | Works after a reboot | Reboot and check that schedules and widgets still work | Must | App schedules work or has a widget | judgement |

## Keeps you safe

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 67 | Permissions are asked for when needed, with a reason | Never at first launch. Each request names the feature | Must | App asks for permissions | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 69 | Only components meant for other apps are exported | android:exported is set on each one. Run the intent security skill | Must | Manifest changes | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 70 | PendingIntents are immutable | Search for FLAG_MUTABLE and justify each one | Must | Notifications, widgets or alarms | [Google android/skills](https://github.com/android/skills) |
| 71 | Deep links and incoming data are treated as untrusted | Open the app with broken and hostile links | Must | App has deep links or imports | [OWASP MASVS](https://github.com/OWASP/masvs) |
| 72 | WebViews cannot run untrusted code | No JavaScript bridge to untrusted pages, no file access | Must | App has a WebView | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 75 | Login uses current standards | Passkeys or OAuth with PKCE, no client secret in the app | Must | App has sign-in | [app-store-compliance repo](https://github.com/mjmirza/app-store-compliance) |
| 76 | Sign-in comes back by itself on a new Android phone | Restore Credentials tested with a device transfer. Play enforces this from April 2027 | Store rule | App has sign-in | [Android Developers Blog, Aug 2026](https://android-developers.googleblog.com/2026/08/app-quality-memory-optimization-secure-onboarding.html) |
| 77 | Logging out clears everything | Log out, then look for tokens, cache and database rows | Must | App has sign-in | [app-store-compliance repo](https://github.com/mjmirza/app-store-compliance) |
| 78 | Users can delete their account in the app | Delete an account and confirm the data is gone. Play also needs a web link | Store rule | App has accounts | [mobile-app-release-skills](https://github.com/Ashutoshwahane/mobile-app-release-skills) |
| 80 | Sensitive actions ask again | Biometrics or PIN before the action | Must | Payments or sensitive data | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 81 | Sensitive screens are hidden in Recents and screenshots | Open the app switcher on that screen | Should | Payments or sensitive data | [OWASP MASVS](https://github.com/OWASP/masvs) |
| 82 | The server checks permissions, not just the app | Call the API directly as the wrong user | Must | App has a backend | judgement |
| 83 | Users agree before data goes to an outside AI | The app names who gets what data, before it is sent | Must | App uses cloud AI | [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) |

## Respects the phone

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 85 | Background work uses the right tool | WorkManager, not a long-running service | Must | App works in the background | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 86 | Works with Doze and App Standby | Force Doze with adb and check the work still happens later | Must | App works in the background | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 89 | Images are let go when the app is hidden | Bitmap memory under 200 MB in the background | Store rule | App shows images | [Android vitals](https://developer.android.com/google/play/vitals) |
| 90 | Exact alarms only when the exact minute matters | Otherwise use inexact scheduling. Exact alarms fall under a Play policy | Store rule | App has reminders | [Google android/skills](https://github.com/android/skills) |
| 91 | Each foreground service has a type and a Play declaration | Check the manifest and Play Console. Geofencing stops being allowed on 27 Jan 2027 | Store rule | App uses a foreground service | [Play policy deadlines](https://support.google.com/googleplay/android-developer/table/12921780) |
| 92 | Notifications are useful, grouped and easy to turn off | One channel per kind. No ads for other products | Store rule | App sends notifications | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 93 | The app still works with notifications off | Deny the permission and use the app | Must | App sends notifications | judgement |
| 94 | Uses approximate location unless it must be exact | Play tightens precise location on 27 Jan 2027 | Store rule | App uses location | [Play policy deadlines](https://support.google.com/googleplay/android-developer/table/12921780) |
| 95 | Uses the system picker for contacts and photos | Play requires the Contact Picker for most apps from 27 Jan 2027 | Store rule | App reads contacts or photos | [Play policy deadlines](https://support.google.com/googleplay/android-developer/table/12921780) |

## Easy to change

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 104 | Risky features can be switched off remotely | Turn the flag off and check the app copes. | Should | Risky feature | judgement |

## Tells you how it is doing

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 108 | Analytics events fire once, with the right values | Test each event, including after rotation | Must | Tracked action | owner |

## Store and release

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 133 | Subscription price and renewal are clear before buying | Read the paywall as a new user | Store rule | App has subscriptions | [mobile-app-release-skills](https://github.com/Ashutoshwahane/mobile-app-release-skills) |

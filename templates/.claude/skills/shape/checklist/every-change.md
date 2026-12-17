# Every-change rows

The same on every PR, so they are never written into a ticket. `/verify`, CI and the reviewers check them.

Rows 12, 13 and 30 need someone using the app. The owner does those by hand once, when a feature is finished.


## Does its job

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 1 | Every requirement in the spec has an acceptance criterion | Each criterion links to a test or a screenshot | Must | Every app | this workflow |
| 2 | Nothing was built that nobody asked for | A fresh reviewer compares the change with the spec | Must | Every app | this workflow |
| 3 | Anything unfinished is listed, with the reason | "Done", "left for another ticket" and "stuck" are separate lists in the PR | Must | Every app | owner |

## Never loses data

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 12 | Split screen and resizing lose nothing | Resize the window in the middle of a task | Must | Screen holds state | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 13 | Coming back from Recents or a locked phone returns to the same place | Lock, unlock, and reopen from Recents | Must | Every app | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |

## Clear and easy to use

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 22 | Text at 200% is readable, with nothing cut off | Screenshots at 100% and 200% font size for each screen | Must | Any UI change | owner |
| 23 | Works on the smallest phone you support | Screenshot at the smallest width | Must | Any UI change | judgement |
| 24 | Fills the screen on tablets and foldables | Run on a large-screen emulator in both orientations, no letterboxing | Must | Any UI change | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 27 | Light and dark theme both work | Screenshots in both | Must | Any UI change | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 28 | Touch targets are big enough | 48 dp | Must | Any UI change | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 29 | Contrast is high enough | 4.5:1 for small text, 3:1 for large text and graphics | Must | Any UI change | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 30 | Works with TalkBack | Complete the main task with the screen off | Must | Any UI change | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 31 | Icons and images have descriptions | Accessibility scan, then listen to one screen | Must | Any UI change | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 32 | Nothing sits under the status bar, navigation bar or keyboard | Open the keyboard on every input screen, with edge-to-edge on | Must | Any UI change | [Google android/skills](https://github.com/android/skills) |
| 34 | Works with reduced motion | Turn on the system setting and check animations | Should | App has animation | [app-store-compliance repo](https://github.com/mjmirza/app-store-compliance) |
| 36 | No text is hard-coded, and long languages fit | Pseudo-locale screenshots | Should | Any UI change | judgement |

## Feels fast

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 40 | The main thread is never blocked | No StrictMode warnings. Disk and network work is off the main thread | Must | Reads disk or network | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 44 | Lists have stable keys, and Compose does not redraw needlessly | Recomposition counts on the busiest screen | Should | App has lists | [Google android/skills](https://github.com/android/skills) |

## Doesn't break

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 47 | All existing tests pass, and none were removed or weakened | CI result plus the bar check | Must | Every app | this workflow |
| 48 | Every fixed bug leaves a test behind | The test fails without the fix | Must | Bug fix | judgement |
| 59 | No non-SDK or private APIs | Android lint | Must | Every app | [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) |

## Keeps you safe

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 61 | No keys, tokens or passwords in the code or the app file | Secret scan on the repo, then search the built app | Must | Every app | judgement |
| 65 | No personal data in logs, crash reports or analytics | Use the app with logging on, then read the output | Must | Every app | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 66 | Only the permissions it needs | Read the merged manifest of the release build. SDKs add permissions quietly | Store rule | Every app | [store-ready skill](https://github.com/oguzhandemiroz/store-ready) |
| 73 | Libraries have no known vulnerabilities | Dependency scan in CI | Must | Every app | [OWASP MASVS](https://github.com/OWASP/masvs) |

## Easy to change

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 96 | Follows the project conventions | A reviewer checks against the written rules, not memory | Must | Every app | this workflow |
| 97 | Every test can fail for the right reason | Break the code and see the test go red | Must | Every app | this workflow |
| 98 | Tests check results, not that a method was called | Fakes before mocks | Must | New logic | this workflow |
| 99 | The change is small enough to review properly | One ticket, one PR | Must | Every app | this workflow |
| 100 | Big decisions are written down | A decision record in the same PR | Must | App-wide choice | this workflow |
| 101 | Builds and passes on a clean machine | CI green, not just your laptop | Must | Every app | this workflow |
| 102 | Suppressed warnings are explained | Bar check lists them, and you decide | Must | Every app | this workflow |

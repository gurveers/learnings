# App-once rows

Decided once, before slice 0, and again only if the app changes direction. Never written into a feature ticket.


## Does its job

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 7 | The app is clearly different from similar ones | Compare name, icon and first screenshots with the closest five apps | Must | Every app | [store-ready skill](https://github.com/oguzhandemiroz/store-ready) |
| 9 | First launch makes sense to a new user | Clean install, no help given, on the smallest phone you support | Must | Every app | [app-store-compliance repo](https://github.com/mjmirza/app-store-compliance) |

## Never loses data

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 18 | Secrets are left out of backups | Read the backup rules: no tokens, keys or session data | Must | App stores secrets | [app-store-compliance repo](https://github.com/mjmirza/app-store-compliance) |

## Keeps you safe

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 62 | Secrets on the phone use Keystore | Read the storage code. EncryptedSharedPreferences is deprecated, so avoid it in new code | Must | App stores secrets | [OWASP MASTG](https://github.com/OWASP/mastg) |
| 63 | All traffic is encrypted | HTTPS only, cleartext off, network security config present | Must | App uses the network | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |
| 64 | Certificate pinning is a deliberate choice | If used, have a backup pin and a plan for rotation, or users get locked out | Should | High-risk app such as banking | [OWASP MASVS](https://github.com/OWASP/masvs) |
| 74 | Standard encryption only | No home-made algorithms, no fixed keys | Must | App encrypts data | [Android core app quality](https://developer.android.com/develop/quality-guidelines/core-app-quality) |

## Easy to change

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 105 | The server still supports older app versions | Run the previous app version against the new API | Must | App has a backend | judgement |

## Tells you how it is doing

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 109 | You know the one number that says the app is working | Written in the spec before building | Should | Every app | judgement |
| 111 | Users can contact you from inside the app | Send yourself a message through it | Must | Every app | [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) |

## Store and release

| No. | Check | How to prove it | Level | Applies when | Source |
|---|---|---|---|---|---|
| 118 | App ID and name are final | They cannot change after the first upload. Check trademarks first | Must | New app | [mobile-app-release-skills](https://github.com/Ashutoshwahane/mobile-app-release-skills) |
| 137 | You can make users update if you must | Test the forced update screen before you need it | Should | App has a backend | [OWASP MASVS](https://github.com/OWASP/masvs) |

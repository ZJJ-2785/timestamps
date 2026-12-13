# macOS

One universal app for Apple silicon and Intel Macs, macOS 11.3 or later. It
lives in the menu bar as the day ring (as in the Windows tray); the window
opens from its menu, and the Dock icon, the same live ring, shows only while
the window is open.

## Install

1. Unzip `Timestamps-<version>-macos.zip` and drag **Timestamps** into
   *Applications*.
   Open it from there: an app opened in Downloads runs from a temporary copy
   and can't start at login.
2. The app is signed ad hoc but not notarized by Apple, so macOS blocks the
   first start. Try to open it once, then go to *System Settings → Privacy &
   Security*, scroll down and click **Open Anyway** (on macOS 14 and earlier,
   Control-click the app and choose *Open* instead). Or, in Terminal:

   ```bash
   xattr -dr com.apple.quarantine /Applications/Timestamps.app
   ```

## Permissions

macOS asks for each of these separately. Timestamps keeps working without
them, recording less; missing Accessibility or Screen Recording is listed at
the top of its menu.

| Permission | What it is for | Without it |
| --- | --- | --- |
| **Accessibility** | Window titles and the document a window shows | Only app names (titles from Screen Recording, if allowed) |
| **Screen Recording** | Screenshots; window titles as a fallback | No screenshots. macOS applies it after Timestamps restarts |
| **Automation** (asked per browser) | The address of the current tab in Safari, Chrome, Edge, Brave, Arc, Vivaldi and Opera | No websites from that browser, unless the extension is installed |
| Notifications | Away prompts, stopwatch and countdown alerts | No banners |
| **Input Monitoring** (only if *Count keyboard and mouse use* is on) | Counting keys | Clicks, mouse distance and scrolling are still counted, keys are not. Applies at once |

They are in *System Settings → Privacy & Security*; missing Input Monitoring
is listed at the top of the menu too.

An app signed ad hoc (the default build) is a new app to macOS after every
update: its permissions stop applying, though System Settings may still show
them switched on. Then select Timestamps in each list, remove it with **–**,
add it again with **+** and switch it on (or run `tccutil reset All
io.github.zjj2785.timestamps` and allow them again).

### Keeping permissions across updates

Sign with a certificate instead: macOS then recognises every build signed
with it as the same app. Any code signing certificate works, including a
self-signed one: in *Keychain Access → Certificate Assistant → Create a
Certificate…*, choose *Identity type: Self Signed Root* and *Certificate
type: Code Signing*. Then build with its name:

```bash
MAC_SIGN_IDENTITY="Timestamps Signing" sh ./build-mac.sh
```

For releases built on GitHub, export the certificate with its private key
as a `.p12` and add it (`base64 -i cert.p12 | pbcopy`) as the `MAC_CERT_P12`
repository secret, with its password as `MAC_CERT_PASSWORD`. The first build
signed this way still has to be allowed once; later ones keep it.

## Differences from Windows

* Documents come from the window's open document (what the title bar's
  proxy icon shows), else the file name in the title, looked up with
  Spotlight.
* Firefox has no scripting interface: websites from Firefox need the browser
  extension (same steps as in the [user guide](guide.md#browser-extension-optional);
  the folder is `~/Library/Application Support/Timestamps/extension`).
* Shortcuts use ⌘ instead of Ctrl (⌘C/⌘V copy/paste a tag, ⌘F filter, ⌘K
  search); ⌘, opens Settings and ⌘W closes the window.
* Data lives in `~/Library/Application Support/Timestamps`. *Open at login*
  writes `~/Library/LaunchAgents/io.github.zjj2785.timestamps.plist`.
* To import ManicTime history, copy `ManicTimeReports.db` from the Windows PC
  and choose it in Settings → Data.
* *Update* (Settings → About) downloads the new app, puts it in place of the
  old one once Timestamps has quit, and opens it. When it can't replace the
  app (not in a folder you can write to, or opened from Downloads), it opens
  the release page instead. macOS may ask for the permissions again.

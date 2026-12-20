# Second Chrome on a Mac

Run a second Chrome as its own app, with its own icon in the Dock and in
Cmd+Tab. Useful for keeping two accounts apart: work and personal, two work
tenants, or a browser set aside for an AI agent.

<img src="previews/hero.png" width="170" alt="Chrome and Chrome Beta with a custom blue icon, side by side in the Dock">

## 1. Install a second Chrome

    brew install --cask google-chrome@beta

Chrome Beta is a separate app from Chrome. It keeps its own profiles, cookies,
logins and extensions in its own folder, and the two can run side by side.
Open it and sign in to the account you want it to hold.

You don't have to sign in to Chrome itself. On the "Sign in to Chrome" screen
you can choose Stay Signed Out and sign in on the websites instead (Gmail,
YouTube and so on). "Sign in with Google" on other sites works either way.
Signing in to Chrome only adds sync of bookmarks, passwords and history.

If you want a third, Chrome Dev (`google-chrome@dev`) and Chrome Canary
(`google-chrome@canary`) work the same way.

You can stop here. Beta already has its own icon, a Chrome logo with a "Beta"
label. The rest is for when you want an icon that is easier to tell apart.

## 2. Give it a custom icon (optional)

    brew install fileicon
    ./install.sh

With no arguments this puts the blue icon (`icons/blue.png`, shown above) on
Chrome Beta. To use another app or icon:

    ./install.sh "/Applications/Google Chrome Dev.app" icons/indigo.png

The first run is blocked by macOS, which shows a notification that the helper
"was prevented from modifying apps on your Mac", and another that it can run
in the background. Both are expected. To finish:

1. Open System Settings > Privacy & Security > App Management and turn on
   "Custom Icon for Google Chrome Beta".

   <img src="previews/app-management.png" width="484" alt="App Management in System Settings, with Custom Icon for Google Chrome Beta turned on">

2. Run the `launchctl kickstart` line that the script printed.
3. Run `killall Dock` if the Dock still shows the old icon.

To keep Chrome Beta in a fixed place in the Dock, right-click its icon and
choose Options > Keep in Dock.

To swap the icon later, run `./install.sh` again with the new icon. The helper
app is kept, so the permission stays.

To undo:

    ./uninstall.sh                                    # Chrome Beta
    ./uninstall.sh "/Applications/Google Chrome Dev.app"

## How it works

A custom icon on an app is lost each time the app updates, so a LaunchAgent
puts it back. It runs when the app's `Info.plist` changes (every update), at
login, and every 6 hours.

Chrome keeps updating itself on Google's schedule as usual. The setup never
blocks or delays an update, it only restores the icon afterwards.

The agent runs a small helper app, which runs `apply.sh`. macOS only lets
apps with the App Management permission change other apps, and going through
a helper means that only the helper needs it, not your terminal or bash.

Everything for one app lives in one folder, named after the app:

| Piece | Location |
|---|---|
| Icon, script, helper app, log | `~/Library/Application Support/custom-icon/<app-name>/` |
| LaunchAgent | `~/Library/LaunchAgents/local.custom-icon.<app-name>.plist` |

For Chrome Beta, `<app-name>` is `google-chrome-beta`. If the icon goes
missing, read `log.txt` in that folder first.

Notes:

- `--rebuild-helper` rebuilds the helper app. Its signature changes, so App
  Management must be turned on again, and the app shows its stock icon until
  it is. Remove the old entry from the App Management list.
- A helper built by an earlier version of this repo is listed in App
  Management as "applet". It keeps working. Use `--rebuild-helper` to get the
  clearer name.
- macOS still accepts the app as signed by its maker. `codesign --strict`
  reports the custom icon as "detritus", which is expected.
- Tested on macOS 27.3 with fileicon 0.3.5.

## Icons

`icons/` has eight ready-made Chrome icons on coloured tiles, named by
colour: `blue.png` (the default), `deep-blue.png`, `indigo.png`,
`pale-blue.png` and so on. Open
`icon-options.html` to compare them in a mock Dock. How they were designed and
how to build more is in [DESIGN-NOTES.md](DESIGN-NOTES.md).

## License

The scripts and docs are under the [MIT License](LICENSE). The icons contain
the Google Chrome logo, a trademark of Google LLC, which the license does not
cover. This project is not affiliated with or endorsed by Google.

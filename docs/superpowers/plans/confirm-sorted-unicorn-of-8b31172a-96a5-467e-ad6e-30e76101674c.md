# Finish the Xcode-route live reload test

## Context

Live reload works when saving from VS Code (`scripts/run_sim.sh --reload`, merged
in PR 174). The other route, where InjectionNext launches Xcode and a save made
in Xcode reloads the running app, is untested. The last attempt got as far as an
app running from that Xcode and connected, then stopped: pressing Cmd+S needs
Xcode in front, and focus kept landing on Safari and VS Code.

The new idea: do not need focus. Accessibility access to other apps' menus works
without bringing the app forward (probe above: Finder's menus read while VS Code
was in front), so click **File > Save** in Xcode's menu bar by script instead of
pressing a key. Nothing is typed anywhere, so it cannot land in the wrong window.

No repo files change. Everything runs on the iPhone Air simulator and is undone
at the end.

## Steps

1. Pre-checks: Xcode and InjectionNext closed, `main` clean, nothing building.
2. `open -g -a InjectionNext.app --args -projectPath <xcodeproj> -autoLaunchXcode YES`
   (both options needed; the first alone does not open Xcode). Wait until Xcode
   has the project.
3. Select "iPhone Air (27.2)" and run from Xcode (AppleScript `run`), same as the
   last attempt. Wait for the app, then confirm it is connected: TCP 8887 shows
   the app's process.
4. Open `WAFishMap/FishingMapView.swift` in Xcode and change the banner text in
   Xcode's editor (AppleScript `set text of source document`), not on disk.
5. Save with the menu: System Events, process "Xcode", File menu, "Save", clicked
   through accessibility. Check the file on disk changed (this is the signal that
   the save happened).
6. Wait about 30 seconds, then screenshot the simulator.
   **Pass:** new banner text on screen and the app's process id unchanged.
7. If the menu click does not write the file, try once the keypress version only
   if the front app is Xcode. Otherwise stop and report; do not retry blindly.
8. Undo: set the text back through the same route and save, confirm the banner
   returns, then quit Xcode without saving, close InjectionNext, close the app,
   and confirm `git status` is clean and `git diff` is empty.

## If it passes

Tick "Try live reload from an Xcode opened by InjectionNext" in `TASKS.md` and
change the "has not been tried end to end" sentence in `SETUP.md` to say it was
seen working on 2026-12-23. Do this on a branch (`xcode-route-confirmed`), push,
open a pull request, and leave the merge to Daniel unless asked.

## If it fails

Record what happened in `SETUP.md` (route unconfirmed, why) the same way, so the
note does not claim more than was seen. No code changes either way.

## Cost to you

Xcode opens and its window may come forward, but nothing is typed. The build uses
the processor for a few minutes. About two minutes in total.

# Confirm live reload for edits saved in VS Code

## Context

Live reload (InjectionNext) is installed and the app connects, but no saved edit
has been seen on screen. The setup that launches Xcode only reacts to a save made
in Xcode. You work in VS Code, so the goal is: save there, and the running app
updates. Everything runs in the background, with no windows over your game.

InjectionNext's other mode watches the project folder and reads Xcode build logs
to learn how to recompile a file. It needs three things the project lacks: a
build setting that writes the compile commands into the log, the app told where
the project is, and a build whose log sits where InjectionNext looks.

## Changes (on branch `live-reload`, pull request 174)

1. `WAFishMap.xcodeproj/project.pbxproj`, app target, Debug only:
   `EMIT_FRONTEND_COMMAND_LINES = YES`. Release is untouched.
2. `scripts/run_sim.sh`: add `--reload`. It
   - builds into `~/Library/Developer/Xcode/DerivedData/WAFishMap-reload`
     (InjectionNext watches there, not the script's usual `/tmp` folder, and
     this stays separate from Xcode's own build folder),
   - exports `SIMCTL_CHILD_INJECTION_PROJECT_ROOT="$ROOT"`,
   - opens InjectionNext in the background (`open -g`), failing with a message
     if it is not installed,
   - relaunches the app with `--terminate-running-process`.
   Without the flag the script behaves as before.
3. `SETUP.md`, "Live reload": make `scripts/run_sim.sh --reload` the VS Code way,
   keep the Xcode way, and note that a git operation during a session pauses
   reloading until the app is relaunched.
4. `TASKS.md`: tick the live reload line only if the test below passes.

No scheme or saved InjectionNext settings change. The project file already has
the linker flag, so InjectionNext's own project patching does nothing.

## Test (the proof)

1. Check nothing else is building and Xcode is closed.
2. Start InjectionNext's program directly in the background so its messages go to
   a log in the scratchpad.
3. `scripts/run_sim.sh --reload --no-location` on the booted iPhone Air
   simulator. `--no-location` keeps the "Location is off" banner on screen.
4. Screenshot with `xcrun simctl io`. Confirm the app is connected (port 8887).
5. Change the banner text in `WAFishMap/FishingMapView.swift` from outside
   Xcode. Screenshot again. **Pass:** new text on screen and the app's process id
   unchanged.
6. Change it back, confirm the old text returns, and confirm `git diff` on that
   file is empty.
7. Run `zsh -n scripts/run_sim.sh`, then the script without `--reload` once, to
   show the normal path still works.
8. Close what this started (InjectionNext, the simulator app).

If step 5 fails: read the InjectionNext log, try one fix for the cause it names
(the likely one is that it did not pick up the build log, fixed by rebuilding
while the app is connected). If it still fails, undo changes 1 to 3 and report
the log's reason instead of going further.

## After

Save to history, back up online, and update the description of pull request 174
with what was and was not verified. Merging stays with you.

**Cost to you:** a build or two uses the processor for a few minutes while you
play.

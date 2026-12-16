# Cat Timer

A floating animal timer for macOS 14 or later. Your companion stays above other windows and follows you across Spaces. The app has no Dock icon.

## Use the timer

- Click the animal to open or hide the timer. Closing the panel leaves the countdown running.
- Choose a preset, use the arrows, or click the hours and type six digits. For example, `013000` sets 1 hour and 30 minutes. You can edit minutes and seconds separately. The maximum is `99:59:59`.
- Press **Start**, Return, or Space to start. Return and Space also pause and resume. Escape closes the panel.
- Click the **gear** and open **Animals** to choose a cat, dog, bear, or crocodile.
- Open **Themes** to choose Linear (the default), Cream, Nord, or Rosé Pine. Your changes appear immediately, even during a countdown. Click **Done** to return to the timer.
- The animal naps during a countdown. At zero, it walks over to your pointer and shows **Time’s up!** With Reduce Motion enabled, it appears there immediately. The speaker button toggles the chime.
- Close the alert, repeat the timer or reset it to send the animal back to its original spot. Dragging it after it arrives saves a new spot.
- Drag the animal anywhere on the desktop. It swings around your grip as you move and settles upright on release. The swing respects macOS Reduce Motion.
- Drag the animal against either side to tuck it away. Click the peeking animal to use the timer or drag it back out.
- To quit, click the gear and choose **Close Timer**.

The app saves your animal, theme, position, sound preference and timer state locally. If the Mac sleeps through the deadline, the timer finishes when the Mac wakes. If you quit, the app can alert you only after you reopen it.

## Build and run

Use a Mac with Swift 5.10 or newer and Apple's Command Line Tools. No third-party packages are required.

```sh
./build.sh
open "dist/Cat Timer.app"
```

The script builds a release app for your Mac, renders the icon from the cat artwork and signs the bundle locally. Quit the running app before rebuilding. For a debug build, use `./build.sh debug`.

## Checks

Run `swift run TimerChecks` to check hour entry, countdown transitions, state restoration and window placement without installing Xcode.

For a manual check, start a one-hour timer and confirm it ticks down to `00:59:59`. Switch animals and themes in Settings and confirm the countdown continues. Then try a short timer with the panel closed and the widget tucked. At zero, move the pointer during the walk. Check that the animal stops beside it, the alert is visible and closing it returns the animal to the tucked position.

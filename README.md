# Cat Timer

A small floating calico for macOS 14 or later. The cat stays above your other windows and follows you across Spaces. It has no Dock icon.

## Use the timer

- Click the cat to open or hide the timer. Closing the panel leaves the countdown running.
- Choose a preset, use the arrows, or click the minutes and type four digits. For example, `0230` sets 2 minutes and 30 seconds. The maximum is 99 minutes and 59 seconds.
- Press **Start**, Return, or Space to start. Return and Space also pause and resume. Escape closes the panel.
- The cat naps during a countdown. At zero, it smiles and shows the timer. The speaker button toggles the chime.
- Drag the cat anywhere on the desktop. Drag it against the left or right edge to tuck it away. Click the peeking cat to use the timer, or drag it back out.
- Right-click the cat for positioning commands or **Quit Cat Timer**.

The app stores its position, sound preference and timer state locally. If the Mac sleeps through the deadline, the timer finishes when the Mac wakes. A quit app cannot alert you until you reopen it.

## Build and run

Use a Mac with Swift 5.10 or newer and Apple's Command Line Tools. No third-party packages are required.

```sh
./build.sh
open "dist/Cat Timer.app"
```

The script builds a release app for your Mac, renders the icon from the cat artwork and signs the bundle locally. Quit the running app before rebuilding. For a debug build, use `./build.sh debug`.

## Checks

Run `swift run TimerChecks` to exercise the countdown, state restoration and window placement without installing Xcode. For a manual check, start a short timer, hide the panel and tuck the cat. Confirm the timer reappears on screen at zero and the cat can be dragged back out.

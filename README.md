# Animal Timer

A floating countdown companion for **macOS 14 or later**. Your animal naps while you work, then walks over to your pointer when time’s up.

<p align="center">
  <img src="docs/animals/cat.png" width="22%" alt="Calico cat with a striped tail">
  <img src="docs/animals/dog.png" width="22%" alt="Golden puppy with floppy ears">
  <img src="docs/animals/bear.png" width="22%" alt="Brown bear with round ears">
  <img src="docs/animals/crocodile.png" width="22%" alt="Green crocodile with a toothy smile">
</p>

## Features

- **Four animals and four themes.** Choose a cat, dog, bear, or crocodile and pair it with Linear, Cream, Nord, or Rosé Pine.
- **A movable desktop widget.** Your animal floats above windows across Spaces, swings as you drag it, and peeks out from either edge of the screen.
- **Countdowns up to 99:59:59.** Six presets, custom durations, an optional chime, and a visual alert that respects Reduce Motion.
- **Local preferences.** The app remembers your animal, theme, position, sound, and countdown. If your Mac sleeps through the deadline, the alert appears when it wakes.

## Launch

**Already installed?** Open **Animal Timer** from Applications or Spotlight. Look for the animal on your desktop or peeking from an edge. There’s no Dock icon.

### Build from source

Requires Swift 5.10 or newer and Apple’s Command Line Tools. If needed, run `xcode-select --install` first. There are no third-party dependencies.

```sh
git clone https://github.com/charcaodev/desktop-widget-timer.git
cd desktop-widget-timer
./build.sh
open "dist/Animal Timer.app"
```

If you already have the repository, run just the last two commands from its root. The script builds and locally signs the app. You can close Terminal once the animal appears.

### Open automatically at login

1. Quit the running copy via **⚙ → Close Timer**. Copy `dist/Animal Timer.app` to **Applications** in Finder.
2. Open **System Settings → General → Login Items & Extensions** and find **Open at Login**.
3. Click **+**, select the installed **Animal Timer.app**, and click **Open**.

macOS launches the app directly at sign-in. No startup script is needed.

## Development

Use `./build.sh debug` for a debug build and `swift run TimerChecks` to run the checks. After rebuilding, replace the copy in Applications to use the new version at login.

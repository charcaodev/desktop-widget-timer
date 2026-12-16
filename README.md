# Cat Timer

Cat Timer is a floating countdown timer for **macOS 14 or later**. A cat, dog, bear, or crocodile naps on your desktop while you work. When time runs out, it walks over to your pointer and shows **Time’s up!**

## Launch Cat Timer

**Already installed?** Open **Cat Timer** from Applications or Spotlight. Look for the animal near the lower-right corner of your screen on first launch, or at its last saved position. The app has no Dock icon. Click the animal to open the timer.

### Build from source

You need Swift 5.10 or newer and Apple’s Command Line Tools. If the tools are missing, run `xcode-select --install` and finish the installation first. The project has no third-party dependencies.

If you haven’t cloned the repository yet, open Terminal and run the following commands.

```sh
git clone https://github.com/charcaodev/desktop-widget-timer.git
cd desktop-widget-timer
```

From the repository root, build and open the app.

```sh
./build.sh
open "dist/Cat Timer.app"
```

The build script creates and locally signs `dist/Cat Timer.app`. You can close Terminal once the animal appears.

### Install and open at login

1. Click the animal, then choose **⚙ → Close Timer** to quit the build you just launched.
2. In Finder, copy `dist/Cat Timer.app` into **Applications**. Open that copy for everyday use.
3. To launch automatically when you sign in, open **System Settings → General → Login Items & Extensions** (or **Login Items**).
4. Under **Open at Login**, click **+**, select the installed **Cat Timer.app**, and click **Open**.

macOS opens the app directly at sign-in. No Terminal command or startup script is needed. To disable automatic launch, select Cat Timer in the same list and click **−**.

## Start a countdown

Click the animal, choose **1m**, **5m**, **10m**, **15m**, **25m**, or **1h**, then click **Start**. For a custom duration, use the arrows or click the hours field and type six digits in `HH:MM:SS` order. For example, `013000` sets 1 hour and 30 minutes. The maximum is `99:59:59`.

| Action | Control |
| --- | --- |
| Start, pause, resume, or repeat | Click the main button or press Return or Space with the timer open. |
| Edit a duration | Click a field or use ← and → to select it. Type two digits or adjust with ↑ and ↓. |
| Reset | Click the circular arrow to restore the chosen duration. When already idle, it restores the 25-minute default. |
| Hide the panel and keep counting | Click the animal, click **×**, or press Escape. |
| Mute or enable the finish chime | Click the speaker icon. |
| Quit the app | Open the gear menu and choose **Close Timer**. |

## Move and customize the animal

- **Drag** the animal anywhere on the desktop. It floats above other windows, follows you across Spaces, swings around your grip, and settles upright when released.
- **Tuck it away** by dragging it to the left or right edge. Click the peeking animal to open the timer, or drag it back out.
- **Choose an animal** from **⚙ → Animals**. Pick a cat, dog, bear, or crocodile.
- **Choose a theme** from **⚙ → Themes**. Pick Linear (the default), Cream, Nord, or Rosé Pine. Changes apply immediately, even during a countdown.

## When time runs out

The animal leaves its spot to alert you beside the pointer. Dismiss the alert, repeat the timer, or reset it to send the animal back. Drag it after it arrives to save a new spot. With macOS **Reduce Motion** enabled, the animal skips the swing and appears beside the pointer immediately.

Cat Timer saves the animal, theme, position, sound preference, and countdown locally. If your Mac sleeps through the deadline, the alert appears when it wakes. If you quit the app, it can alert you only after you reopen it.

## Development

Quit the running app before rebuilding. Use `./build.sh debug` for a debug build. If you installed a copy in Applications, replace it with the rebuilt app to use the new version at login.

Run `swift run TimerChecks` to check countdown timing, hour entry, state restoration, drag rotation, screen placement, and the walk to the pointer.

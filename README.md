<div align="center">

<img src="docs/images/padthy-icon.png" width="112" alt="PadThy app icon: a trackpad with its left edge lit, shaped like the letter P">

# PadThy: trackpad controls for Mac

**Hold a key, and your Mac trackpad becomes a control pad.**<br>
Volume and brightness on the edges, music buttons on top, shapes you draw in the middle.

<a href="https://github.com/Madhav-Mukund/PadThy/releases/latest/download/PadThy.dmg"><img src="docs/images/download-padthy-for-mac.svg" width="248" height="56" alt="Download PadThy for Mac"></a>

<sub>Free and open source · macOS 15 or later · Apple silicon · <a href="#install">How to install</a></sub>

<br>

<img src="docs/images/mac-trackpad-volume-brightness-gestures.webp" width="100%" alt="PadThy in use: holding the right command key turns the Mac trackpad into a control pad. A finger slides the right edge to raise the volume, taps Play/Pause at the top, then draws a circle to open Mission Control.">

<sub>The map shows on your screen when you hold the key and wait. The trackpad itself looks the same as always.</sub>

</div>

<br>

> [!NOTE]
> PadThy, like the noodles. It's based on [Macropad](https://github.com/irfanabdulhameed/Macropad) by [Irfan Abdul Hameed](https://github.com/irfanabdulhameed), who designed and built the original app. [Madhav-Mukund](https://github.com/Madhav-Mukund) develops PadThy separately and added the [Track position](#move-through-a-song-or-video) slider and the [looks](#six-looks). Please report problems with PadThy [here](https://github.com/Madhav-Mukund/PadThy/issues), not to Irfan.

PadThy is a free Mac app that adds controls to the trackpad you already have. Hold <kbd>right ⌘</kbd> and slide, tap or draw. Let go, and it's a normal trackpad again. Nothing happens while the key is up, so you don't set anything off by accident.

## Volume and brightness on the edges

<p align="center"><img width="440" src="docs/images/mac-trackpad-fine-volume-steps.webp" alt="Sliding up the right edge of the trackpad changes the volume quickly. Moving the finger inwards changes it in much smaller steps."></p>

Slide the **right edge** for volume and the **left edge** for screen brightness.

Need an exact level? Move your finger inwards while you slide, and the steps get smaller.

Brightness follows the screen your pointer is on. **External monitors** work too, if they accept brightness over the cable (DDC/CI).

An edge can also scroll, zoom, switch tabs, undo, change desktops or dim the keyboard light.

### Move through a song or video

Set an edge to **Track position** to move through whatever is playing. Slide to choose a time, then lift your finger to jump there. A mark shows where you started. Nothing jumps while you slide, and letting go of the key first cancels.

In anything longer than ten minutes, the slide gets faster the further you go. Move your finger inwards for finer steps. It needs a player that tells macOS what it's playing and lets other apps change the position. Live streams don't work.

## Draw a shape to do something

<img src="docs/images/mac-trackpad-shapes-you-draw.png" width="100%" alt="Four trackpad gestures that work from the start: a circle opens Mission Control, a tick opens Notes, a roof shows the app's windows, and a corner shows the desktop">

Four shapes work from the start. Change what they do, or teach PadThy your own by drawing them a few times. A shape can open an app, a file or a link, run a Shortcut, press keys or type text.

### It tells you what it saw

When a drawing isn't clear, PadThy doesn't guess. It lays your line over the closest shape and asks. One click teaches it your way of drawing that shape.

<p align="center"><img width="440" src="docs/images/teach-a-trackpad-gesture.png" alt="PadThy isn't sure about a drawn tick. It shows the line over the closest shape with two buttons: This is a Tick, and New shape."></p>

## A different pad for every app

<img src="docs/images/mac-trackpad-layout-per-app.webp" width="100%" alt="The trackpad layout changes with the app in front: Safari, Figma, After Effects and Notes each get their own buttons and sliders">

Twelve layouts are ready to add: Safari, Chrome, Finder, Notes, Mail, Calendar, Photos, Music, Figma, After Effects, Visual Studio Code and Keynote. You can also make one for any other app. Volume stays on the right edge in all of them, so your hand always knows where it is.

## Six looks

<img src="docs/images/six-looks-for-the-trackpad-map.png" width="100%" alt="The trackpad map in six looks: Rim light, Tuner, Colour fields, Halftone, Signpost and Classic">

Each look shows a level in its own way: a lit edge, a needle on a dial, a block of colour, growing dots or a big arrow. **Classic** is the plain one and uses your Mac's accent colour. Pick one under **Look** in the settings. Every look comes in light and dark, and follows your Mac unless you choose.

## Make it yours

<picture>
<source media="(prefers-color-scheme: dark)" srcset="docs/images/padthy-settings-dark.png">
<img src="docs/images/padthy-settings-light.png" width="100%" alt="PadThy settings: a picture of the trackpad where you click a part to change what it does">
</picture>

Click a part of the pad to change it, and drag a border to resize it. You can also:

- choose another key to hold: ⌘, ⌥ or ⇧ on either side, left ⌃, or fn
- double-tap the key to keep the pad on, so you can use it with one hand
- set how strong the ticks under your finger feel, or turn them off
- place the indicator at the bottom of the screen or beside the pointer

## Install

1. **[Download PadThy.dmg](https://github.com/Madhav-Mukund/PadThy/releases/latest/download/PadThy.dmg)**, open it, and drag **PadThy** onto **Applications**.
2. Open PadThy. It isn't notarized by Apple, so macOS stops it the first time. Click **Done**.
3. Go to **System Settings › Privacy & Security**, scroll down, and click **Open Anyway**. You only do this once for each version.

You can also [build it yourself](#build-it-yourself).

Coming from Macropad? Turn off **Open at login** in it, quit it and move it to the Trash, because the two would react to the same touches. PadThy copies your Macropad settings the first time it starts.

A short introduction then takes you through the key, an edge, the map and your first shape.

> [!NOTE]
> All of PadThy's features have been used on a real trackpad, on one Mac. To see what works on yours, open **Trackpad check** in the app. It goes through the parts one by one. Some music players may not respond.

### What needs a permission, and what doesn't

| No permission needed | Needs the Accessibility permission |
|---|---|
| Volume, mute, screen brightness, keyboard light | Pressing a keyboard shortcut or typing text |
| Play, next, previous and track position | Scroll, zoom, undo and tab sliders |
| Mission Control, app windows, show desktop, lock screen | The buttons in most ready-made app layouts |
| Opening an app, file or link, and running a Shortcut | |

PadThy asks only when you add something from the right column. If you say no, the rest keeps working. From macOS 27 the permission has a longer name, and the app tells you which one to look for. If you turned it on and nothing changed, PadThy offers to restart itself, because macOS sometimes needs that.

## A free alternative to paid trackpad apps

Looking for a free **BetterTouchTool alternative** for trackpad gestures, or a free **ZincWolf Trackpad alternative**? Here is how PadThy compares with the paid Mac apps people use for this.

| Paid app | Price | What it's for | What you get with PadThy |
|---|---|---|---|
| [BetterTouchTool](https://folivora.ai/) | $15, or $25 for lifetime updates | Customizing trackpads, mice and much more. It can do far more than PadThy | One ready-made pad with a map on screen, and little to set up |
| [ZincWolf Trackpad](https://zincwolf.app/trackpad) | $19.99 for one Mac, no trial | Hold a key for edge sliders, top buttons and a draw pad. Needs Accessibility | The same idea for free. Sliders, music buttons and starter shapes don't ask for that permission |
| [EdgeBar](https://edgebar.xyz/)<br>[Haptiker](https://haptiker.app/)<br>[Slidr](https://setapp.com/apps/slidr) | $9<br>$7.99<br>from $4.99 | Sliding along the edges of the trackpad for volume, brightness and a few more controls | Edge sliders, plus a row of buttons, shapes you draw and a different layout for every app |

PadThy doesn't move windows and doesn't add a middle click. If that's what you need, one of the paid apps is the better choice.

<sub>Prices are from each maker's page or store listing on 25 December 2026. The names belong to their owners. PadThy isn't connected to any of them.</sub>

## Questions

<details>
<summary><b>How do I change the volume with my Mac trackpad?</b></summary>
<br>
Hold right ⌘ and slide one finger up or down the right edge. Move the finger inwards while sliding for smaller steps.
</details>

<details>
<summary><b>Can I change an external monitor's brightness from the trackpad?</b></summary>
<br>
Yes, if the monitor accepts it. Move the pointer to that monitor, hold right ⌘ and slide the left edge. If nothing happens, turn on DDC/CI in the monitor's own menu. This was tested on a Dell and a BenQ monitor.
</details>

<details>
<summary><b>Does PadThy work with a Magic Trackpad?</b></summary>
<br>
It's made for the trackpad in a MacBook and for the Magic Trackpad. Open <b>Trackpad check</b> in the app to see what works with yours.
</details>

<details>
<summary><b>Can I try it without a trackpad?</b></summary>
<br>
Yes. The app opens on a practice pad where your mouse is the finger.
</details>

<details>
<summary><b>Do right ⌘ shortcuts still work?</b></summary>
<br>
Yes. As soon as you press another key, the pad steps aside, so right ⌘ and C still copies.
</details>

<details>
<summary><b>How much does it slow down my Mac?</b></summary>
<br>
Very little. The app is 2.3 MB and uses about 45 MB of memory once you've used it, measured on an M4 MacBook Air.
</details>

<details>
<summary><b>Is this a hardware macro pad?</b></summary>
<br>
No. A macro pad is a small extra keyboard. PadThy is an app that gives your Mac's trackpad the same kind of quick controls, with nothing to buy.
</details>

<details>
<summary><b>Why isn't it on the App Store?</b></summary>
<br>
Reading finger positions uses a private part of macOS, and the App Store doesn't allow that. It also means a macOS update could break the app until it's fixed.
</details>

## Privacy

PadThy never goes online. It has no account and no analytics, and your settings stay in one file on your Mac. While you use your Mac, it sees that the hold key is down and that another key was pressed, never which one. The only keys it saves are the shortcuts you record yourself. Read the full policy in [PRIVACY.md](PRIVACY.md).

## Build it yourself

You need a Mac with Apple silicon, macOS 15 or later, and Apple's Command Line Tools (`xcode-select --install`). You don't need Xcode.

```bash
git clone https://github.com/Madhav-Mukund/PadThy.git
cd PadThy
./build.sh
open PadThy.app
```

| Command | What it does |
|---|---|
| `PadThy.app/Contents/MacOS/PadThy --selftest` | Runs 367 checks |
| `./stress.sh` | Tries to break the app. Hidden, and never touches your settings, sound or screens. Also `quick`, `memory`, `threads` and `cost` |
| `./dmg.sh` | Packs the app into `dist/PadThy.dmg` |
| `./pictures.sh` | Draws the pictures on this page from the app's own interface |

A build of your own is signed only for your Mac, and macOS forgets the Accessibility permission each time you build. To avoid that, sign with a certificate of your own: `SIGN_ID="name" ./build.sh`.

## License

[MIT](LICENSE). PadThy is based on [Macropad](https://github.com/irfanabdulhameed/Macropad), © 2026 [Irfan Abdul Hameed](https://github.com/irfanabdulhameed). The Track position slider and the looks were added by [Madhav-Mukund](https://github.com/Madhav-Mukund).

Touch reading, holding the pointer and shape matching build on [HoldPad](https://github.com/Razgas/HoldPad) by Razgas. Monitor brightness follows [m1ddc](https://github.com/waydabber/m1ddc) by waydabber. Both are MIT too. Track position uses [mediaremote-adapter](https://github.com/ungive/mediaremote-adapter) by Jonas van den Berg and contributors, under the BSD 3-Clause License. All their notices are in [Licences.txt](Resources/Licences.txt).

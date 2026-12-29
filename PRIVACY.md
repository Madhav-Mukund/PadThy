# Macropad privacy policy

This policy covers [Madhav-Mukund's version of Macropad](https://github.com/Madhav-Mukund/Macropad). Owner: [Madhav-Mukund](https://github.com/Madhav-Mukund). Last updated: 29 December 2026.

Macropad was created by [Irfan Abdul Hameed](https://github.com/irfanabdulhameed), who isn't responsible for this version.

Read it on the web: https://github.com/Madhav-Mukund/Macropad/blob/main/PRIVACY.md

## In short

Macropad never goes online. It has no account, no analytics and no update check. Everything it knows stays on your Mac.

## What Macropad stores, and where

One settings file, in `~/Library/Application Support/Macropad`. It holds:

- Your pad, your app layouts and your other settings.
- The shapes you teach it, as the lines you drew.
- What you chose for each part of the pad: the shortcuts you recorded, and the text, links, apps, files and Shortcuts you picked.

If that file can't be read one day, Macropad keeps a copy of it in the same folder before it starts a new one.

## What Macropad reads while it runs

- **Finger positions on the trackpad.** They are used only while the pad is on or one of the app's own pages shows them. They are not kept, except in the shapes you teach it.
- **Whether the hold key is down**, and how many keys and clicks happened while you held it. That is how the pad steps aside for a shortcut. While you use your Mac, it never learns which key you pressed. The one exception is a shortcut you record yourself in Macropad's settings, which is saved with your settings.
- **Which app is in front**, to show the right layout. It also remembers which apps you used since it started, so the Last app action can go back to one. It forgets that list when it quits.
- **The names of your Shortcuts.** It asks macOS for them only when you choose to run one from the pad, to show you the list.
- **The volume and brightness** of your Mac and its screens, to change them.

- **What is playing**, only if you put Track position on an edge: the app that plays it, the title, artist, album, length and position. Macropad asks macOS for this once when it starts or when you add the slider, when your finger lands on that edge, and again just before it jumps. It uses it to show the time and to make sure it moves the right track. It is never saved to disk, and it is gone when Macropad quits.

## What leaves your Mac

Nothing that Macropad sends. But you can put a link, an app or a Shortcut on the pad, and those can go online by themselves when you use them. A link opens in your browser. From there, that website's or app's own privacy policy applies.

## What Macropad never does

Macropad has no ads, no analytics, no accounts and no sync. It does not sell or share your data, and it does not track you.

## Permissions Macropad asks for, and why

- **Accessibility** (macOS 27 uses a longer name). Asked for only when you add something that presses keys, scrolls or types for you. Macropad uses it for that and nothing else. To take it back, turn Macropad off in System Settings, Privacy & Security, Accessibility.
- **Open at login** (optional). Only if you switch it on. You can switch it off in Macropad's settings.

## How to delete your data

- In Macropad, open Settings, then General, then **Reset everything**. This erases your layouts and shapes.
- To remove it all, quit Macropad, then delete the app and the folder `~/Library/Application Support/Macropad`.

## Changes to this policy

If this policy changes, the new version will be on this page with a new date at the top.

## Contact

Open an issue at [github.com/Madhav-Mukund/Macropad/issues](https://github.com/Madhav-Mukund/Macropad/issues). Please don't put private information in a public issue. Say you want to talk privately, and we will find a way.

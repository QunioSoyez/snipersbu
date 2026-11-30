# Sniper\*SBU — Playtest Guide (Zone 1)

Nov 30, 2026 · @Michael Barnes

## What you're testing

You're the first players of **Sniper\*SBU**, a cartoon sniper game where you ride the T.O.A.S.T. through a forest and shoot bread monsters. This test is **Zone 1**: one ride around the forest, about 74 seconds, ending at a finish line with your score on a piece of toast.

Play it a few times, try to beat your best score, and tell Dad what was fun, confusing or broken. Everything is placeholder art for now (gray-ish trees, simple blob monsters), so judge how it *plays*, not how it looks.

Setup takes about 10 minutes the first time. After that, starting the game takes two clicks.

## Before you start: read these first

- **You need a Windows PC** with a mouse (a trackpad works, but holding the right button to zoom is much easier with a mouse).
- **Get exactly Godot 4.6.2**, the plain **Windows** version, not the **.NET** one. The game is built with 4.6.2; a different version may ask to convert the project. If it ever asks to convert or upgrade, click **Cancel** and check your version.
- **Godot doesn't install.** It's a single program in a ZIP file. You unzip it and run it, so put it somewhere you'll find again (like a `Games` folder).
- **Unzip both ZIP files** (Godot and the game). Double-clicking a ZIP only *looks* inside it; programs run from inside a ZIP won't work properly.
- **Watch for a folder inside a folder.** Windows' Extract All often makes `snipersbu-main\snipersbu-main`. The right folder is the one that has the `project.godot` file in it.
- **You'll see the game's editor (the workshop it's built in).** That's normal. You just press Play. Please don't change or save anything in the editor; if it asks to save when you close it, choose **Don't Save**.
- **The first time you open the project, Godot spends a minute or so importing** (a progress bar). Let it finish.

## Setup, step by step

**Part 1: Get Godot 4.6.2 (the game engine)**

1. Open [the Godot 4.6.2 download page](https://godotengine.org/download/archive/4.6.2-stable/).
2. Under **Windows**, click **x86\_64**. Not the one under "Windows - .NET".
3. A ZIP downloads, named something like `Godot_v4.6.2-stable_win64.exe.zip`.
4. Make a folder for it, for example `C:\Games\Godot`. Move the ZIP there, right-click it, choose **Extract All…**, then **Extract**.
5. Inside you'll see `Godot_v4.6.2-stable_win64.exe` (and maybe a `_console` version, which you can ignore). Double-click the one **without** `console` in the name.
6. If a blue **"Windows protected your PC"** box appears, click **More info**, then **Run anyway**.
7. Godot opens its **Project Manager**, a list of projects (empty for now). Leave it open.

**Part 2: Get the game**

1. Open [the game's GitHub page](https://github.com/QunioSoyez/snipersbu).
2. Click the green **Code** button, then **Download ZIP**. You get `snipersbu-main.zip`.
3. Move it to `C:\Games`, right-click, **Extract All…**, then **Extract**.
4. Open the new folder and find the one that has **`project.godot`** in it (see the folder-inside-a-folder note above). Remember where it is.

**Part 3: Open the game in Godot and play**

1. In Godot's Project Manager, click **Import**.
2. Browse to the game folder from Part 2, select **`project.godot`**, and open it.
3. Click **Import & Edit** (on some versions it's just **Import**, then double-click the project in the list).
4. Wait for the import progress bar to finish (about a minute the first time).
5. Press **F5**, or click the **▶ Play** button at the top right of the editor. The title screen opens in its own window.

**Next time:** open Godot, double-click **SniperSBU** in the project list, and press **F5**.

## How to play

| Do this | Control |
| --- | --- |
| Look around | Move the mouse |
| Scope in (zoom) | **Hold** right mouse button; keep holding to zoom in further |
| Fire | Left mouse button |
| Pause menu | **Esc** (Esc again to resume) |
| Skip the title or score animation | Any key or click |
| Menus | Mouse, or arrow keys + Enter |

**Scoring:** the closer to a monster's center you hit, the more points you get.

| Hit | Points |
| --- | --- |
| PERFECT TOAST (dead center) | 100 |
| GREAT | 50 |
| GOOD | 25 |
| EDGE | 10 |

There are **12 bread monsters** around the forest, and each one needs one hit. The ride goes once around and stops at the **FINISH** ribbon. Your score shows on a piece of toast: total points, monsters hit, accuracy, Perfect Toasts and your **best score** (it says **NEW BEST!** when you beat it). Shots that miss count against your accuracy.

**Settings** (title screen or pause menu): mouse sensitivity, Invert Y and Fullscreen. They're saved for next time.

## Playtest checklist

Try each of these at least once and tick it off:

- [ ] Watch the title animation once, then start the game again and skip it with a key
- [ ] Read **How to Play** from the title screen
- [ ] Play one full ride without changing anything and note your score
- [ ] Play again and try to beat it (did you get **NEW BEST!**?)
- [ ] Play a ride where you only shoot while zoomed in, and one where you mostly don't zoom
- [ ] Pause mid-ride with **Esc**, then resume (by clicking RESUME and by pressing Esc)
- [ ] Pause and press **RESTART**
- [ ] Change mouse sensitivity and try **Invert Y** and **Fullscreen** in Settings
- [ ] Close the game, start it again: are your settings and best score still there?
- [ ] At the score toast, try **PLAY AGAIN** and **TITLE**
- [ ] Try to break it: click a lot, press random keys, Alt-Tab out and back

## Tell Dad

After you've played a few rides, answer these (a text or a quick list is fine):

1. What were your best score and accuracy?
2. What was the most fun part?
3. What was confusing or annoying? (Controls, zoom, menus, anything.)
4. Did the zoom feel too slow, too fast or about right? Mouse sensitivity?
5. Were any monsters too hard to find, or too easy?
6. Was one ride the right length, too short or too long?
7. Did anything break, freeze or look wrong? Say what you were doing, and take a screenshot if you can (**Windows + Shift + S**).
8. One thing you'd add or change.

## Troubleshooting

| Problem | Fix |
| --- | --- |
| Godot says it can't open or import the project | You picked the wrong folder. Pick the folder that has `project.godot` directly in it. |
| Godot asks to convert or upgrade the project | Click **Cancel**. You have the wrong Godot version; get 4.6.2 from the link in Setup. |
| "Windows protected your PC" | Click **More info**, then **Run anyway**. |
| Nothing happens when you double-click Godot, or it errors right away | Make sure you extracted the ZIP first and are running the `.exe` from the extracted folder. |
| The mouse is stuck inside the game window | Press **Esc** to pause; that frees the mouse. |
| The game window is small | Settings, then **Fullscreen**. |
| Mouse look is too fast or slow | Settings, then **Mouse sensitivity**. |
| You want to reset your best score | Close the game, delete `scores.cfg` in `%APPDATA%\Godot\app_userdata\SniperSBU` (paste that path into File Explorer's address bar). |
| Godot shows red error text at the bottom while playing | Keep playing if you can, and take a screenshot of the error for Dad. |
| Anything else | Close the game window and press **F5** in Godot again. Still stuck? Tell Dad. |

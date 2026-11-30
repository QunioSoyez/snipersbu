# Sniper*SBU — Start Screen + Pause Menu Design

Date: 2026-11-30 · Status: **Approved and implemented (2026-11-30)** — see §10
Parent docs: `concepts/SniperSBU-Design.md`, `docs/superpowers/specs/2026-11-29-zone1-core-design.md`

## 1. Intent

Michael is getting the game ready to **show to other people**. Today F5 drops
straight into the forest and Esc only frees the mouse while the ride keeps going.
A first-time player needs a real front door (title, how to play, settings) and a
real pause. Their mouse may feel different from Michael's, so sensitivity must be
adjustable and remembered.

## 2. Goals

1. **Title screen** (new main scene) with the bread-slice logo **popping up out of the
   title text like toast from a toaster**, then the menu: PLAY · HOW TO PLAY · SETTINGS · QUIT.
2. **Pause menu** on Esc during the ride: RESUME · RESTART · HOW TO PLAY · SETTINGS ·
   QUIT TO TITLE. The game fully freezes (rail, creatures, particles, tweens).
3. **How to Play** panel: controls + one line on scoring tiers. Shared by both menus.
4. **Settings** panel: mouse sensitivity (slider), invert-Y, fullscreen. Applies live,
   saved to `user://settings.cfg`, loaded on start. Shared by both menus.
5. Bright cartoon look matching the art direction (toast/bread palette, chunky outlined text).

## 3. Non-goals (later)

Volume/audio settings (no sound yet), key rebinding, intro/briefing, zone select,
results screen, gamepad support, final font/art.

## 4. Anti-goals

- A title animation that makes people wait: it is skippable and short.
- A menu click leaking through as a rifle shot.
- Anything still moving or scoring while paused.
- Settings that reset every launch.

## 5. Approaches considered

- **A) Separate title scene + pause menu overlay in the level — chosen (Michael).**
  `title_screen.tscn` is the main scene; Play loads the zone; the pause menu is a
  `CanvasLayer` in the zone that keeps processing while the tree is paused; shared panel
  scenes; a small `Settings` autoload. Standard Godot layout; later zones plug in.
- **B) Title as an overlay on the frozen Zone 1.** Free live backdrop, but the menu is
  tied to Zone 1 and Restart / Quit-to-title need flags to avoid re-showing the title.
- **C) A "game shell" root scene that swaps levels.** Most structure (would also host
  results/shop later); more machinery than two menus need. Can grow into it from A.

## 6. Design

### 6.1 Screens

```
TITLE                                   PAUSE (over the frozen, dimmed forest)
        [ bread-slice logo ]                         PAUSED
           SNIPER*SBU                              > RESUME
       Special Bread Unit                            RESTART
          > PLAY                                     HOW TO PLAY
            HOW TO PLAY                              SETTINGS
            SETTINGS                                 QUIT TO TITLE
            QUIT
```

- Buttons work with mouse and with keyboard (arrows / Enter, via Godot focus);
  the first button gets focus when a menu opens.
- HOW TO PLAY and SETTINGS open as panels in place of the button list, with a BACK
  button; **Esc also goes back** from a panel.
- **How to Play** text: Mouse = look · Hold right mouse = scope (keep holding to zoom
  further) · Left mouse = fire · Esc = pause · "Hit dead center for PERFECT TOAST!" with
  the four tiers and points (Perfect Toast 100 · Great 50 · Good 25 · Edge 10), read from
  `Scoring.TIERS` so it never drifts from the real values.
- **Settings:** Mouse sensitivity slider (multiplier 0.25×–3.0×, default 1.0×, shown as
  e.g. "1.0×"), Invert Y (checkbox, default off), Fullscreen (checkbox, default off).

### 6.2 Title animation ("toaster pop")

The title text is the toaster slot; the logo starts hidden behind/below it.
1. (optional, ~0.3 s) a small "toasting" shimmy of the title text.
2. **Pop:** the logo shoots up out of the text, overshoots, and settles above it with a
   squash-and-stretch bounce and a small wobble (~1.0 s, back/elastic easing).
3. "Special Bread Unit" and the buttons fade in (~0.3 s).

- The text visually covers the bottom of the logo during the pop (logo is clipped at the
  slot line and drawn behind the text), so it reads as coming out of a slot.
- Total ≈ 1.5 s. **Any click or key skips** to the finished state.
- Plays on game launch only. Returning via QUIT TO TITLE shows the finished screen.

### 6.3 Title background

A small **forest diorama** in the title scene: sky, ground, a few of the existing
placeholder trees/rocks and a couple of blobs, with a camera slowly drifting/orbiting.
(The real Zone 1 scene isn't reused here because it contains the rig, which captures
the mouse and runs the HUD.)

### 6.4 Pause behavior

- **Esc during the ride** → `get_tree().paused = true`, mouse visible, dim overlay +
  pause menu. The pause menu's `process_mode = ALWAYS`; everything else pauses.
- **Esc again or RESUME** → unpause, recapture the mouse. The menu click is consumed
  by the button, so it never fires a shot.
- **Window loses focus (alt-tab) during the ride** → auto-pause.
- On pause the scope resets (zoomed out, overlay off), so a right-button release missed
  while paused can't leave it stuck scoped.
- **RESTART** → unpause and reload Zone 1 (points back to 0).
- **QUIT TO TITLE** → unpause and load the title (animation skipped).
- The old "Esc frees the mouse, click recaptures it" code in `ToastRig` is removed; the
  pause menu replaces it.

### 6.5 Settings storage

- Pure, testable data/logic: defaults, clamping, read/write a `ConfigFile`
  (section `[controls]`: `sensitivity`, `invert_y`; `[display]`: `fullscreen`).
  A missing or damaged file gives defaults.
- A small autoload `Settings` loads on start, applies fullscreen, saves on change, and
  emits a `changed` signal.
- `ToastRig` multiplies its look sensitivity by the setting and flips pitch when invert-Y
  is on. If the `Settings` autoload isn't there (headless tests), it uses defaults.

### 6.6 Display

`project.godot`: stretch mode `canvas_items`, aspect `expand`, base size 1920×1080, so
menus and HUD scale with the window (on Michael's 2560×1080 screen the HUD looks as it
does now). Fullscreen = borderless fullscreen.

### 6.7 Look

Toast/bread palette (crust brown, butter yellow, cream), dark outlines like the creatures.
Buttons are chunky rounded toast-colored panels, hover/focus = brighter + slight scale-up.
One shared `Theme` resource. Font: Godot's default font, large, thick dark outline
(placeholder until Michael picks a chunky cartoon font).

### 6.8 Logo asset

The SVG in `SniperSBU\images\` is **black line art only**. Claude makes a placeholder copy
for the title with a toast-colored fill inside the outline, in `assets/logo/`. Michael's
originals are untouched; the final logo can be swapped in later.

## 7. Claude's calls (Michael to check)

- Keyboard navigation of menus included (cheap with Godot focus).
- Esc backs out of panels; Esc resumes from the pause menu.
- Auto-pause on alt-tab.
- Title animation plays on launch only.
- Sensitivity as a 0.25×–3.0× multiplier; fullscreen default **off** (so F5 testing
  stays windowed).
- Title background is its own small diorama, not the real Zone 1.
- Stretch/base-size change in `project.godot` (affects HUD scaling on other window sizes).
- Placeholder font = Godot default with outline.

## 8. Left to the builder

Exact node names, file split between `scenes/ui` and `scripts/ui` (+ `scripts/core` for
settings), tween timings within the stated totals, diorama layout, button styling details,
how the logo fill is produced.

## 9. Testing

Headless tests for: settings defaults/clamping/save-load round trip/bad file; look math
with sensitivity multiplier and invert-Y; pause toggle (paused state, scope reset, mouse
mode intent); title skip → finished state; "returning to title" skips the animation;
How-to-Play tier text built from `Scoring.TIERS`. In-game checklist for the animation
look, menu feel, and that no menu click ever fires a shot.

## 10. As built (2026-11-30)

- Built as designed (approach A). 87 headless tests.
- Test runner: `T.allow_errors(substring)` lets a test expect a specific logged error (used for the damaged-settings-file test).
- Panels have `focus_default()` so the menus can place keyboard focus.
- `PauseMenu.level_path` (empty = current scene) and an injectable `change_scene` on both menus, so Restart / Quit to Title / Play are testable without switching scenes in the runner.
- Diorama rocks use uniform scale: Jolt can't scale their sphere collision unevenly.

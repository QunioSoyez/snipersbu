# Sniper*SBU — Finish Line + Results (Final Score) Design

Date: 2026-11-30 · Status: **Approved and implemented (2026-11-30)** — see §10
Parent docs: `concepts/SniperSBU-Design.md`, `docs/superpowers/specs/2026-11-30-start-screen-pause-menu-design.md`

## 1. Intent

Zone 1 currently loops forever, so a run never ends and nobody sees how they did.
Michael is getting the game ready to **show to other people**: a run needs a clear,
fun ending and a final score that makes them want "one more go". This is the
"results screen" step of the demo flow (title → Zone 1 → results).

## 2. Goals (Michael)

1. A visible **finish line** on the route: a ribbon between two posts.
2. The T.O.A.S.T. **drives through the ribbon**, it breaks, and **confetti sprays across
   the screen**.
3. The **score pops up on a piece of toast**, in the same spirit as the title-screen
   toaster pop.
4. The toast shows the **total** big, plus **creatures hit (n/12)**, **accuracy %**,
   **Perfect Toasts**, and a **best score** saved between runs ("NEW BEST!" when beaten).

## 3. Non-goals (later)

Zone ranks/stars, points as currency/shop, boss, branches, per-creature-type stats,
online leaderboards, sound (confetti pop / fanfare come with the sound pass), a
longer route (3–5 min target in the design doc).

## 4. Anti-goals

- An ending that can be missed or fire twice.
- Points changing after the finish (late shots, dying creatures).
- The pause menu opening over the results (Esc / alt-tab) and fighting it.
- A results screen that traps the player: PLAY AGAIN and TITLE always work, mouse freed.

## 5. Approaches considered

- **A) The rider announces the end of the route — chosen (Michael).** `RailRider`
  (looping off) emits `reached_end` once when it arrives at the end of the path. The
  ribbon stands at the path's start/end point; the ride begins a few meters past it and
  finishes exactly at it. Exact, testable headless, matches real zones (a route that ends).
- **B) Trigger box at the ribbon.** Finish lines anywhere, but the rig would need a
  physics body, triggers can miss/double-fire at the seam, harder to test.
- **C) Finish distance on the zone** (loop N laps, finish at X m). Longer demo runs
  without editing the route, but the ribbon must sit wherever the distance lands, and
  repeating laps doesn't fit a zone with a real ending.

## 6. Design

### 6.1 Route and finish timing

- Zone 1 rides **one lap**: `RailRider.loop_route = false`, new `start_progress`
  (export, **8 m**) so the ride starts just past the ribbon. The finish is the end of
  the path (= the start point, where the ribbon stands). Lap ≈ 74 s at 4.2 m/s.
- `RailRider` emits `signal reached_end` **once** when progress reaches the path length
  (non-looping only), then stays stopped.

### 6.2 Finish line (3D)

- New scene: two posts either side of the track + a ribbon across it at about rig height,
  a "FINISH" sign (`Label3D`) above, checkered/toast colors. Placed at the route's
  start/end point, across the direction of travel.
- On finish: the ribbon **snaps** (two halves swing/fall away to the sides, ~0.5 s) and
  a small **3D confetti** burst comes off it. No collision on the ribbon or sign (they
  never block shots or the camera).

### 6.3 Freezing the score

- At `reached_end`: the weapon stops accepting shots, the run tally freezes, the scope
  drops, the mouse is freed, and the in-game HUD (points, crosshair, scope overlay) hides
  so the toast has the screen. Creatures still alive simply don't count.
- The pause menu is **disabled** after the finish (Esc and alt-tab do nothing); the
  world keeps running so confetti and creature crumbs finish playing.

### 6.4 Run tally (what's counted)

From `Weapon` signals during the run:
- **points** = `Weapon.total_points` at the finish
- **shots** = every shot fired (`shot_fired`)
- **hits** = scoring creature hits (`hit_scored`; one per creature, they have 1 HP)
- **creatures** = number of creatures in the zone at the start (12 now)
- **accuracy** = hits ÷ shots as a whole percent, rounded; **0 shots → 0%**
- **perfects** = hits with tier "Perfect Toast"

### 6.5 Best score

- Saved in `user://scores.cfg`, section `[zone1]`, key `best` (int). Missing/damaged →
  0 (no best yet). Saved only when beaten. Separate from `settings.cfg`.
- Toast shows `BEST: <n>`; when this run beats it, a **"NEW BEST!"** badge instead
  (and the new value is saved). A first-ever run with points counts as a new best.

### 6.6 Results screen ("score on toast")

Sequence after crossing (≈2 s total, any click/key skips to the end state):
1. Ribbon snaps + 3D confetti (0 s).
2. **2D confetti** bursts across the screen from both bottom corners (0 s, ~1.5 s).
3. After ~0.4 s, a big **toast slice** pops up from the bottom of the screen with an
   overshoot bounce (back easing) and a little squash/wobble, settling in the center
   (~0.8 s), like the title's toaster pop.
4. Text on the toast fades in (~0.3 s), then the buttons.

```
            ~ * confetti * ~
        .----------------------.
       /     ZONE CLEAR!        \
      |       1,245 PTS          |
      |   Creatures   9 / 12     |
      |   Accuracy    75%        |
      |   Perfect Toasts  3      |
      |   NEW BEST!  (or BEST: 1,410) |
      |  [PLAY AGAIN]   [TITLE]  |
       '------------------------'
```

- Text: dark crust-brown, like toasted lettering, over the toast; total large.
- PLAY AGAIN reloads Zone 1; TITLE goes to the title screen (intro skipped, as now).
  Keyboard/mouse like the other menus; PLAY AGAIN focused.
- The **toast graphic** is a placeholder made by Claude from the logo's outer slice
  shape: toast-colored fill with a thick crust edge, no crosshair (so the text reads).
  Lives in `assets/ui/`; Michael can replace it.

## 7. Claude's calls (Michael to check)

- Finish = one lap; ride starts 8 m past the ribbon.
- Accuracy = creature hits ÷ shots fired (shots into rocks/trees/sky are misses).
- Results text: "ZONE CLEAR!" heading; numbers with thousands separators.
- Best score in its own file; NEW BEST replaces the BEST line.
- Pause menu disabled after the finish; world keeps running (no tree pause).
- In-game HUD hidden once the results appear.
- 2D screen confetti plus a small 3D burst at the ribbon.
- Results animation skippable by any click/key (same rule as the title).

## 8. Left to the builder

Node names; how zone pieces are wired (a small zone script on `Zone1Forest` is fine);
post/ribbon/sign dimensions and colors; confetti colors/amounts; exact tween timings
within the stated totals; toast graphic production.

## 9. Testing

Headless: `reached_end` fires once and only when not looping (and rider stays at the
end); `start_progress` applied; tally math (shots/hits/perfects/accuracy incl. 0 shots,
rounding); tally freezes after finish; best-score load/save (missing, damaged, beaten,
not beaten); results screen fills its labels from a summary, NEW BEST vs BEST line,
skip → end state, PLAY AGAIN / TITLE with an injected scene changer; pause menu
ignores Esc/focus-out when disabled; weapon ignores fire when disabled.
In-game: ribbon placement and snap, confetti, toast pop, a full lap with a NEW BEST
then a worse run showing BEST.

## 10. As built (2026-11-30)

- Built as designed (approach A). 119 headless tests; full lap checked in-game.
- The finish line stands 3 m past the route's end point (60, 0, 3), so the T.O.A.S.T.'s nose meets the ribbon as the ride stops.
- `ToastRig.drop_scope()` (public) is used by the pause notification and the finish.
- The results toast slides inside a centered holder (`ToastHolder/Pop`), so its resting spot is exact at any window size.

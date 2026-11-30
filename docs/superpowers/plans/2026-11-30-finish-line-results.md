# Finish Line + Results Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Zone 1 ends after one lap at a finish-line ribbon that snaps, confetti flies, and a toast-shaped results card pops up with total, creatures hit, accuracy, Perfect Toasts and a saved best score.

**Architecture:** Pure logic (run tally, best-score file) in small static/RefCounted classes with headless tests. `RailRider` gains `reached_end` + `start_progress`. A small `Zone1` script on the zone root wires rider → finish: freeze tally, disable weapon/pause/HUD, snap ribbon, save best, show results. Finish line and results screen are their own scenes.

**Tech Stack:** Godot 4.6.2, GDScript, existing headless runner.

**Spec:** `docs/superpowers/specs/2026-11-30-finish-line-results-design.md`

## Global Constraints

- Godot 4.6.2, GDScript only, no addons; tests preload by path; runner fails on any logged engine/script error (use `T.allow_errors` only for deliberate ones).
- New class_name scripts / images: Michael opens the editor once before headless tests; `.tscn`/`project.godot` edited with the editor open → Reload.
- Claude edits files only; Michael commits and pushes (message suggested per task).
- One lap: `loop_route = false`, `start_progress = 8.0` m; finish = end of path (= start point, ribbon there).
- Accuracy = hits ÷ shots as a whole percent, rounded; 0 shots → 0. Perfects = hits with tier `"Perfect Toast"`.
- Best score: `user://scores.cfg`, section `zone1`, key `best` (int); missing/damaged → 0; saved only when beaten; new best needs points > best and points > 0.
- Results text: heading `ZONE CLEAR!`; total `"%s PTS"` with thousands separators (`1,245 PTS`); `Creatures  9 / 12`; `Accuracy  75%`; `Perfect Toasts  3`; `BEST: 1,410` or `NEW BEST!`. Buttons `PLAY AGAIN` (focused), `TITLE`.
- Results timing ≈2 s: confetti at 0 s (~1.5 s), toast pop starts at 0.4 s (~0.8 s, back easing + squash/wobble), text fade ~0.3 s, then buttons; any click/key skips to the end state.
- After finish: weapon off, tally frozen, scope dropped, mouse visible, HUD hidden, pause menu disabled (Esc + alt-tab ignored); tree NOT paused.
- Palette as menus: crust `#8A4B1F`, toast `#E8A85A`, butter `#FFD86B`, cream `#FFF4DC`, outline `#2A1608`.

## Review Focus

1. Finish triggered twice (signal + manual, or restart races) → one result, one save → Task 6 test (`finish()` twice).
2. Shots/hits after the finish → score unchanged → Task 2 freeze test + Task 6 test (emit after finish).
3. Esc / alt-tab after the finish → no pause menu over the results → Task 3 test.
4. A run with 0 shots / 0 points → 0%, no NEW BEST, best file untouched → Tasks 2 and 6 tests.
5. Damaged or missing `scores.cfg` → best 0, no crash → Task 2 test.

---

### Task 1: Rider end-of-route signal + start offset

**Files:** Modify `scripts/player/rail_rider.gd`; Create `tests/test_rail_rider.gd`

**Interfaces:**
- Produces: `RailRider`: `signal reached_end`; `@export var start_progress := 0.0` (applied in `_ready`); `var finished := false`. Emits once when not looping and progress reaches the baked length; afterwards does nothing.

- [x] **Step 1: Tests** (a `Path3D` with a straight 2-point curve (0,0,0)→(0,0,-10) under `tree.root`, rider child; drive with `rider._physics_process(delta)`):
  - `loop_route=false`, `speed=4`, `start_progress=2` → after `_ready` progress ≈ 2
  - from progress 2: `_physics_process(1.0)` ×3 → `reached_end` emitted exactly once, `finished` true, progress ≈ 10
  - `loop_route=true`, `_physics_process(1.0)` ×5 → never emitted
- [x] **Step 2: Run → fail.**
- [x] **Step 3: Implement.**
- [x] **Step 4: Run → all pass.**
- [x] **Step 5: Commit:** `Add RailRider reached_end signal and start offset`

### Task 2: Run tally + best score (pure logic)

**Files:** Create `scripts/combat/run_tally.gd`, `scripts/core/best_score.gd`, `tests/test_run_tally.gd`, `tests/test_best_score.gd`

**Interfaces:**
- Produces:
  - `class_name RunTally extends RefCounted`: `var points/shots/hits/perfects: int`, `var frozen: bool`; `func record_shot() -> void`; `func record_hit(result: Dictionary) -> void` (adds `points`, `hits`, perfects if tier `"Perfect Toast"`); `func freeze() -> void` (later records ignored); `func summary(creatures: int) -> Dictionary` → `{"points","shots","hits","creatures","accuracy","perfects"}`; `static func accuracy_pct(hits: int, shots: int) -> int`.
  - `class_name BestScore extends RefCounted`: `const PATH := "user://scores.cfg"`; `static func load_best(path: String, zone: String) -> int`; `static func save_best(path: String, zone: String, value: int) -> Error`; `static func is_new_best(points: int, best: int) -> bool`.
- [x] **Step 1: Tests:** `accuracy_pct(3,4)`=75, `(2,3)`=67, `(0,0)`=0, `(1,3)`=33; tally: 4 shots, hits Perfect 100 + Great 50 + Perfect 100 → summary(12) = `{"points":250,"shots":4,"hits":3,"creatures":12,"accuracy":75,"perfects":2}`; after `freeze()`, `record_shot()` + `record_hit(Perfect 100)` change nothing. Best: missing file → 0; save 1410 then load → 1410; garbage file (`T.allow_errors("ConfigFile")`) → 0; `controls`-style wrong type (`best="abc"`) → 0; `is_new_best(1245,1410)` false, `(1500,1410)` true, `(0,0)` false, `(10,0)` true. Temp file `user://test_scores.cfg`.
- [x] **Step 2: Run → fail.**
- [x] **Step 3: Implement.**
- [x] **Step 4: Michael opens the editor once. Run → all pass.**
- [x] **Step 5: Commit:** `Add run tally and best-score file`

### Task 3: Switches to stop the weapon and pause menu after the finish

**Files:** Modify `scripts/player/weapon.gd`, `scripts/ui/pause_menu.gd`, `scripts/player/toast_rig.gd`; Tests in `tests/test_weapon.gd`, `tests/test_pause_menu.gd`

**Interfaces:**
- Produces: `Weapon.enabled := true` (`can_fire()` false when off); `PauseMenu.enabled := true` (when false: Esc and focus-out do nothing; `open()` does nothing); `ToastRig.drop_scope() -> void` (unscope + FOV to base; the pause notification uses it too).
- [x] **Step 1: Tests:** weapon `enabled=false` → `can_fire(true)` and `can_fire(false)` false; pause menu `enabled=false` → Esc event and focus-out leave it closed and `tree.paused` false; rig `drop_scope()` → `is_scoped` false, fov == base.
- [x] **Step 2: Run → fail.**
- [x] **Step 3: Implement.**
- [x] **Step 4: Run → all pass.**
- [x] **Step 5: Commit:** `Add enable switches for weapon and pause menu; ToastRig.drop_scope`

### Task 4: Finish line scene

**Files:** Create `scenes/levels/finish_line.tscn`, `scripts/levels/finish_line.gd`, `tests/test_finish_line.gd`

**Interfaces:**
- Produces: `class_name FinishLine extends Node3D`: `signal ribbon_broken`; `var is_broken: bool`; `func break_ribbon() -> void` (once: halves `RibbonLeft`/`RibbonRight` swing down/out ~0.5 s, one-shot 3D confetti `Confetti`). Ribbon spans local X (track crosses local Z), ~8 m between two posts, ribbon ~2.6 m high, `Label3D` "FINISH" sign above; no collision nodes.
- [x] **Step 1: Tests:** `break_ribbon()` twice → `ribbon_broken` once, `is_broken` true; scene has no `CollisionShape3D`/`CollisionObject3D` descendants.
- [x] **Step 2: Run → fail.**
- [x] **Step 3: Implement** (checkered posts, red/white ribbon, toast-colored sign).
- [x] **Step 4: Michael opens editor once; eyeball scene. Run → all pass.**
- [x] **Step 5: Commit:** `Add finish line with breakable ribbon and confetti`

### Task 5: Results screen (score on toast)

**Files:** Create `assets/ui/toast_card.svg` (outer slice contour of the logo, fill `#E8A85A`, thick `#8A4B1F` stroke, no crosshair), `scenes/ui/results_screen.tscn`, `scripts/ui/results_screen.gd`, `tests/test_results_screen.gd`

**Interfaces:**
- Consumes: summary dict from Task 2; theme `assets/ui/menu_theme.tres`.
- Produces: `class_name ResultsScreen extends CanvasLayer` (hidden until shown): `func show_results(summary: Dictionary, best: int, new_best: bool) -> void`; `func skip_anim() -> void`; `var anim_done: bool`; `var change_scene: Callable`; `static func format_points(n: int) -> String` (`1245`→`"1,245"`, `0`→`"0"`, `1000000`→`"1,000,000"`). Labels `%Total`, `%Creatures`, `%Accuracy`, `%Perfects`, `%Best`; buttons `%PlayAgainButton`, `%TitleButton`; `%Toast` (TextureRect); 2D confetti `CPUParticles2D` from both bottom corners. PLAY AGAIN → `res://scenes/levels/zone1_forest.tscn`, TITLE → `res://scenes/ui/title_screen.tscn`.
- [x] **Step 1: Tests:** `format_points` cases; `show_results({"points":1245,"shots":12,"hits":9,"creatures":12,"accuracy":75,"perfects":3}, 1410, false)` → visible, `%Total` `"1,245 PTS"`, `%Creatures` `"9 / 12"`, `%Accuracy` `"75%"`, `%Perfects` `"3"`, `%Best` `"BEST: 1,410"`; with `new_best=true` → `%Best` `"NEW BEST!"`; `skip_anim()` → `anim_done`, buttons `modulate.a` 1; key press during anim skips; PLAY AGAIN / TITLE with recorder → paths above.
- [x] **Step 2: Run → fail.**
- [x] **Step 3: Implement.**
- [x] **Step 4: Michael opens editor once (new SVG + class). Run → all pass.** Eyeball the scene.
- [x] **Step 5: Commit:** `Add results screen: score on toast with confetti`

### Task 6: Wire Zone 1 (one lap → finish → results)

**Files:** Create `scripts/levels/zone1.gd`, `tests/test_zone1.gd`; Modify `scenes/levels/zone1_forest.tscn` (root script; Rider `loop_route=false`, `start_progress=8.0`; instance `FinishLine` at the path start (60, 0, 0) facing the route's start direction (+Z); instance `ResultsScreen`)

**Interfaces:**
- Consumes: Tasks 1–5.
- Produces: `class_name Zone1 extends Node3D`: `var tally: RunTally`; `var best_path := BestScore.PATH`; `var finished: bool`; `func finish() -> void` (idempotent: freeze tally, `weapon.enabled=false`, `rig.drop_scope()`, HUD hidden, mouse visible, `pause_menu.enabled=false`, `finish_line.break_ribbon()`, load best → `is_new_best` → save if new → `results.show_results(tally.summary(creature_count), best_shown, new_best)` where `best_shown` = the new value when beaten, else the old). `creature_count` = children of `Creatures` at `_ready`. Rider `reached_end` → `finish()`.
- [x] **Step 1: Tests** (instance `zone1_forest.tscn`, `best_path` = temp file, removed after; free scene, unpause):
  - `creature_count` == 12
  - emit weapon `shot_fired` ×2 and `hit_scored({"tier":"Perfect Toast","points":100})` ×1, then `finish()` → results visible, `%Total` `"100 PTS"`, `%Accuracy` `"50%"`, `%Best` `"NEW BEST!"`, file best 100, `weapon.enabled` false, `PauseMenu.enabled` false, HUD hidden
  - `finish()` again + another `hit_scored` → `%Total` still `"100 PTS"`, `ribbon_broken` count 1
  - fresh scene with file best 500 and a 100-pt run → `%Best` `"BEST: 500"`, file still 500
  - 0-shot run → `%Accuracy` `"0%"`, no NEW BEST, file not created
- [x] **Step 2: Run → fail.**
- [x] **Step 3: Implement + scene edits** (Reload reminder).
- [x] **Step 4: Run → all pass.** F5: full lap, ribbon placement and snap, confetti, toast pop, NEW BEST then a worse run shows BEST, PLAY AGAIN / TITLE, Esc/alt-tab ignored at results, no Output errors.
- [x] **Step 5: Commit:** `Zone 1 ends at the finish line and shows results`

### Task 7: Docs

**Files:** project doc (Status, Files, How to use, Tunables, Decisions), spec "As built", plan execution notes.
- [x] **Step 1:** Update docs. **Step 2:** Run tests → all pass. **Step 3: Commit:** `Update docs for finish line and results`

---

## Execution notes (completed 2026-11-30)

All 7 tasks done; 119/119 tests pass; in-game lap passed. Deviations:
- Task 1/3/6: tests that touch not-yet-existing members fail one by one (runtime errors) instead of the whole file; expected, plus leak warnings until green.
- Task 5: toast animates a child `Pop` of the centered `ToastHolder` (rest y = 0) instead of the holder itself.
- Task 6: FinishLine placed at (60, 0, 3), 3 m past the path end (vehicle nose).
- Before this plan: rock collision changed to a convex hull (Jolt uneven-scale errors), `tests/test_environment.gd`.

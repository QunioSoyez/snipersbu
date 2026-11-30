# Start Screen + Pause Menu Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A title screen (toaster-pop logo, Play / How to Play / Settings / Quit) as the new main scene, and an Esc pause menu (Resume / Restart / How to Play / Settings / Quit to Title) that truly freezes Zone 1, with saved settings (sensitivity, invert-Y, fullscreen).

**Architecture:** Settings logic is a pure static class with headless tests; a thin `Settings` autoload owns the live values and the `user://settings.cfg` file. How to Play and Settings are panel scenes shared by both menus. The pause menu is a `CanvasLayer` (process mode Always) instanced in Zone 1; the title is its own scene with a small forest diorama. Scripts reach the autoload via `get_node_or_null("/root/Settings")` (never the global name), so headless tests work without it.

**Tech Stack:** Godot 4.6.2 (Forward+, Jolt), GDScript, existing headless runner (`tests/test_runner.gd`).

**Spec:** `docs/superpowers/specs/2026-11-30-start-screen-pause-menu-design.md`

## Global Constraints

- Godot 4.6.2, GDScript only, no addons. Tests preload scripts/scenes by path.
- Run tests: `& "C:\games\GODOT\Godot_v4.6.2-stable_win64_console.exe" --headless --path . -s res://tests/test_runner.gd` (exit 0 = pass; any engine/script error fails the test).
- New `class_name` scripts, new images and the new autoload: Michael opens the editor once before headless tests. Editing `.tscn`/`project.godot` with the editor open: choose **Reload**.
- Claude edits files only; Michael commits and pushes (message suggested per task).
- Settings file `user://settings.cfg`: `[controls] sensitivity` (float, 0.25–3.0, default 1.0), `[controls] invert_y` (bool, default false), `[display] fullscreen` (bool, default false). Missing/damaged → defaults.
- Menus: title PLAY · HOW TO PLAY · SETTINGS · QUIT; pause PAUSED / RESUME · RESTART · HOW TO PLAY · SETTINGS · QUIT TO TITLE. Keyboard (arrows/Enter) + mouse; first button focused when a list shows. Esc backs out of a panel; Esc on the pause list resumes.
- Title animation ≈1.5 s total (shimmy ~0.3 s, pop ~1.0 s with overshoot, fade ~0.3 s); any click/key skips; plays on launch only.
- `project.godot`: stretch mode `canvas_items`, aspect `expand`, viewport 1920×1080. Fullscreen = `DisplayServer.WINDOW_MODE_FULLSCREEN`.
- Look: toast palette — crust `#8A4B1F`, toast `#E8A85A`, butter `#FFD86B`, cream `#FFF4DC`, outline `#2A1608`; default font, thick dark outline.

## Review Focus

1. Clicking RESUME (or any pause button) must never also fire a shot or leave the scope stuck → Task 4 scope-reset test + Task 6 checklist.
2. Esc while a panel is open in the pause menu → back to the button list, still paused → Task 4 test.
3. Window focus lost while already paused (or on the title) → stays paused / nothing happens; no toggling → Task 4 test.
4. RESTART / QUIT TO TITLE from a paused game → the next scene is not frozen (tree unpaused before the change) → Task 4 test.
5. Damaged settings file, wrong value types, out-of-range sensitivity → defaults / clamped, no crash → Task 1 tests.

---

### Task 1: Settings (data, autoload, display config)

**Files:**
- Create: `scripts/core/settings_data.gd`, `scripts/core/settings.gd`, `tests/test_settings.gd`
- Modify: `project.godot` — `[autoload] Settings="*res://scripts/core/settings.gd"`; `[display] window/size/viewport_width=1920`, `viewport_height=1080`, `window/stretch/mode="canvas_items"`, `window/stretch/aspect="expand"`

**Interfaces:**
- Produces:
  - `class_name SettingsData extends RefCounted`: `const SENS_MIN := 0.25`, `const SENS_MAX := 3.0`, `const DEFAULTS := {"sensitivity": 1.0, "invert_y": false, "fullscreen": false}`; `static func clamp_sensitivity(v: float) -> float`; `static func from_config(cfg: ConfigFile) -> Dictionary` (wrong type → default); `static func to_config(values: Dictionary) -> ConfigFile`; `static func load_file(path: String) -> Dictionary`; `static func save_file(values: Dictionary, path: String) -> Error`.
  - Autoload node `Settings` (`settings.gd`, extends Node, **no** class_name): `signal changed(values: Dictionary)`; `var save_path := "user://settings.cfg"`; `var values: Dictionary`; `func get_value(key: String) -> Variant`; `func set_value(key: String, value: Variant) -> void` (clamps sensitivity, saves, applies fullscreen, emits `changed`); `func reload() -> void` (load from `save_path` + apply). `_ready()` calls `reload()`. Fullscreen apply is skipped when `DisplayServer.get_name() == "headless"`.

- [x] **Step 1: Tests** (`tests/test_settings.gd`, temp file `user://test_settings.cfg`, removed at the end of each test)
  - `clamp_sensitivity(0.1)` → 0.25; `(5.0)` → 3.0; `(1.3)` → 1.3
  - `load_file("user://does_not_exist.cfg")` == `DEFAULTS`
  - save `{"sensitivity": 2.0, "invert_y": true, "fullscreen": true}` then load → same dict
  - file containing `not a config [[[` → `DEFAULTS`
  - config with `controls/sensitivity = "abc"` → sensitivity 1.0, other keys default
  - config with `controls/sensitivity = 9.0` → 3.0
  - autoload script instance (`load("res://scripts/core/settings.gd").new()`, `save_path` = temp, `reload()`): `set_value("sensitivity", 0.1)` → `get_value` 0.25, `changed` emitted once, file on disk has 0.25
- [x] **Step 2: Run → fail** (scripts missing).
- [x] **Step 3: Implement** both scripts; edit `project.godot`.
- [x] **Step 4: Michael opens the editor once** (new class_name + autoload; Project Settings → Globals shows `Settings`). **Run → all pass.**
- [x] **Step 5: Commit:** `Add saved settings (sensitivity, invert-Y, fullscreen) and 1080p stretch`

### Task 2: Look uses settings (sensitivity multiplier, invert-Y)

**Files:**
- Modify: `scripts/player/look_math.gd`, `scripts/player/toast_rig.gd`, `tests/test_look_math.gd`

**Interfaces:**
- Consumes: `Settings.get_value("sensitivity")`, `("invert_y")` via `get_node_or_null("/root/Settings")`; defaults 1.0 / false when absent.
- Produces: `LookMath.look_delta(motion: Vector2, sens: float, invert_y: bool) -> Vector2` = (yaw change, pitch change) in degrees.

- [x] **Step 1: Tests:** `look_delta(Vector2(10, 4), 0.5, false)` → `(-5, -2)`; `look_delta(Vector2(10, 4), 0.5, true)` → `(-5, 2)`; `look_delta(Vector2.ZERO, 1.0, true)` → `(0, 0)`.
- [x] **Step 2: Run → fail.**
- [x] **Step 3: Implement** `look_delta`; in `ToastRig` motion handling use `sens = mouse_sens * sens_mult(fov) * <setting sensitivity>` and `look_delta(...)`, then `clamp_look` as now.
- [x] **Step 4: Run → all pass.** F5: Esc still frees mouse (until Task 4); look feels unchanged at 1.0.
- [x] **Step 5: Commit:** `Apply sensitivity and invert-Y settings to free-look`

### Task 3: Menu theme + shared panels (How to Play, Settings)

**Files:**
- Create: `assets/ui/menu_theme.tres`, `scenes/ui/how_to_play_panel.tscn`, `scripts/ui/how_to_play_panel.gd`, `scenes/ui/settings_panel.tscn`, `scripts/ui/settings_panel.gd`, `tests/test_menu_panels.gd`

**Interfaces:**
- Consumes: `Scoring.TIERS`, `Scoring.EDGE`; the `Settings` node interface from Task 1.
- Produces:
  - `menu_theme.tres`: Button (toast fill, crust border/outline, butter on hover/focus, ~44 px), Label (cream, dark outline ~10), CheckBox, HSlider in the palette.
  - `class_name HowToPlayPanel extends Control`: `signal back_pressed`; `static func tier_lines() -> PackedStringArray` → `["PERFECT TOAST · 100", "GREAT · 50", "GOOD · 25", "EDGE · 10"]` built from `Scoring`. Controls text exactly: `Mouse — look around`, `Hold right mouse — scope (keep holding to zoom in)`, `Left mouse — fire`, `Esc — pause`, then `Hit dead center for PERFECT TOAST!`. A BACK button emits `back_pressed`.
  - `class_name SettingsPanel extends Control`: `signal back_pressed`; `var settings: Node` (if null at `_ready`, uses `/root/Settings`); `func refresh() -> void` (controls show current values); `static func sens_label(v: float) -> String` → `"%.2f×"`; slider range 0.25–3.0 step 0.05 → `settings.set_value("sensitivity", v)`; Invert Y / Fullscreen checkboxes → `set_value`. BACK emits `back_pressed`.

- [x] **Step 1: Tests:** `tier_lines()` equals the array above; `sens_label(1.0)` == `"1.00×"`, `sens_label(0.25)` == `"0.25×"`; SettingsPanel with an injected settings node (Task 1 script, temp `save_path`): after `refresh()` slider shows 1.0; setting the slider to 2.0 → `settings.get_value("sensitivity")` == 2.0 and label `"2.00×"`; toggling Invert Y → `get_value("invert_y")` true; pressing BACK (`.pressed.emit()`) on either panel emits `back_pressed` once.
- [x] **Step 2: Run → fail.**
- [x] **Step 3: Implement** theme + both panels (centered card, title label, content, BACK).
- [x] **Step 4: Michael opens the editor once. Run → all pass.** Open each panel scene in the editor and eyeball it.
- [x] **Step 5: Commit:** `Add menu theme and shared How to Play / Settings panels`

### Task 4: Pause menu (replaces Esc-frees-mouse)

**Files:**
- Create: `scenes/ui/pause_menu.tscn`, `scripts/ui/pause_menu.gd`, `tests/test_pause_menu.gd`
- Modify: `scripts/player/toast_rig.gd` (remove free-mouse/recapture + `pause` handling; on `NOTIFICATION_PAUSED`: unscope and snap FOV to `base_fov`), `scenes/levels/zone1_forest.tscn` (instance `PauseMenu` at root), `tests/test_*` touching rig if any

**Interfaces:**
- Consumes: Task 3 panels; `TITLE_SCENE := "res://scenes/ui/title_screen.tscn"` (exists after Task 5; QUIT TO TITLE tested via injection).
- Produces: `class_name PauseMenu extends CanvasLayer` (layer 10, `process_mode = PROCESS_MODE_ALWAYS`, dim `ColorRect` + list + panels): `var is_open: bool`; `func open() -> void` (pause tree, mouse visible, show list, focus RESUME); `func close() -> void` (hide, unpause, mouse captured); `func restart() -> void`; `func quit_to_title() -> void`; `var change_scene: Callable` (default `get_tree().change_scene_to_file`; tests inject a recorder; `restart` passes `get_tree().current_scene.scene_file_path`). Esc (`pause` action): panel open → back to list; else list open → `close()`; else `open()`. `NOTIFICATION_APPLICATION_FOCUS_OUT` → `open()` only if not open.

- [x] **Step 1: Tests** (instance `pause_menu.tscn` under `tree.root`; always unpause at test end):
  - `open()` → `tree.paused` true, `is_open` true; `close()` → paused false, `is_open` false
  - Esc event (`InputEventAction` `pause`, pressed) when closed → open; again → closed
  - open, show settings panel, Esc → still paused, list visible, panel hidden (Review Focus 2)
  - open, focus-out notification → still open/paused; closed, focus-out → opens (Review Focus 3)
  - `restart()` / `quit_to_title()` with injected recorder: recorder sees `tree.paused == false` at call time and the right path (Review Focus 4)
  - rig (`toast_rig.tscn` instance): set `is_scoped = true`, `camera.fov = 15`, send `NOTIFICATION_PAUSED` → `is_scoped` false, `fov` == `base_fov` (Review Focus 1)
- [x] **Step 2: Run → fail.**
- [x] **Step 3: Implement** pause menu; edit rig; instance in Zone 1 (remind Michael: Reload if editor open).
- [x] **Step 4: Run → all pass.** F5: Esc freezes everything, buttons + keyboard work, Resume/Esc resumes with no shot fired, alt-tab pauses, Settings changes look feel live, Restart resets points. (Quit to Title errors until Task 5 — expected.)
- [x] **Step 5: Commit:** `Add pause menu: freeze, resume, restart, settings, how to play`

### Task 5: Title screen + toaster-pop logo + main scene

**Files:**
- Create: `assets/logo/logo_title.svg` (copy of `..\images\SniperSBU-Logo-BreadSlice.svg` with the outer contour duplicated underneath as a `#E8A85A` fill), `scenes/ui/title_screen.tscn`, `scripts/ui/title_screen.gd`, `tests/test_title_screen.gd`
- Modify: `project.godot` `run/main_scene="res://scenes/ui/title_screen.tscn"`

**Interfaces:**
- Consumes: Task 3 panels/theme; zone path `res://scenes/levels/zone1_forest.tscn`; placeholder tree/rock/creature scenes.
- Produces: `class_name TitleScreen extends Node`: `static var intro_played := false`; `var intro_done: bool`; `signal intro_finished`; `func skip_intro() -> void` (kill tweens, final layout, buttons visible, focus PLAY, `intro_played = true`); `var change_scene: Callable` (as PauseMenu); `static func orbit_position(center: Vector3, radius: float, height: float, angle: float) -> Vector3` = `center + Vector3(cos(angle) * radius, height, sin(angle) * radius)`. Scene: 3D diorama (environment, sun, ground, ~6 trees, 2 rocks, 2 blobs, orbiting `Camera3D`) + UI `CanvasLayer`: `LogoClip` (`clip_contents`, bottom edge at the title text's middle) → `Logo` TextureRect; `TitleText` label drawn in front; `Subtitle` "Special Bread Unit"; button list; panels. Mouse visible. PLAY → `change_scene.call(zone path)`; QUIT → `get_tree().quit()`; Esc in a panel → back.

- [x] **Step 1: Tests:** `orbit_position(Vector3.ZERO, 10, 3, 0)` → `(10, 3, 0)`, angle `PI/2` → `(0, 3, 10)` (near); with `intro_played = false`, instance → `intro_done` false; `skip_intro()` → `intro_done` true, `intro_played` true, button list `modulate.a` == 1, `intro_finished` emitted once; an `InputEventKey` (pressed) during the intro skips it; with `intro_played = true`, instance → `intro_done` true immediately; PLAY pressed with injected recorder → zone path. Reset `intro_played` after each test.
- [x] **Step 2: Run → fail.**
- [x] **Step 3: Implement** logo SVG, scene, script (tweens per Global Constraints: logo from fully below the clip line up past its final spot with `TRANS_BACK`/`EASE_OUT`, scale squash 1.15×0.85 → 1, small rotation wobble); set main scene.
- [x] **Step 4: Michael opens the editor once** (new image + class_name). **Run → all pass.** F5: pop looks like toast from a toaster, skip works, Play → forest, pause → Quit to Title → title already finished.
- [x] **Step 5: Commit:** `Add title screen with toaster-pop logo; make it the main scene`

### Task 6: Full playtest + docs

**Files:** Modify project doc `C:\0projects\_project_doc_hub\qs-wiki-backup\projects\snipersbu\snipersbu.md` (Status, Files, How to use, Tunables), spec §"As built" if anything changed.

- [x] **Step 1: Checklist** (F5, then an exported-feel run fullscreen): launch → pop → menu by keyboard only; How to Play/Settings/Back/Esc on title; set sensitivity 2.0 + invert-Y, quit, relaunch → kept; ride: Esc mid-scope → unscoped; Resume by click → no tracer/shot; alt-tab → paused; Restart → 0 PTS; Quit to Title → no replay of pop; fullscreen toggle both ways; no errors in Output.
- [x] **Step 2: Run tests → all pass.** Update docs.
- [x] **Step 3: Commit:** `Update docs for start screen and pause menu`

---

## Execution notes (completed 2026-11-30)

All 6 tasks done; 87/87 headless tests pass; in-game checks passed. Deviations:
- **Task 1:** added `T.allow_errors(substring)` to `tests/t.gd` + a check in the runner, so the damaged-file test can expect Godot's ConfigFile parse error.
- **Task 3:** panels also got `focus_default()` for keyboard focus; `SettingsPanel.settings` is untyped (the autoload has no class_name).
- **Task 4:** `PauseMenu.level_path` added (RESTART path; empty = current scene) so the test doesn't need a current scene.
- **Task 5:** first run failed 6 tests: the diorama rocks had non-uniform scale, which Jolt rejects for sphere shapes (logged error). Fixed with uniform scale + rotation.

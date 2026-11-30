# Sniper*SBU — Zone 1 Core Gameplay Design (Steps 1–3)

Date: 2026-11-29 · Status: **Approved and implemented (2026-11-30)** — see §8 for changes made during the build
Parent doc: `concepts/SniperSBU-Design.md`

## 1. Intent

Get a playable gray-box slice of Zone 1 as early as possible, so the feel of
riding, scoping and shooting can be judged before menus, content or final art.
Later steps (menus, branches, health, boss, results) build on this.

## 2. Decisions made (Michael)

| Topic | Decision |
|:---|:---|
| Zone 1 setting | **Forest** (replaces "Amber Fields" suggestion in the parent doc) |
| Creatures | **2D billboard sprites** in a 3D world |
| Art direction | Flat cartoon creatures (Yeasties-style: thick dark outlines, flat colors, one shadow tone) in a **low-detail, bright, toon-shaded 3D forest**; sunny and saturated; creatures are the busiest thing on screen |
| Concept art | Reference only; AI-generated and inconsistent; final art gets redrawn to match the direction above |
| Asset location | New in-game assets live inside the Godot project (`snipersbu/assets/...`) |
| Build order | **Gameplay core first** (option A), menus later |

## 3. Approaches considered (build order)

- **A) Gameplay core first, menus later — chosen.** Playable by step 2; ride and
  scope feel inform everything else.
- **B) Start screen first.** Quick visible polish, but a wrapper around nothing
  until gameplay exists.

## 4. Scope of this design

### Goals
1. **Project structure + gray-box forest + rail:** folder layout, a forest test
   scene built from simple shapes, the T.O.A.S.T. riding a `Path3D` route.
2. **Camera + shooting:** mouse free-look from the vehicle, right-mouse scope
   (FOV zoom + scope overlay), left-mouse fire via raycast.
3. **One placeholder creature + scoring:** a billboard target that can be hit,
   with accuracy-to-center scoring and a points readout on screen.

### Non-goals (later steps)
Start/pause menus, branches/junctions, player health, creature attacks, boss,
results screen, shop, supply drops, Golden Crumb, sound, final art.

### Anti-goals
- Placeholder art polished enough to slow progress.
- Sniper-sim realism (no sway, hold-breath, bolt delay — per parent doc §4).

## 5. Technical design

- **Engine:** Godot 4.6, Forward+, Jolt (as already configured). **GDScript.**
- **Folder layout** (inside `snipersbu/`):
  ```
  assets/
    creatures/     # billboard sprite sheets (placeholders now, redraws later)
    environment/   # tree/rock/log meshes + toon materials
    ui/            # crosshair, scope overlay, fonts
    logo/          # bread-slice logo for title screen (later)
  scenes/
    levels/zone1_forest.tscn
    player/toast_rig.tscn      # vehicle + camera + weapon
    creatures/creature_base.tscn
    ui/hud.tscn
  scripts/         # mirrors scenes/
  docs/            # already present, .gdignore'd
  ```
- **Rail:** `Path3D` for the route; T.O.A.S.T. rig is a child of a
  `PathFollow3D` advanced by a constant speed. Route loops for testing.
- **Camera:** `Camera3D` on the rig; mouse captured; yaw/pitch clamped relative
  to the vehicle's heading. Esc releases the mouse (real pause menu later).
- **Scope:** hold RMB → tween FOV down + show circular scope overlay; lower
  mouse sensitivity while scoped.
- **Hit detection:** ray from screen center; creatures have a collision shape
  and a center marker; score from hit distance to center, normalized by the
  target's radius.
- **Creature:** `Sprite3D` with billboard enabled + `Area3D`/`StaticBody3D`
  hitbox; on hit, plays a simple "burst into crumbs" (particles) and frees.
- **Data:** creature stats as a `Resource` (`CreatureData`: sprite, radius,
  points, HP) so later types are data, not code.
- **Input map:** `fire` (LMB), `scope` (RMB), `pause` (Esc).
- **Placeholder look:** toon-ish unshaded/cel materials; trees = cone+cylinder,
  rocks = squashed spheres; creature = outlined bread-blob PNG drawn by Claude.

## 6. Claude's calls (Michael to check)

- Shooting allowed **scoped and unscoped** for now (an export toggle to make it
  scoped-only later).
- ~~One zoom level~~ → **Dynamic hold-to-zoom** (changed 2026-11-30, Michael): holding RMB eases FOV 75→15 over 1.5 s, release zooms out in 0.15 s, sensitivity scales with FOV, overlay on as soon as RMB is held. Scroll zoom still deferred.
- **One-hit kills**, **unlimited ammo, no reload** in this slice.
- **Placeholder scoring tiers** (fraction of target radius → points):
  Perfect Toast ≤10% → 100 · Great ≤30% → 50 · Good ≤60% → 25 · Edge → 10.
- Rail speed ~6 m/s, look limits ~±100° yaw / −30°…+45° pitch — all export vars.
- Spec lives in `snipersbu/docs/superpowers/specs/` (ignored by Godot).

## 7. Left to the builder

Exact node names, gray-box layout of the route, particle look, HUD font/placement.

## 8. As built (changes during implementation, 2026-11-30)

- **Scope:** dynamic hold-to-zoom instead of one instant zoom level (see §6): FOV eases 75 → 15 over 1.5 s while RMB is held, zooms out in 0.15 s on release, sensitivity scales with FOV, overlay shows as soon as RMB is held.
- **Visible shot (added):** tracer streak from a barrel offset to the hit point (or max range) plus a small dust puff on any hit. Hit detection is still instant (hitscan); scoring unchanged.
- **Rail speed:** 4.2 m/s (was ~6 m/s); one lap ≈ 76 s.
- **Creatures:** 12 placeholder blobs placed 21–70 m from the route (on rocks, between trees, open ground).
- **Tests:** headless runner now fails any test that prints an engine/script error (previously a test that errored out partway counted as a pass).
- **Scoring fix (post-review):** the offset is now the distance from the creature's center to the aim line (shot ray), not to the hit point. A ray always hits the sphere hitbox on its surface, so the hit-point distance was always about one radius and every hit scored Edge.

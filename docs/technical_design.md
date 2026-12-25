# Nine Feet Downward — Technical Design Document

Document version: v0.27 — Draft
Last updated: 25-12-2026
Companion to: [Game Design Document v1.0](Nine_Feet_Downward_GDD_v1.0.md)

This document describes **how** the game is built: engine setup, project conventions and the planned code architecture. **What** the game is (rules, content, story) lives in the GDD. Section numbers like "GDD 3.6" refer to the GDD.

Status conventions follow the GDD:

* **Established** — already set up in the project.
* **Proposed** — the planned approach; build it when the milestone needs it.
* **To be determined (TBD)** — needs a team decision.

---

## 1. Technology Stack (Established)

| Item | Choice | Notes |
|---|---|---|
| Engine | **Godot 4.7.2** (standard build, not .NET) | Everyone must use the exact same version. |
| Language | **GDScript** with static typing | Untyped declarations show a warning. |
| Renderer | **Compatibility** (OpenGL 3.3) | Lightweight and runs on low-end laptops. Enough for 2D bullet-hell. |
| Code editor | VS Code + Godot Tools | LSP on port 6005, debugger on port 6007. |
| Version control | Git + Git LFS | Images, audio, fonts and art source files go through LFS. |
| Target platform | Windows PC, keyboard (gamepad if time permits) | GDD 1.6 |

---

## 2. Project Settings (Established)

### 2.1 Display

| Setting | Value |
|---|---|
| Base resolution | 640 × 360 — prototype value, final decision in 11.1; playfield: 224 px well centred (GDD D-15) |
| Default window | 1280 × 720 |
| Stretch | `viewport` mode, `integer` scale |
| Texture filter | Nearest |
| Pixel snap | `snap_2d_transforms_to_pixel = true` |

### 2.2 Input actions

Code must only use these action names — never raw key codes or `ui_*` actions (those are for menu navigation).

| Action | Keyboard / Mouse | Gamepad |
|---|---|---|
| `move_left` | A, ← | D-pad left, left stick |
| `move_right` | D, → | D-pad right, left stick |
| `jump` | Space, Shift (both bound by physical key). Jumps on the floor, fires while held in the air (GDD D-14) | A |
| `pause` | Esc | Start |
| `restart` | R. Only in the sandbox scenes `test_level.tscn` and `test_chunk_gen.tscn`; the game restarts from the pause menu (4.6) | — |
| `toggle_debug` | F3. Shows or hides the debug overlay (4.2) | — |

### 2.3 Physics layers

| # | Name | Used by |
|---|---|---|
| 1 | `world` | Ground, walls, platforms |
| 2 | `player` | The cat |
| 3 | `enemy` | Enemies and the boss |
| 4 | `player_projectile` | Player bullets |
| 5 | `enemy_projectile` | Enemy bullets, lasers |
| 6 | `hazard` | Spikes and other static dangers |
| 7 | `pickup` | Gems, weapon modules |
| 8 | `breakable` | Breakable blocks, gem veins |

### 2.4 Autoloads

| Name | File | Purpose |
|---|---|---|
| `Events` | `scripts/autoloads/events.gd` | Global signal bus |
| `RunState` | `scripts/autoloads/run_state.gd` | Data of the current run only. Cleared on death (GDD 3.6). |
| `SaveData` | `scripts/autoloads/save_data.gd` | Persistent data on disk: gem tally, unlocks, settings (GDD 3.11) |

`Events` is loaded first so the others can use it.

**Global signals (`Events`).** Each signal has exactly one emitter (code workflow 4.1). Adding a signal needs the Lead's approval.

| Signal | Only emitter | Listeners | Notes |
|---|---|---|---|
| `run_started` | `game.gd` (FP-04) | `RunState.reset()` (FP-13) | Emitted once in `Game._ready()`, so again after every restart |
| `run_ended(cause)` | `game.gd`, once per run: on `player.died` (FP-04a), or when the player lands on `LevelFloor` (VS-02) | `SaveData` (FP-17), Run Results (FP-15) | `player.gd` only emits `died`. Causes: `&"health"`; `&"biome_cleared"` when the player lands on `LevelFloor`, the bottom of the biome (GDD D-24, VS-02) |
| `gem_collected(amount)` | `gem.gd` (FP-10) | `RunState` (FP-13) | |
| `player_health_changed(current, maximum)` | `player.gd` | HUD (FP-14), debug overlay | `WellFrame` no longer listens since FP-14 (4.2) |
| `frenzy_started()`, `frenzy_ended()` | `RunState` (VS-10) | `WeaponMount` (Frenzy damage), `PlayerVisual` (orange-red muzzle flash, D-30), HUD (VS-05), audio, camera | **Built in VS-10.** GDD D-09: Frenzy starts when the gem streak reaches the threshold and ends when the streak timer runs out. `RunState.reset()` also emits `frenzy_ended` if Frenzy was on |
| `enemy_killed(position)` | `patrol_enemy.gd`, once per enemy in `die()` (FP-05) | `game.gd` (light camera shake) | No score (GDD D-09). Frenzy is driven by gems, not kills. Later: combo, if one is added |

`RunState` is the only writer of the run's gem count (`RunState.gems`, read only from outside). It emits its own `gems_changed(total)` signal (not on `Events`). The HUD and the debug overlay listen to that, not to `gem_collected`, so they never read the count before `RunState` has updated it.

**Gem streak and Frenzy (VS-10).** `RunState` owns the streak: `streak`, `streak_time_left`, `is_frenzy` and the signal `streak_changed(streak)` (local, like `gems_changed`). The HUD reads `streak_time_left` every frame to draw the timer, so there is no per-frame signal. Each gem adds its `amount` to the streak and restarts the timer; reaching `StreakTuning.frenzy_threshold` emits `Events.frenzy_started` once, and the timer running out drops the streak to 0, emitting `Events.frenzy_ended` if Frenzy was on. Numbers: `resources/game/streak_tuning.tres` (50 gems, 4 s, D-35). `hold_timers(held)` stops the streak and Slow moment timers: `Game` calls it from the setter of `_transitioning_zone`, so they wait during the fall between zones, and releases it in `_exit_tree()`, because `RunState` outlives the scene (test `test_zone_transition_streak.gd`). The timer counts in `RunState._process(delta)`, so it stops by itself while the tree is paused and while HitStop freezes time. A test pauses the tree to keep it that way.

**Planned for the vertical slice (approved 10-12-2026).** `RunState` also owns the run's upgrades: `add_upgrade(data)`, `has_upgrade(id)` and `upgrades_changed()`. The power-up room calls `RunState.add_upgrade()` directly; there is no global upgrade signal. Architecture in 8.

**Gems held and gems collected (approved 13-12-2026, GDD D-27, built in VS-14).** `RunState.gems` stays the gems the player holds: shops subtract from it, and the HUD shows it through `gems_changed`. A second count, `RunState.gems_collected`, only grows. `SaveData` banks `gems_collected` and Run Results shows it. Only `RunState` writes either count, so a shop asks `RunState` to spend gems and never changes `gems` itself. The whole game pauses while a shop or power-up panel is open (D-26), so the gem streak timer must stop with it: it may not run on real time or keep processing while the tree is paused.

**Start-of-run order (decided 29-11-2026).** Godot runs `_ready()` children first, so `Game._ready()` (and `run_started`) comes after the `_ready()` of every node in `game.tscn`. Autoloads survive `reload_current_scene()`, so during those child `_ready()` calls `RunState` still holds the previous run's data. Rules for FP-13 and later:

* `RunState.reset()` emits `gems_changed(0)` after clearing, like any other change.
* Nodes inside `game.tscn` (HUD, debug overlay, anything else) never read `RunState` in their `_ready()`. They show run data only from `RunState` signals.

**Restart or quit mid-run (decided 29-11-2026, GDD D-31).** Restart and Quit in the pause menu (4.6) abandon the run: `game.gd` reloads the scene or closes the game **without** emitting `run_ended`, so the run's gems are not added to `SaveData` and no Run Results screen is shown. Only death or reaching the bottom ends a run (9).

### 2.5 Audio buses

`Master` → `Music`, `SFX`, defined in `default_bus_layout.tres`. Every `AudioStreamPlayer` must set its `bus` to `Music` or `SFX` so the volume settings (GDD 8.6) work.

**Shot sound (a first sound effect).** `WeaponData.shot_sound` holds the sound of the weapon; `basic_blaster.tres` uses `assets/audio/sfx/soundreality-sci-fi-gun-shot-312659.mp3`. `WeaponMount` makes one `AudioStreamPlayer` on the `SFX` bus (up to 4 overlapping plays) and plays it in `try_fire()` after the bullet is spawned. A weapon with no `shot_sound` is silent. Gem shot bullets and Frenzy bullets use the same sound for now (Frenzy bullets are not different yet). The source and licence of the file must be written down before release. Test: `tests/unit/test_weapon_mount.gd`.

**Stomp sound.** `StompRules.sound` (`resources/enemies/stomp_rules.tres` uses `assets/audio/sfx/stomp.mp3`) plays when the cat stomps an enemy. `StompBox.apply_stomp()` plays it through `Player.play_sfx()`, which has its own `AudioStreamPlayer` on the `SFX` bus (up to 4 overlapping plays), because the enemy dies in the same frame and would cut a sound of its own. `play_sfx()` is meant for the cat's other sounds too (hurt, landing). Spikes under the cat and the Drill stomp make no sound. Test: `tests/unit/test_stomp_box.gd`.

**Defeat sound.** `Game.enemy_defeat_sound` (default `assets/audio/sfx/enemy-defeat.mp3`) plays on `Events.enemy_killed`, for a shot and for a stomp alike. `Game` owns its own `AudioStreamPlayer` on the `SFX` bus (up to 4 overlapping plays), because the enemy is freed at once. The pitch changes by up to `defeat_pitch_range` (0.05) either way so repeated kills do not sound identical. It is separate from `Player.play_sfx()` on purpose: changing the stream of one player cuts its other sounds. A stomp kill plays both the stomp and the defeat sound. A sound for a hit that does not kill is not made yet. Test: `tests/unit/test_game.gd`.

**Block sounds.** `Breakable` has `hit_sound` (a hit that does not break it, `block-hit.mp3`), `break_sound` (a block with no gems, `block-break.mp3`) and `gem_break_sound` (a block that drops gems, and the huge gem vein, `block-gem-break.mp3`), set as defaults in the script so no scene changes. A hit that breaks the block plays only the break sound. Every break plays it, also a chain break and a Drill stomp. The block is freed at once, so `OneShotSfx.play()` (`scripts/audio/one_shot_sfx.gd`) makes the sound with its own `AudioStreamPlayer` on the `SFX` bus, adds it under the tree's root, and it frees itself when it ends. Pitch changes by up to 5%. It needs no container, so it never logs an error and does not touch the `pickups` container. Test: `tests/unit/test_breakable_sfx.gd`.

**Gem pickup sound.** `GemTuning.collect_sound` (`gem_tuning.tres` uses `assets/audio/sfx/collect-gem.mp3`) plays in `Gem.collect()`, through `OneShotSfx` because the gem is freed at once. Two things keep it from being noise: (1) the pitch rises with the gem streak, `1 + collect_pitch_step * min(streak, collect_pitch_max_streak)` (0.015 and 30, proposals), so a streak sounds higher up to 30 gems; (2) a gem that is picked up less than `collect_sound_interval` (0.04 s) after the last pickup sound makes no sound of its own, so a gem vein of 30 gems is not 30 sounds at once. The pitch does not have a random part. Test: `tests/unit/test_gem.gd`.

**Hurt sound.** `Player.hurt_sound` (default `assets/audio/sfx/hurt.mp3`) plays when `HealthComponent.damaged` fires, so for every hit that takes health: enemies, spikes, and the hit that kills. A hit ignored during the invulnerable time makes no sound. It uses `OneShotSfx` (pitch changes by up to 3%) and not `Player.play_sfx()`, so it does not cut another sound. The game freeze after a hit (`HitStop`) does not change the sound, because it slows `Engine.time_scale`, not the audio. Test: `tests/unit/test_player_health.gd`.

**Menu sounds.** `ChoicePanel.move_sound` and `PauseMenu.move_sound` (default `assets/audio/sfx/menu-select.mp3`) play when the selection moves to another slot or item (not when it stays, as with a single slot, and not on Confirm). `ShopStation.buy_sound` (`shop.mp3`) plays when a purchase goes through, `PowerUpStation.take_sound` and `ZoneTransition.take_sound` (`upgrade.mp3`) when the cat takes an upgrade, in a power-up room or during the fall between two zones. All four go through `OneShotSfx` at a pitch spread of 0.03 (a proposal), and `OneShotSfx` players now have `process_mode` Always, because these sounds are made while the game is paused by a panel or a menu. Tests: `test_choice_panel.gd`, `test_pause_menu.gd`, `test_shop.gd`, `test_power_up_station.gd`, `test_zone_transition_sfx.gd`.

**Music.** `MusicPlayer` (`scripts/audio/music_player.gd`, a `Node`) plays one track per state on the `Music` bus and crossfades (`crossfade_time` 1 s, `volume_db` -8, both proposals). `Game` makes it in `_ready()` and sets the state: `START` (`assets/audio/music/start-ost.mp3`) at the mouth of the well, `ZONE` (`zone-ost.mp3`) once the cat is below `surface_depth` (the same moment as `_in_run`), `GAME_OVER` (`gameover-ost.mp3`, plays once, fades in over 0.2 s) when the run ends in any way but `biome_cleared`, and `BIOME_CLEAR` (`biome-clear.mp3`, plays once, fades in over 0.2 s) after a cleared biome. Tracks loop or not in code (`loop` of the stream), so the import setting does not matter. The node has `process_mode` Always, so the music goes on in the pause menu and choice panels, and its fades ignore the HitStop time scale. It is not an autoload, as TDD 6 planned, because that needs `project.godot` (Lead); the music restarts with each run. Boss, shop and power-up music, biome change and the layers that follow the gem streak are not made yet. Test: `tests/unit/test_music_player.gd`.

---

## 3. Architecture Principles (Proposed)

1. **Composition over inheritance.** The enemy roster (GDD 6.3) is a mix of traits: shootable, stompable, spiked, flying, tracking. Building enemies from small component nodes avoids a deep, fragile class tree.
2. **Call down, signal up.** A parent may call methods on its children. A child never reaches up or sideways (`get_node("../../HUD")`). It emits a signal instead. This keeps every scene runnable on its own, so team members can work on scenes in parallel.
3. **Data in Resources, not in code.** Weapons, upgrades and biomes are `.tres` files. Designers tune numbers in the inspector without touching scripts, which fits the many "to be tuned in playtesting" values in the GDD.
4. **Run data and persistent data never mix.** `RunState` is wiped on death and `SaveData` is never wiped (GDD 3.11).
5. **Build only what the current milestone needs.** Many GDD values are still TBD. Do not build systems ahead of time.

---

## 4. Runtime Scene Tree (Proposed)

```
root
├── Events / RunState / SaveData          (autoloads; later: MusicPlayer)
└── Game (game.tscn)                      ← main scene and title screen (GDD D-31)

Game (scenes/game/game.tscn, scripts/game/game.gd)
├── World (Node2D)
│   ├── LevelChunks      ← level chunks stacked vertically (see 7)
│   ├── LevelFloor       ← StaticBody2D (`world` layer) that `game.gd` puts under the last chunk (7)
│   ├── SurfaceTitle     ← surface_title.tscn, game title at the mouth of the well (4.6)
│   ├── Player
│   ├── Enemies          ← spawned enemies go here
│   ├── Projectiles      ← bullets go here, so they are not freed with their shooter (group `projectiles`, 4.1)
│   └── Pickups          ← gems go here (group `pickups`, 4.1)
├── DescentCamera (Camera2D)
├── WellFrame (CanvasLayer)      ← covers the screen outside the well (D-15)
├── DebugOverlay (CanvasLayer)   ← hidden until F3
├── HUD (CanvasLayer)            ← hud.tscn (FP-14, 4.2)
├── RunResults (CanvasLayer)     ← run_results.tscn (FP-15, 4.3)
├── ChoicePanel (CanvasLayer)    ← choice_panel.tscn (VS-12, 4.4), group `choice_panel`, process_mode = Always
└── PauseMenu (CanvasLayer)      ← pause_menu.tscn (VS-04, 4.6), process_mode = Always
```

`game.tscn` is the main scene (FP-04). There is no `main.tscn`: the start of the level is the title screen, and a restart reloads the scene (GDD D-31). `LevelChunks` is a `ChunkStack` of `upper_caverns` chunks (7). The prototype `Headroom`, sections and `prototype_level.tscn` were removed at the merge step (production plan 3.5). `test_level.tscn` stays as a quick test sandbox.

### 4.1 Runtime containers: found by group (Established 27-11-2026)

Nodes spawned during play (bullets, gems) are added to a container node, never to `get_tree().current_scene` or to the node that spawns them. The spawner finds the container **by group**, not through an `@export`: enemies live inside chunk scenes that the chunk loader instantiates at runtime, so no parent scene could assign an `@export` on every enemy.

| Group | Container | Who adds to it | Created in |
|---|---|---|---|
| `projectiles` | `World/Projectiles` | `WeaponMount` (player bullets) | FP-04a / FP-04 |
| `pickups` | `World/Pickups` | `GemDropper` (gems) | FP-04 (used by FP-11) |
| `effects` | `World/Effects` | `Effects.spawn()` (flashes, smoke, debris, sparks, the turtle's shell, 5.9) | VS-35 (Lead, 24-12-2026) |

Rules:

* The group names are `StringName` constants in one place, `scripts/game/groups.gd` (`class_name Groups`: `Groups.PROJECTILES`, `Groups.PICKUPS`, `Groups.EFFECTS`), created in FP-04a. Code never types the string itself.
* A running scene has **exactly one** node in each group. The container gets the group in its `.tscn` (Node → Groups), not in code.
* The spawner looks the container up when it spawns: `get_tree().get_first_node_in_group(Groups.PICKUPS)`.
* **No container found:** the spawner calls `push_error()` and spawns nothing. It never falls back to `current_scene`. `WeaponMount.try_fire()` then does nothing at all: no ammo spent, no cooldown, no signals, returns `false`. The test runner fails a test on any engine error, so a test or sandbox that spawns things must provide the container itself.
* **Exception, `effects`:** effects only show what happened and no rule depends on them, so `Effects.spawn()` without a container spawns nothing and logs **no** error. Tests that do not look at effects need no `effects` container. The contract tests below still check that `game.tscn` and `test_level.tscn` have one.
* Every scene that can spawn things provides the containers: `game.tscn` and `test_level.tscn`. Unit tests call `add_container(Groups.PROJECTILES)` (`TestCase`), which adds a bare `Node2D` in the group under the test. A test of the error path calls `expect_error("<part of the message>")` first: the runner does not count that error as a failure, and fails the test if the error never comes.
* Contract tests: `test_game.gd` checks that `game.tscn` has exactly one node in each group, at the paths above; `test_level_containers.gd` checks the `test_level.tscn` sandbox. FP-11 adds a test that a dying enemy's gems appear under the node in group `pickups`.
* Enemies placed in chunks need no container. A `World/Enemies` group is added only when something spawns enemies at runtime (Phase 2).


### 4.2 HUD (FP-14)

`scenes/ui/hud.tscn`, script `scripts/ui/hud.gd` (`class_name Hud`, a `CanvasLayer` on layer 6: above `WellFrame` on 5, below `DebugOverlay` on 10). It replaces the placeholder `HUD` node in `game.tscn`.

* **Structure (VS-32):** `Hud` is the only HUD node that listens to signals. It passes the values down to four widgets, each a `Control` that draws its sprites (`assets/sprites/ui/hud/`) in `_draw()`. A widget knows nothing about `Events` or `RunState`.

| Node | Script | Called by `Hud` | Place |
|---|---|---|---|
| `HealthBar` | `scripts/ui/health_bar.gd` | `set_health(current, maximum)` | Left strip. One part per health; the heart blinks at the last one |
| `GemCounter` | `scripts/ui/gem_counter.gd` | `set_gems(total)` | Right strip. The number rolls to the new total, also while the game is paused |
| `AmmoGauge` | `scripts/ui/ammo_gauge.gd` | `set_ammo(current, maximum)` | Right strip, next to the well. Fixed height, one part per bullet; a shot bursts the spent part, a reload flashes |
| `StreakMeter` | `scripts/ui/streak_meter.gd` | `set_streak(streak, threshold)`, `set_frenzy(active)`, `set_time_left(ratio, seconds)` | Top centre of the well, y 8..24 |

* **Layout:** everything sits in the dark strips outside the well (screen x 208..432, D-15), except `StreakMeter` (D-32). `test_hud.gd` allows only that exception and checks that it stays within the top 32 px. `WellFrame` only draws the dark strips and a 2 px white line (`#faf9fa`) along each side of the well. The lines sit just outside it (x 206..208 and 432..434), so they cover none of the playfield.
* **Data:** health from `Events.player_health_changed`, gems from `RunState.gems_changed`, ammo through `Hud.set_ammo(current, maximum)`. The HUD never reads run data from `RunState` in `_ready()` (2.4).
* **Wiring (done 06-12-2026):** `game.tscn` instances `hud.tscn` as `HUD`, and `game.gd` connects `_player.ammo_changed` to `$HUD.set_ammo` in `_ready()`. `WeaponMount` sends its first `ammo_changed` deferred, so this connection still catches the starting ammo. `test_game.gd` checks both.
* **Gem streak and Frenzy (GDD 3.8, D-09, D-32):** the meter is hidden at streak 0 and after `Events.run_ended`. Below the threshold (`RunState.streak_tuning.frenzy_threshold`) its bars grow with the streak. Between `Events.frenzy_started` and `frenzy_ended` it shows "GEM FRENZY" and the bars shrink towards the text with `RunState.streak_time_left / streak_time`, read in `_process` because there is no per-frame signal (2.4), and only while the last announced streak is above 0. It blinks below `blink_below` (1.0 s, proposed). On screen the state is called "GEM FRENZY", in the rules and the code it stays Frenzy.
* **Tests:** `test_hud.gd` (signals reach the widgets, layout), one file per widget, and `test_ui_sprites.gd` (sheet sizes the code relies on).
* **Debug overlay:** hidden at the start in `game.tscn` (VS-04). `DebugOverlay.toggle()` shows or hides it. The key is the input action `toggle_debug`, F3 (2.2, decided 06-12-2026). **Test keys (debug build only):** F5 turns god mode on or off (`HealthComponent.invincible`: `take_damage()` is ignored, `kill()` still works; the overlay shows "GOD"), F6 gives one more heart and fills health. They are plain keys, not input actions, so `project.godot` and an exported game never have them.


### 4.3 Run Results (FP-15)

`scenes/ui/run_results.tscn`, script `scripts/ui/run_results.gd` (`class_name RunResults`, a `CanvasLayer` on layer 20, hidden until the run ends). It is a child of `game.tscn`.

* **Shows (VS-32):** the title "CLEARED!" for `&"biome_cleared"`, "GAME OVER" for every other cause (`RunResults.title_for()`; the screen does not say why the run was lost, Lead, 13-12-2026), the gems of this run (`RunState.gems_collected`), the total (`SaveData.total_gems`) and "Retry".
* **Sequence:** title, gems, total, each `step_time` (0.2 s) after the other. The total then counts up from its value before this run (`count_time`, 0.6 s) and Retry appears with focus. All of it runs on real time, because dying freezes the game (`HitStop`).
* **Locks:** a press during the first `input_lock_time` (0.5 s) does nothing, because Space also fires. After that a press calls `skip()`, which shows everything at once, and Retry works `skip_lock_time` (0.35 s) later, so the same press or a double press never retries.
* **Trigger:** it listens to `Events.run_ended`. `SaveData` must add the run's gems to `total_gems` before this screen reads it (9, FP-17): both listen to `run_ended`, and the `SaveData` autoload connects first. Until FP-17 the total does not yet include the run just ended.
* **Retry:** the screen emits `retry_requested` and does nothing else (call down, signal up).
* **Wiring (done 06-12-2026):** `game.tscn` instances `run_results.tscn` as `RunResults`, and `game.gd` connects its `retry_requested` to `_restart()`, the same reload as Restart in the pause menu (4.6). `test_game.gd` checks both.
* **New causes:** add a title to `RunResults.CAUSE_TITLE` when a run ends in a way that is not a plain loss.

### 4.4 Choice panel (VS-12)

`scenes/ui/choice_panel.tscn`, script `scripts/ui/choice_panel.gd` (`class_name ChoicePanel`, a `CanvasLayer` on layer 10, hidden, `process_mode` Always, in group `Groups.CHOICE_PANEL`). One instance lives in `game.tscn`. Power-up rooms and the shop (VS-14) share it (GDD D-26).

* **API:** `open(title, entries: Array[ChoiceEntry], allow_exit = false)`, `close()`, `move_selection(step)`, `confirm()`. Signals: `chosen(index)` and `exited`. `ChoiceEntry` (`scripts/ui/choice_entry.gd`, a `RefCounted`) is only what the player sees: `title`, `description`, `icon`, `cost_text` (the price as a plain number, the panel draws the gem; empty = free), `enabled` (false greys the slot out and refuses it) and `too_expensive` (the player holds fewer gems than the price; the price turns red). The panel knows nothing about upgrades or prices: the room that opened it keeps its own list and acts on the index.
* **Input:** only the existing actions. `move_left` and `move_right` move the selection (wrapping), `jump` takes the selected slot. It handles input itself and marks it handled. `allow_exit` adds one last slot, "Leave": a shop passes it, a power-up room does not (the upgrade is free).
* **Pause (D-26):** `open()` sets `get_tree().paused = true`, `close()` clears it. Enemies, bullets, the player and the gem streak timer (`RunState._process`, 2.4) all stand still; only the panel keeps working. `_exit_tree()` clears the pause if the panel is freed while open. The pause menu (4.6) uses the same flag: it does not open while the tree is paused.
* **The opening press cannot take a slot:** `confirm()` does nothing for `confirm_lock` seconds after opening (0.25 s of real time, proposed). On closing, the panel releases the `jump` action so the press that took a slot does not also jump the cat.
* **Layout (VS-32, D-32):** a band as wide as the well (`choice_band.png`) with one row of icons, 48 px apart, so four fit. The selected icon is raised, keeps its colours and has the arrow above it; the others are tinted, disabled ones grey even when selected. Only the selected entry shows its name, price and description, which slide in by 6 px when the selection moves. The exit slot has its own icon (`leave.png`).
* **Tests:** `tests/unit/test_choice_panel.gd`, and `test_game.gd` checks that `game.tscn` holds exactly one `ChoicePanel` in the group.

### 4.5 UI theme (VS-34)

`resources/ui/game_theme.tres` is the theme of the whole project (`gui/theme/custom`), so every screen gets it without any setup. The screens are `CanvasLayer`s, which do not pass a theme down, so a theme per scene would be easy to forget.

**Rule:** never set a font or a font size in a scene or in code. Set `theme_type_variation` to one of the types below, or add a type to the theme. A pixel font is only sharp at its native size or a whole multiple of it. `test_ui_theme.gd` checks this for the HUD, Run Results, the choice panel, the pause menu, the title and the debug overlay: add every new screen to it.

| Type | Base | Font | Colour | Used for |
|---|---|---|---|---|
| (default) | | Press Start 2P, 8 px | `#faf9fa` | HUD, headings, item names, prices, buttons |
| `BodyLabel` | `Label` | Ark Pixel, 10 px | `#faf9fa` | Descriptions, debug overlay |
| `HintLabel` | `Label` | Ark Pixel, 10 px | `#aca6c6` | Key hints |
| `TitleLabel` | `Label` | Press Start 2P, 16 px | `#faf9fa` | Only the game title on the title screen (VS-04) |
| `CursorButton` | `Button` | Press Start 2P, 8 px | `#ffe14d` on focus | A button without a frame, next to a `>` cursor (Run Results) |

| Colour | Role |
|---|---|
| `#0d0b14` | Background |
| `#1c1926` | Panels and buttons |
| `#faf9fa` | Main text, ammo, bar during Frenzy |
| `#aca6c6` | Secondary text, content of a slot that is not selected |
| `#6e6a7c` | Normal border, disabled content, empty part of a bar |
| `#35e0c0` | Gems, streak bar, edge of the Frenzy bar and text |
| `#ffe14d` | Focused button, menu cursor, choice arrow, ammo flash |
| `#ff3b4e` | Health, danger, empty gun, a price the player cannot pay |

* **Frames:** flat, square corners, 1 px border, 8 px from the edge to the content.
* **HUD layout:** see 4.2.
* **Icon sizes:** upgrades, shop items and "Leave" 24×24.
* **Fonts:** `assets/fonts/`, imported with no antialiasing, hinting, subpixel positioning or system fallback. Both are OFL: `CREDITS.md` lists the sources, and the license files ship with the build (`include_filter`).

### 4.6 Title screen, pause menu and settings (VS-04, GDD D-31)

**Title screen.** The level starts at the mouth of the well. `World/SurfaceTitle` (`scenes/game/surface_title.tscn`, no script) shows the title and `Esc: menu` in the world, so both scroll away when the cat falls. `Game.surface_depth` (`@export`, 192 px) is the line between the two: once the cat has been below it, the run has begun and stays so until it ends. `test_game.gd` checks that the title covers no terrain of `intro.tscn` and that the cat comes to rest above `surface_depth`, so a change to the top of the intro that breaks this fails a test.

**Pause menu.** `scenes/ui/pause_menu.tscn`, script `scripts/ui/pause_menu.gd` (`class_name PauseMenu`, a `CanvasLayer` on layer 15, hidden, `process_mode` Always).

* **API:** `open(in_run)`, `close()`, `move_selection(step)`, `select()`, `back()`, `is_open`. Signals: `restart_requested` and `quit_requested`, emitted after the menu has closed and the game runs again. `game.gd` reloads or quits; the menu never does.
* **Who opens it:** `game.gd`, on the action `pause`, unless the run is over. `open()` does nothing while the tree is already paused, so it never opens over the choice panel (4.4).
* **Pages:** Paused (Resume, Restart only in a run, Settings, Quit, total gems), Settings (Back, Shake, Sound, Fullscreen), and the questions `Restart?` and `Quit?` (Yes, No). The gem warning shows only in a run.
* **Input:** `move_left` or `ui_up` goes to the previous item, `move_right` or `ui_down` to the next, wrapping. `jump` or `ui_accept` takes the item. `pause` goes back one step. Closing releases `jump`, so the cat does not jump.

**Settings.** `GameSettings` (`scripts/game/game_settings.gd`, static functions) is the only place that changes them. Each setter stores the value in `SaveData`, applies it and writes the file. `game.gd` calls `GameSettings.apply()` when a run starts. Shake sets `DescentCamera.shake_enabled`, Sound sets the volume of the `SFX` bus (0% mutes it), Fullscreen sets the window mode; `GameSettings.window_mode()` decides it, because a headless test cannot switch a real window. A new setting needs a field in `SaveData`, a setter here and an item in the menu. Music volume comes with the music (VS-33).

* **Tests:** `test_pause_menu.gd`, `test_game_settings.gd`, `test_save_data.gd`, `test_game.gd`, `test_ui_theme.gd`.

---

## 5. Combat Components (Proposed)

### 5.1 Components

| Component | Node type | Role |
|---|---|---|
| `HealthComponent` | Node | Holds HP. Emits `damaged(amount)` and `died`. `kill()` drops HP to 0 ignoring invulnerability (stomp kills), so every death emits `died`. |
| `Hitbox` | Area2D | **Deals** damage (bullets, spikes, enemy bodies). Calls `take_damage(damage, global_position)` on the body, so the player is pushed away from it (GDD D-33). |
| `Hurtbox` | Area2D | **Receives** damage and forwards it to `HealthComponent`. With `bullet_proof` (the turtle, GDD D-29) `take_hit()` does nothing, and a player bullet that touches it breaks with a spark, even a piercing one. |
| `StompBox` | Area2D on top of an enemy | Detects the player landing on it from above. |
| `SpikeTop` | Area2D on top of an enemy | Detects the player landing on it from above, then costs 1 health and knocks the cat up (`damage`, `bounce_force`). Used by the spiked enemy (D-17) and by `TerrainSpikes` (5.6). |
| `GemDropper` | Node2D | Spawns `count` gems at its own position when its `HealthComponent` (set through `@export health`) emits `died`. Gems go into the group `pickups` container, never under the dying node. Spawning is deferred one frame. Without a container it calls `push_error()` and drops nothing (4.1). |

`PatrolEnemy` takes `StompBox` or `SpikeTop` as optional children. These live in `scripts/components/`. Each one is a small script with `class_name` so it can be added as a node in any scene. It also takes an optional `AnimatedSprite2D` named `Sprite`, which plays `walk` and is flipped to face the walking direction (VS-31).

### 5.2 Building the GDD enemies from components

| Enemy (GDD 6.3) | Hurtbox takes bullets? | StompBox? | Hitbox on top? |
|---|---|---|---|
| Bat, Alien Jelly, Flying Eyeball, UFO, Mini UFO, Robot Soldier | ✅ | ✅ | ❌ |
| Turtle (stomp only) | ❌ (a `Hurtbox` with `bullet_proof`: bullets break on it, VS-08) | ✅ | ❌ |
| Crawler, Giant Spiked Snail (shoot only) | ✅ | ❌ | ✅ — stomping hurts the player |
| Spiked Platform | ❌ | ❌ | ✅ |
| Turret | TBD (GDD 6.3) | TBD | TBD |

Movement behaviour (tracking, horizontal patrol, wall crawling) is a separate script or component per movement type, reused across enemies.

### 5.3 Collision matrix

`layer` = what the object is. `mask` = what it detects.

| Object | Layer | Mask |
|---|---|---|
| Player body | `player` | `world`, `breakable` |
| Player bullet | `player_projectile` | `enemy`, `breakable`, `world` |
| Enemy hurtbox | `enemy` | — (detected by bullets) |
| Enemy bullet | `enemy_projectile` | `player`, `world` |
| Hazard | `hazard` | `player` |
| Pickup | `pickup` | `player`, `world` (lands on the ground instead of falling through, decided 29-11-2026) |
| Breakable | `breakable` | — |

### 5.4 Gem (FP-10)

`scenes/pickups/gem.tscn`, script `scripts/pickups/gem.gd` (`class_name Gem`, a `CharacterBody2D`), values in `GemTuning` (`resources/pickups/gem_tuning.tres`, numbers in `prototype_parameters.md` 1.6).

* **Body:** layer `pickup`, mask `player` + `world` (5.3), so it rests on the ground. Children `MagnetArea` and `PickupArea` (`Area2D`, no layer, mask `player`) find the player without any group or node path.
* **Spawner contract (FP-11):** instantiate `gem.tscn`, add it to the node in group `pickups` (4.1), then call `gem.toss()`. The gem pops up and sideways, falls, and rests on the ground. It never disappears by itself (D-07).
* **Magnet:** once a living player has come within `magnet_radius` and the gem is at least `magnet_delay` old, the gem flies to the player until picked up. A player who came within range during the delay is remembered even after leaving it, so a cat falling past is still chased. A gem already flying never restarts its flight. The flight starts at `magnet_start_speed` and speeds up by `magnet_acceleration` to `magnet_speed`. It does not let go if the player moves away, and falls again only if the player dies. Touching the gem (`PickupArea`) picks it up at once, even during the delay.
* **Pickup:** touching a living player emits `Events.gem_collected(amount)` once, then the gem frees itself. `gem.gd` is the only emitter. Counting is `RunState`'s job (FP-13).


### 5.5 Breakable block (FP-12)

`scenes/breakables/breakable_block.tscn`, script `scripts/breakables/breakable.gd` (`class_name Breakable`, a `StaticBody2D`). One tile (16×16). The art is grey rubble in the tileset's colours, denser than the rock and framed by a 1 px black border, so it never reads as plain rock (GDD 3.5, 7.2). A `Sprite2D` named `Sprite` holds two art variants side by side (`hframes = 2`), and `_ready()` shows one at random. Art: `assets/sprites/breakables/breakable_block.png` (the gem block) and `breakable_block_plain.png` (the plain block), each 32×16 with two variants.

* **Collision:** layer `breakable`, mask none (5.3). The player's mask already has `breakable`, so the cat stands on it. Player bullets also mask it and call `take_hit(damage)` on the body (the `PlayerBullet` contract).
* **Components:** `Health` (`HealthComponent`, 1 hit) and `GemDropper` (`count` 2, a proposal for the Lead to tune). The block frees itself on `Health.died`. Nothing calls `queue_free()` to break it directly.
* **Chain break (VS-13):** every `Breakable` joins the group `breakable_blocks` (used only between blocks, not a container). With the Chain break upgrade, `Breakable._on_died()` asks the touching blocks to `chain_break()`: after `chain_delay` (0.08 s) each one is killed through `Health.kill()`, so its gems drop and its own neighbours follow. A block already waiting is not asked twice, so the chain cannot loop. A block killed by a chain frees itself deferred, so the `GemDropper` call queued before it still runs.
* **Huge gem vein (VS-16, D-28):** `scenes/breakables/big_gem.tscn` uses the same `Breakable` script and the same layer as a block, so shots, Chain break and Drill stomp work on it unchanged. A mound two tiles wide (Lead, 17-12-2026, VS-31b): the body is a `ConvexPolygonShape2D` that follows the drawing, 32 px wide and 24 px tall, its bottom 16 px below the node like the old 32×32 box, so placement did not change. `Health` 30 (three basic shots), `GemDropper` `count` 30, more than half of the Frenzy threshold of `StreakTuning` (50, D-35; test `test_big_gem.gd`). The node sits at the centre of the vein, so the Level Designer places it at the marker `BigGem` (`level_metrics.md` 6.6) and removes the marker. Two things to know: Chain break only spreads between blocks one tile apart, so it does not reach the vein, and Drill stomp breaks it in one landing. **Art (VS-31b):** the child `Sprite` is an `AnimatedSprite2D` running `GemVeinSprite` (`scripts/breakables/gem_vein_sprite.gd`), frames in `resources/breakables/big_gem_frames.tres` from `assets/sprites/breakables/big_gem.png`: a mound of gems with an uneven edge, like the body under it (test `test_its_body_follows_the_drawing`: within 3 px over every column). It rests on the first frame of `shimmer` and plays the 4 frames once every `shimmer_wait_min` to `shimmer_wait_max` seconds (3–6). A hit that does not break the vein shows the white `flash` frame for `flash_time` (0.07 s), heard through `health` (`HealthComponent.damaged`). Both timers follow `RunState.world_speed`. Tests: `test_big_gem.gd`.
* **Random gems (17-12-2026):** the gem block is not always a gem block in play. `breakable_block.tscn` has `random_gems = true`; when `ChunkStack` builds the level it keeps each such block with chance `gem_block_chance` (0.6, a proposal) and calls `Breakable.remove_gems()` on the rest, which frees the `GemDropper` and swaps the `Sprite` texture for `plain_art` (`breakable_block_plain.png`, same variant), so it looks and behaves like `breakable_block_plain.tscn`. The `Sprite` node is optional: the huge gem vein (`big_gem.tscn`) shares the script, and its `Sprite` is an `AnimatedSprite2D`, so `Breakable` leaves it alone. Blocks placed by hand as plain, the huge gem vein and any chunk with a big gem marker (a child of `Markers` whose name starts with `BigGem`: `BigGem`, `BigGem1`, `BigGem2`; `ChunkStack.is_reward_room()`) are never changed. `ChunkStack.rng` is the dice (null = a fresh random one; tests set a seed). Tests: `test_random_gem_blocks.gd`.
* **Placing:** level designers put instances straight under a chunk's `Breakables` node, at the centre of a tile, in place of the `breakable_marker` tile (`level_metrics.md` 6.4).
* **Two kinds (GDD 3.5):** `breakable_block.tscn` is the block with gems (`breakable_block.png`: a small cyan gem with a pointed bottom and two gem shards sit in black pockets of the rubble; `GemDropper` with `count` 2). `breakable_block_plain.tscn` is the block without gems (`breakable_block_plain.png`: rubble only, no `GemDropper`; same script, layer and 10 health). Same size and collision, so the level builder chooses by scene alone. The gem shape means the kinds differ by shape and not by colour alone. When a plain block breaks nothing is dropped, so it needs no `pickups` container. Tests: `test_breakable.gd`.

### 5.6 Terrain spikes (VS-03)

`scenes/hazards/terrain_spikes.tscn`, script `scripts/hazards/terrain_spikes.gd` (`class_name TerrainSpikes`, a `Node2D`). One tile (16×16), origin at the tile centre (D-23).

* **Art:** a `Sprite2D` named `Sprite` with three variants side by side (`assets/sprites/hazards/terrain_spikes.png`, 24×24 frames, `hframes = 3`); `_ready()` shows one at random. Each variant is a cluster of white faceted shards with grey shadow faces and a black outline, filling the tile; the tallest tip rises 2–3 px above it.

* **Components:** one `SpikeTop` child on layer `hazard`, mask `player` (5.3), with its `damage`, `bounce_force` and `Sparks`. Player bullets do not mask `hazard`, so they pass through.
* **Touch rule:** any contact counts (landing, walking in, jumping in sideways), unlike the spiked enemy, so `TerrainSpikes` calls `SpikeTop.apply_spike()` itself instead of `try_spike()`. It skips only a player who is both rising and invulnerable, which is the moment after a knock up. An invulnerable player on the floor is still knocked up without damage.
* **No refill, guaranteed:** the area is a full tile tall and the scene sets `process_physics_priority = -1`, so the spikes react before the player's feet reach the floor and refill the gun. Changing either one, or raising `max_fall_speed` above 480 px/s, can break this. `test_terrain_spikes.gd` checks 241 fall heights.
* **Placing:** straight under a chunk's `Hazards` node (7), rules in `level_metrics.md` 6.3.

---

### 5.7 Power-up station (VS-12)

`scenes/rooms/power_up_station.tscn`, script `scripts/rooms/power_up_station.gd` (`class_name PowerUpStation`, an `Area2D`). The object of a power-up room (GDD 3.9, D-20, D-26): a gem in a bubble (art below, no text prompt: Lead, 18-12-2026) and a detection zone of 64×32 px centred on it (layer none, mask `player`).

* **Opening:** the station calls `Player.enter_interact_zone()` when the cat enters its zone and connects to `Player.interact_requested`. The player emits that signal instead of jumping when the button is pressed on the ground while standing still next to a room or shop (`Player.can_interact()`: zone count above 0, on the floor, `abs(velocity.x) <= PlayerTuning.interact_max_speed`, 10 px/s proposed). The station then draws `choice_count` (3) upgrades with `UpgradePool.pick()` (random, no repeats, never one the run already has) and opens the panel (4.4) without an exit slot. The panel is found by group; without one the station logs `push_error()` and does nothing.
* **Taking one:** `RunState.add_upgrade()` applies it, the bubble pops and the station is spent for the run. A spent station no longer takes over the button, so the cat jumps past it. A pool with fewer than `choice_count` upgrades left offers fewer; an empty one opens nothing.
* **Pool:** `@export pool` is an `UpgradePool` (`resources/upgrades/upgrade_pool.tres`, the upgrades built so far). The rest of the VS upgrades are added to it one by one. The room offers `choice_count + RunState.extra_choices` upgrades (3, or 4 with Extra choice).
* **Placing it:** instance the scene at the `PowerUp` marker of a power-up chunk (VS-23, `level_metrics.md` 6.6). The cat needs floor to stand on next to it. Nothing places it automatically yet.
* **Art (VS-31b):** the child `Sprite` is an `AnimatedSprite2D` with frames in `resources/rooms/power_up_station_frames.tres` from `assets/sprites/rooms/power_up_station.png` (five 32×32 frames). It is 32×32 px with its bottom 8 px below the node, where the old 16×16 box ended, so a station at a `PowerUp` marker stands on the same floor. `idle` is a gem floating in a bubble. Taking an upgrade plays `pop` (the bubble flashes three times, then bursts, about 0.6 s), and when it ends the sprite rests on `spent`, the empty base. Its speed follows `RunState.world_speed`.
* **Tests:** `test_power_up_station.gd`, `test_player_interact.gd`, `test_upgrade_pool.gd`.

### 5.9 Effects (VS-35, VS-08, GDD D-29, D-34)

Short pictures that show what happened. No rule depends on them: the gems, damage and deaths happen the same without them. Scenes in `scenes/fx/`, scripts in `scripts/fx/`, art in `assets/sprites/fx/` (the shell: `assets/sprites/enemies/patrol_shell.png`).

* **Spawning:** `Effects.spawn(source, scene, at)` (`class_name Effects`, static) instantiates `scene` into the `effects` container (4.1) at the global point `at`. It returns null and spawns nothing, with no error, when the scene is null, `source` is outside the tree or there is no container.
* **One-shot effects:** `OneShotEffect` (an `AnimatedSprite2D`) plays its `default` animation once and frees itself. Its SpriteFrames (`resources/fx/*_frames.tres`) must not loop.

| Scene | Frames | When | Spawned by |
|---|---|---|---|
| `death_flash.tscn` | 3 × 32×32, 50 ms | An enemy dies or a block breaks | `PatrolEnemy.death_effects`, `Breakable.break_effects` |
| `death_smoke.tscn` | 8 × 24×24, 60 ms | Same | Same |
| `bullet_impact.tscn` | 6 × 24×24, 30 ms; `offset` (0, −8) puts the foot of the splash on the surface | A player bullet breaks on the terrain (a body without `take_hit()`); spawned on the surface the bullet crossed (a ray along its last step), not where it ended up inside the ground | `PlayerBullet.impact_effect` |
| `shell_spark.tscn` | 5 × 16×16, 50 ms | A player bullet breaks on a `bullet_proof` Hurtbox (D-29) | `PlayerBullet.spark_effect` |
| `gem_get.tscn` | 4 × 48×16, 20 ms | A gem is picked up, where the gem was | `Gem.collect_effect` |

* **Debris:** `debris.tscn`, a `DebrisPiece` (`Sprite2D`, 4 frames of 8×8 that are the piece at different angles). `Breakable` throws `debris_count` (4) pieces up and out; each falls (`gravity`), turns and frees itself after `lifetime` (0.6 s). No collision.
* **The turtle's shell (D-34):** `turtle_shell.tscn`, a `FadingCorpse` (`Sprite2D`, 24×24; the turtle's walk frames are 24×16, its feet on the bottom row, `z_index = -1` so it is under the cat and the enemies). `PatrolEnemy.corpse_scene` spawns it where the enemy died, facing the way the enemy faced, and hides the enemy for the rest of its death flash. It stays `hold_time` (1 s), fades out over `fade_time` (1 s) and frees itself, or frees itself sooner if it leaves the screen. Only a picture: no collision, it gives nothing; the gems drop at once through `GemDropper` as before. Only the turtle sets `corpse_scene`.
* **Draw order:** `World/Effects` comes after the player, the enemies and the gems, so flashes and smoke draw over them; the shell uses its negative `z_index` to go under.
* **Art:** every PNG is the Lead's to draw (VS-35). Until then they are blank sheets of the right size, so the code runs and nothing shows. A sheet with a different frame count needs its `*_frames.tres` (or `hframes`) updated.
* **Tests:** `test_effects.gd`, `test_player_bullet.gd`, and effect tests in `test_patrol_enemy.gd`, `test_spiked_enemy.gd`, `test_breakable.gd`, `test_gem.gd`. The containers: `test_game.gd`, `test_level_containers.gd`.

---

## 6. Player (Proposed)

### 6.1 State machine

```
Idle ⇄ Run → Jump → Fall → Land → Idle
Any state → Hurt → Dead
Jetpack                            ← escape sequence only (GDD 4.4)
```

* **Landing:** store `velocity.y` **before** `move_and_slide()` (it resets to 0 on landing) and emit `landed(speed)`. Landing is always safe and refills ammo (GDD D-13). `Player.stomp_speed()` uses the stored touchdown speed when a stomp happens in the landing frame.
* **Maximum fall speed:** clamp `velocity.y` to a terminal velocity. Besides game feel, this prevents tunnelling: at 60 physics ticks per second, a 16 px tall body moving faster than ~960 px/s can pass through thin platforms.
* **Escape sequence (GDD 4.4)** inverts the rules (thrust up, camera scrolls up). It is a separate `Jetpack` state, not `if is_escaping` checks scattered through the code.

* **Interaction (VS-12, D-26):** the one button opens a room or shop panel instead of jumping when `can_interact()` is true (5.7). Elsewhere it works as before. In the air nothing changes.
* **Jet brake (VS-13):** with no ammo, if `RunState.has_upgrade(&"jet_brake")`, a held button (after a press in the air, like firing) works like a jetpack instead of the small dry brake (D-16). The first press in a fall kicks the cat up at `jet_brake_lift_speed` (a short rise, about 20 px; a faster rise is not cut). After that every tick slows the fall by `jet_brake_decel * delta`, down to `jet_brake_fall_speed` and no further, so the cat floats down slowly. It never hovers. The kick is used up for the rest of the fall; landing, `bounce()` and `hurt_bounce()` give it back, so tapping the button cannot climb forever.

### 6.2 Weapon

A `WeaponMount` child node fires downward using a `WeaponData` resource (see 8). Weapon modules (GDD 3.9) swap or modify that resource.

Implemented in `scripts/weapons/weapon_mount.gd`. In Frenzy (`Events.frenzy_started` to `frenzy_ended`, D-09) the mount fires bullets with `WeaponData.frenzy_damage` and sets `PlayerBullet.frenzy`, which marks it as a Frenzy bullet. A Frenzy bullet is `WeaponData.frenzy_bullet_scale` (1.5) times as big: `PlayerBullet.size_scale` scales the picture and its own copy of the hitbox together (D-35), and the hitbox must stay no wider than the cat (10 px). The art `assets/sprites/projectiles/bullet.png` is a white capsule with a black outline, centred on the 4×8 hitbox. Frenzy also shows on the muzzle flash, which `PlayerVisual` tints with `frenzy_flash_color` from `Events.frenzy_started` to `frenzy_ended`. Fire rate and recoil stay the same. The player calls `try_fire(shooter_vy)` and `refill()`; the mount reports recoil through its `fired(recoil, max_rise)` signal. Values: `docs/prototype_parameters.md`.

### 6.3 Visual (FP-32)

`Player/Visual` (`PlayerVisual`, `scripts/player/player_visual.gd`) draws the cat. It holds four `AnimatedSprite2D` nodes: `HitBurst` (`top_level`, so it stays where the cat was hit, and `z_index` -1, so it is drawn under the cat, the enemies and the terrain), `LandDust` (`top_level`, so it stays where the cat landed), `MuzzleFlash` and `Sprite`. It never reads input or changes the player: `player.gd` calls down to it.

| Player state | Call | Shown |
| :-- | :-- | :-- |
| On the floor | `update_pose(true, speed_ratio, vertical_speed)` | `idle` when slow or stopped by a wall. Moving: `walk` on two legs for `walk_ticks` (0.4 s), then `run` on four. Both follow the real speed |
| In the air | `update_pose(false, speed_ratio, vertical_speed)` | `jump` while rising, `fall` while falling. A jump out of `run` shows `leap_up` and `leap_down` on four legs instead, until the cat lands, fires or falls faster than `leap_max_fall_speed`. Moving in the air counts towards `walk_ticks`, so the cat lands running |
| Landing | `play_land(fall_speed)` | `land`: squashed, then up again (0.12 s). Below `land_hard_speed` it skips the squash and the dust, below `land_min_speed` it shows nothing. Moving or jumping cuts it short, so it never delays the controls |
| Each shot | `play_shoot()` | `shoot` and the flash start over from frame 1. Once `shoot` has played, the cat goes back to `jump` or `fall`; landing also ends it |
| Horizontal input | `face(direction)` | Flips the sprite. No input keeps the current side |
| Stomp | `play_tumble(direction)`, from `Player.bounce()` | `tumble`: one roll of 8 frames (`cat_tumble.png`, 0.43 s). The drawing rolls clockwise, so it is mirrored for a cat flying left (`direction` -1, the sign of the horizontal speed; 0 keeps the side); `face()` waits until the tumble ends. Landing or firing ends it (GDD D-33) |
| Hit that does not kill | `play_hurt(direction)` | `tumble` the way the cat is knocked, and `HitBurst` plays `burst` where the cat is: a white disc for one frame, a ring, then white and red shards (`hit_burst.png`, 0.26 s) |
| Dead | `show_dead()` | The current frame, darker |

Player calls `blink(shown)` every frame while invulnerable, `hurt_blink_hz` (20) times a second counted from the hit, so the cat shows on the first frames. Only `Sprite` blinks: the burst and the dust stay visible. A hit through `Player.take_damage(amount, source)` with a `source` position pushes the cat away from it at `PlayerTuning.hurt_knockback` and knocks it up at `hurt_hop`; spikes call it without a source and bounce the cat themselves. Frame timing lives in `resources/player/player_frames.tres` and `muzzle_flash_frames.tres`: the speed is 100 FPS, so a frame `duration` of 1 is 10 ms. `idle` plays the four frames of `player_idle.png`, then the four of `cat_idle_blink.png`, so the cat blinks once per loop (1.64 s). `MuzzleFlash` sits at y 12, right under the feet and level with `WeaponMount`.

---

## 7. Level Structure (Established for Phase 1)

The GDD requires a **fixed biome order** but **safe randomness** (GDD 3.10: randomness must never create unwinnable situations). Levels are therefore built from **hand-made chunks** stacked vertically:

```
Biome = [intro chunk] + N × [random chunk from pool] + [special chunk?] + [transition chunk]
                                                        (shop / huge gem vein / weapon module)
```

* **Chunk standard** (FP-02, full rules for designers in `docs/level_metrics.md` section 6): 14 columns of 16 px tiles (walls at columns 0 and 13); height in units of 22 rows (352 px); rows 0–3 empty in columns 1–12 with no enemies, breakables or hazards; the bottom row has no rule, so where a chunk opens is up to the Level Designer (exit rule dropped 13-12-2026); walls never use the `breakable_marker` tile.
* **Scene:** root `LevelChunk` (`scripts/levels/level_chunk.gd`, `@export height_units`, `height_px()`), with children `Terrain` (`TileMapLayer`, tileset `resources/tilesets/grey_box.tres` on layer `world`), `Enemies` and `Breakables`. Enemies and breakables are placed directly as scene instances. `Hazards` (Node2D) is optional and holds `TerrainSpikes` (5.6, VS-03); the chunk standard test checks their placement. A chunk that will hold a shop, power-up or big gem may also have a `Markers` Node2D whose `Marker2D` children (`Shop`, `PowerUp`, `BigGem`) mark where those objects go (`docs/level_metrics.md` 6.6); the chunk standard test ignores it. Random enemy spawn points and hand-placed gems are Phase 2.
* New chunks start from `scenes/levels/chunk_template.tscn`. `tests/unit/test_chunk_standard.gd` checks every chunk in `scenes/levels/upper_caverns/` against the standard.
* The chunk loader (FP-16) places chunk *n* at the sum of `height_px()` of the chunks above it.
* **Chunk stack (FP-16):** `scripts/levels/chunk_stack.gd` (`class_name ChunkStack`, a `Node2D`) on `World/LevelChunks`. `@export chunks` is the top-to-bottom list of chunk scenes, `@export camera` gets its `limit_bottom` set to the bottom of the stack (`bottom_y()`). It skips an entry that is empty or not a `LevelChunk`, with `push_error()`. **In `game.tscn` (random since VS-01, 13-12-2026):** `Game` has `@export biome` = `resources/biomes/upper_caverns.tres`. In _ready(), before it places the floor, game.gd calls ChunkLoader.populate_stack(), which builds the sequence across 3 sequential zones from the BiomeData pools (`zone_1_chunks`, `zone_2_chunks`, `zone_3_chunks`) without consecutive duplicate chunks, measuring each zone by `zone_height_units` (default 5 units, excluding boundary rooms) and placing special rooms (`big_gem_chunks`, `power_up_chunks`, `shop_chunks`) only at zone boundaries per level_metrics.md 6.7 (VS-15). Every run, including after R, gets a new order starting with `begin_chunk` and ending with `transition_chunk`. `World/LevelChunks` has the script, an empty `chunks` list, and `camera` = `DescentCamera`, whose `limit_bottom` is not set in the scene. The prototype `Headroom` and `Sections` are gone. `tests/unit/test_game.gd` checks that the intro comes first, `end` comes last, runs differ, every entry is an `upper_caverns` chunk, and the camera stops at the bottom of the stack. Which chunks can appear is set in the biome's `.tres`; the content of each chunk lives in its own file. **Bottom of the level (decided 07-12-2026):** the last chunk may be open at the bottom like any other, so `game.gd` places `World/LevelFloor` (a `StaticBody2D` on the `world` layer, one tile thick, as wide as the well) with its top edge at `bottom_y()`. Landing on it wins the run (D-24, VS-02): `game.gd` emits `run_ended(&"biome_cleared")` and disables `World`, so nothing moves behind Run Results. Entering the last chunk is not enough. `test_game.gd` checks the floor's position and width and the win.
* Every chunk is designed and tested by hand, so any combination is beatable.
* One chunk = one file. Level designers can work in parallel without merge conflicts on a single huge level scene.
* Chunks live in `scenes/levels/<biome>/`.
* **Terrain art (VS-30):** chunks are drawn with `grey_box` only. `BiomeData.tileset_atlas` holds the biome's atlas, `ChunkLoader.populate_stack()` passes it to `ChunkStack.tileset_atlas`, and `build()` adds one `TerrainArt` node (`scripts/levels/terrain_art.gd`) per chunk, right after `Terrain`. `Terrain` is hidden but keeps the collision. Tiles are picked from the solid cells of the whole stack, so edges match across two chunks. Everything outside columns 0–13 counts as rock, the first and last rows continue past the ends of the stack, and breakables and spikes count as empty. `ledge` is drawn like `rock`. Without an atlas the grey boxes stay. Tests: `tests/unit/test_terrain_art.gd`.

  **Atlas layout (4 × 5 tiles of 16 × 16 px).** The tile positions are fixed by the code: moving a tile draws the wrong art in game. The column says which sides left and right are open, the row says which sides above and below are open:

  | | Column 0: open left | Column 1: rock on both sides | Column 2: open right | Column 3: open on both sides |
  | :-- | :-- | :-- | :-- | :-- |
  | **Row 0: open above** | Top left corner | Top surface | Top right corner | Pillar top |
  | **Row 1: rock above and below** | Left edge | Inner rock | Right edge | Pillar body |
  | **Row 2: open below** | Bottom left corner | Bottom edge | Bottom right corner | Pillar foot |
  | **Row 3: open above and below** | Thin platform, left end | Thin platform, middle | Thin platform, right end | Single tile |

  **Row 4: inner corner pieces** on a transparent background, drawn over a rock tile when its two neighbours on one diagonal are rock and the diagonal cell is open. Column 0: top left. Column 1: top right. Column 2: bottom left. Column 3: bottom right. One tile can need several pieces.

---

## 8. Data Resources (Proposed)

Custom `Resource` classes, saved as `.tres` files in `resources/`:

```gdscript
class_name WeaponData extends Resource

@export var damage: int = 1               # basic_blaster.tres: 10 (D-19)
@export var fire_rate: float = 8.0         # shots per second
@export var projectile_speed: float = 600.0
@export var projectile_scene: PackedScene
@export var recoil: float = 1000.0         # upward push per shot (D-03)
@export var max_recoil_rise: float = 40.0  # recoil never rises faster than this
@export var max_ammo: int = 8              # refilled on landing or stomp (D-04)
```

| Resource | Contents |
|---|---|
| `WeaponData` | Damage, fire rate, speed, recoil, ammo (GDD 3.3, D-03, D-04). Projectile count and spread are added when a weapon needs them. |
| `UpgradeData` | Category (offensive / projectile / defensive / mobility / utility, GDD 3.9, D-22), and an `apply(run_state)` method. The upgrade list is in GDD 3.9 |
| `BiomeData` | Palette, music, enemy pool, chunk list, and one tileset atlas (`tileset_atlas`) that the code applies when it builds the level (VS-30, section 7). Chunks are still drawn with the `grey_box` tiles, so biomes can share them. Adding a biome means adding a file. |

**Run upgrades (approved 10-12-2026, built in VS-11).**

* **Copies per run.** On `run_started`, `RunState` makes `duplicate()` copies of the player's `WeaponData` and `PlayerTuning`. The player and the weapon use these copies. Upgrades change only the copies, never the `.tres` files, so an upgrade never carries over to the next run or into the editor.
* **Where the bases come from.** `RunState` has no path to the `.tres` files. Before it emits `run_started`, `game.gd` calls `RunState.set_bases(player.tuning, player.weapon_data())` with the resources the player scene already uses, and `RunState.reset()` copies them. The copies are `RunState.player_tuning` and `RunState.weapon`.
* **Handing them down (approved 14-12-2026).** Right after it emits `run_started`, `game.gd` passes the copies to the player and the weapon. They never fetch the copies from `RunState` themselves (call down, signal up). Implemented as `Player.use_run_data(tuning, weapon)`, which gives the weapon its copy through `WeaponMount.set_data()` (this also refills the magazine and announces the ammo).
* **`UpgradeData`** (`scripts/upgrades/upgrade_data.gd`, one `.tres` per upgrade in `resources/upgrades/`): `id: StringName`, `category`, `display_name`, `description` (English, GDD D-25), `icon`, and `apply(run_state)`, which does nothing by default.
* **Stat upgrades** override `apply()` to change the copies (Spring legs, Gem reload, Long streak) or, when no copy fits, a run value in `RunState` itself (Extra choice: `extra_choices`).
* **Behaviour upgrades** are checked where they act: for example the stomp code asks `RunState.has_upgrade(&"blast_stomp")`. Each upgrade hooks into exactly one place, and all of them are listed in one place, `RunState`, instead of global flags.
* **Once per run.** `RunState.add_upgrade(data)` returns false and does nothing if the run already has an upgrade with that `id` (D-20), so a panel can never hand out one twice.
* **Order.** Taking an upgrade calls `RunState.add_upgrade()`, which calls `apply()` and then emits `upgrades_changed`. Nodes that need the new numbers read them from the copies. Nodes in `game.tscn` still never read `RunState` in `_ready()` (2.4).
* **The upgrades built so far (VS-13):**

| id | File | Kind | What it does | Hooks into |
|---|---|---|---|---|
| `blast_stomp` | `blast_stomp.tres` (`UpgradeData`) | behaviour | A stomp hurts other enemies within `StompRules.blast_radius` (24 px) for `blast_damage` (15) through `take_hit()`; the stomped enemy is skipped | `StompBox.apply_stomp()` asks `has_upgrade` |
| `spring_legs` | `spring_legs.tres` (`SpringLegsUpgrade`) | stat | Jumps and stomp bounces 15% higher: `jump_velocity` and `bounce_scale` times sqrt(1.15), because height grows with the square of the speed | the run's `PlayerTuning`; `Player.bounce()` multiplies by `bounce_scale` |
| `gem_reload` | `gem_reload.tres` (`GemReloadUpgrade`) | stat | `WeaponData.gem_reload_ratio` becomes 0.5: every 2 gems refill 1 shot, remainders carry over, a full magazine banks nothing | `WeaponMount` listens to `Events.gem_collected` |
| `jet_brake` | `jet_brake.tres` (`UpgradeData`) | behaviour | See 6.1 | `Player` asks `has_upgrade` |
| `piercing_rounds` | `piercing_rounds.tres` (`PiercingRoundsUpgrade`) | stat | `WeaponData.pierce` goes up by `pierce_count` (1): a bullet passes through one enemy before it is spent. Only enemies (`Hurtbox`, an `Area2D`) can be passed through; breakable blocks and walls are bodies and always stop the bullet | `WeaponMount._spawn_bullet()` copies `pierce` to the bullet; `PlayerBullet._on_hit()` counts it down |
| `chain_break` | `chain_break.tres` (`UpgradeData`) | behaviour | A block that breaks also breaks the blocks touching it (up, down, left, right), one after another every `Breakable.chain_delay` (0.08 s). Every kind of block chains, and each one drops its own gems | `Breakable._on_died()` asks `has_upgrade`; blocks find each other through the group `breakable_blocks` |
| `gem_shot` | `gem_shot.tres` (`GemShotUpgrade`) | stat | `WeaponData.gem_shot_damage` becomes 10: every gem collected fires one extra bullet straight down from the cat (`amount` bullets for a pickup worth more than 1), using no ammo and no recoil. They are normal `PlayerBullet`s, so Piercing rounds applies to them; they never get the Frenzy look | `WeaponMount` listens to `Events.gem_collected` and fires deferred (gems are collected inside a physics callback) |
| `slow_moment` | `slow_moment.tres` (`SlowMomentUpgrade`) | stat | Taking a hit that does not kill slows the world to `world_scale` (0.4) for `duration` (1 s). `apply()` sets `RunState.slow_moment_duration` and `slow_moment_scale`; `reset()` clears them. The cat, her bullets, gems and the camera keep their normal speed | `Player` calls `RunState.start_slow_moment()` on `Health.damaged`; `RunState` counts the time in `_process` (so it waits out pauses and HitStop) and publishes `world_speed`; `PatrolEnemy` multiplies its delta and its animation speed by it |
| `gem_magnet` | `gem_magnet.tres` (`GemMagnetUpgrade`) | stat | The gems' magnet radius is multiplied by `radius_scale` (2.0, a proposal): 48 px becomes 96 px. The number lives in `RunState.gem_magnet_scale` because gems belong to neither the cat nor the weapon; gems on the ground update when the upgrade is taken. Fly speed is unchanged | `Gem._refresh_magnet_radius()` reads `RunState.gem_magnet_scale` in `_ready` and on `RunState.upgrades_changed` |
| `drill_stomp` | `drill_stomp.tres` (`DrillStompUpgrade`) | behaviour | Landing on a breakable block breaks it (`RunState.drill_stomp_damage`, 100, enough for any block). The cat lands normally, then falls through the hole; the block drops its gems like after a shot. Only a landing counts, not walking onto a block from the side | `Player` calls `_drill_stomp()` right after `landed`; it asks `has_upgrade` and calls `Breakable.take_hit()` on the blocks the cat is standing on |
| `member_card` | `member_card.tres` (`MemberCardUpgrade`) | stat | Shop prices are multiplied by `price_scale` (0.9, GDD 3.9 row 12). The number lives in `RunState.shop_price_scale`; `ShopStation.price_at()` reads it | `ShopStation`, `RunState` (5.8) |
| `extra_choice` | `extra_choice.tres` (`ExtraChoiceUpgrade`) | stat | Power-up rooms offer one more upgrade (4 instead of 3). `apply()` adds `extra_slots` (1) to `RunState.extra_choices`, which `reset()` clears; the number lives in RunState because it belongs to neither the player nor the weapon | `PowerUpStation.open_panel()` adds `RunState.extra_choices` to `choice_count` |

  Numbers are in `docs/prototype_parameters.md` 1.8. All of them are in `resources/upgrades/upgrade_pool.tres`. Tests: `test_upgrade_blast_stomp.gd`, `test_upgrade_spring_legs.gd`, `test_upgrade_gem_reload.gd`, `test_upgrade_jet_brake.gd`, `test_upgrade_extra_choice.gd`, `test_upgrade_piercing_rounds.gd`, `test_upgrade_chain_break.gd`, `test_upgrade_gem_shot.gd`, `test_upgrade_slow_moment.gd`, `test_upgrade_gem_magnet.gd`, `test_upgrade_drill_stomp.gd`, `test_upgrade_member_card.gd`, `test_upgrade_files.gd`.
* **Contract tests:** `test_run_state_upgrades.gd` (after a run with a stat upgrade and a new `run_started`, the `.tres` values are unchanged and the new run has fresh copies) and `test_game.gd` (the player and the weapon of a real `game.tscn` use the copies, not the files).

---

## 9. Run Flow and Saving (Proposed)

```
Game._ready() ─► Events.run_started ─► RunState.reset()
Game:  gem collected ─► Events.gem_collected ─► RunState gems += n ─► HUD updates
Death: Events.run_ended("health")
       ─► SaveData gem tally += RunState gems ─► SaveData.save_data()
       ─► RunResults screen ("GAME OVER", GDD 8.2)
Win:   player lands on LevelFloor ─► Events.run_ended("biome_cleared") ─► same steps, "CLEARED!"
```

* Restart (`R`) mid-run is not a death: no `run_ended`, no banking, no results screen (2.4).
* **Implemented (FP-17):** `SaveData.total_gems` and `SaveData.save_path` (only tests change the path; `tests/run_tests.gd` points it at a scratch file). On `run_ended` the `SaveData` autoload adds `RunState.gems` and writes the file in the same call. It connects before any scene node, so `RunResults` reads the new total. A run with no gems writes nothing. A missing file starts at 0. An unreadable file or a non-integer or negative total also starts at 0, with a warning.
* **Changes in VS-14 (done):** `SaveData` and Run Results use `RunState.gems_collected` instead of `RunState.gems` (2.4, GDD D-27). The shop uses the panel with `allow_exit = true` and filled `cost_text` and `enabled` (5.8).
* **File layout:** `[meta] version = 1`, `[progress] total_gems = N` and, since VS-04, `[settings]` with `screen_shake` (bool), `sfx_volume` (0..100) and `fullscreen` (bool). A missing or wrong setting uses its default, so the section needed no new version. Add new data as new sections and bump `SaveData.SAVE_VERSION` when an old file needs migrating.
* Gems are added to `SaveData` and written to disk **before** showing the results screen, so quitting at that moment never loses progress (QA-RESET-01).
* The save file lives in `user://save.cfg` and includes a `version` field so future format changes can migrate old saves.
* Settings (volumes, screen-shake toggle) are a separate section of the same save file.

---

## 10. Future Systems (Proposed)

| System | When | Notes |
|---|---|---|
| `MusicPlayer` | Vertical slice | Crossfades between music states (GDD 9.2). Built as a node that `Game` makes (not an autoload): see 2.5. |
| `DescentCamera` | First playable | **Established (FP-05):** follows the player up and down like Downwell (Lead, 08-12-2026): the centre sits `look_down_offset` (40 px) below the player whatever the fall speed, with position smoothing (speed 8). There is no look-ahead from fall speed, so a shot that cancels the fall does not jerk the view. At max fall speed the smoothing lag puts the player about 208 px below the top edge, and the view below the feet shrinks to about 144 px (H-05 risk, check in playtest). `shake(strength)` shakes through `offset`; `DescentCamera.shake_enabled` (static, set by `GameSettings`, 4.6) turns it off (GDD 8.6). `game.gd` shakes on damage and kills, and freezes the game on damage with `HitStop`. |
| Projectile pooling | Only if profiling shows lag | Do not build early. |
| Windows export preset | First playable | **Established (FP-09):** preset "Windows Desktop" in `export_presets.cfg`, one embedded-pck `.exe` with the S3TC/BPTC texture format ticked (Godot requires one), how-to in README "Building for Windows". Needs export templates for 4.7.2. Icon and version info need `rcedit`, later. |

---

## 11. Open Technical Decisions

### 11.1 Base resolution — TBD

320 × 180 shows only ~11 player-heights vertically. That may be too little to react while falling fast (GDD 5.3, risk "camera reveals hazards too late").

| Option | Pros | Cons |
|---|---|---|
| 320 × 180 | Fast to draw, chunky pixels | Very limited view downward |
| 480 × 270 | 50% more view; exact 4× at 1080p | Letterboxed in a 1280 × 720 window |
| 640 × 360 | Widest view; 3× at 1080p, 2× at 720p | Sprites look smaller, need more detail |

Suggested: **640 × 360 with a narrow playfield (well) in the centre** and the HUD on the sides. **Must be decided before art production starts.**

Prototype decision (25-11-2026): 640 × 360 with a 224 px well centred on screen (world x 0..224, camera x 112, limits −208..432) and `WellFrame` covering the side strips with health and ammo.

### 11.2 Tile and sprite size — TBD

Suggested: 16 × 16 tiles. The cat sprite is around 16 × 16 or 16 × 24. Record the final value in the README for artists.

### 11.3 Fire input: one button (GDD D-14)

The `jump` action does both jobs. On the floor a press jumps. A press made in the air sets `_fire_armed`, so holding the button fires continuously; the press that started a jump never fires until it is released and pressed again. `_jump_cuttable` is set by a jump or stomp bounce, and letting go while still rising multiplies `velocity.y` by `PlayerTuning.jump_cut` once (variable jump height).

With no ammo (`WeaponMount.is_empty()`), the same held button calls `_try_dry_brake()` instead of firing (GDD D-16). It applies a small recoil through `apply_recoil` and emits `dry_braked`, at most once per `PlayerTuning.dry_brake_cooldown`; landing resets `_dry_brake_cooldown_left`, so the first press after the last bullet brakes at once.

---

## 12. Roadmap by Milestone (GDD 12.4)

| Milestone | Architecture work |
|---|---|
| **Mechanics prototype** | Player state machine, one-button jump/fire, variable jump, `HealthComponent`, `Hitbox` / `Hurtbox`, downward shooting with one `WeaponData` |
| **First playable** | `game.tscn`, one enemy, gems and a breakable, HUD, game over and restart, `DescentCamera` |
| **Vertical slice** | Chunk system, `BiomeData`, shop and `UpgradeData`, `Main` with menus, real save file, `MusicPlayer` |
| **Content production** | More chunks, enemies and biomes — mostly new scenes and `.tres` files, little new code |
| **Alpha** | Multi-phase boss, `Jetpack` state and escape sequence, ending |

---

## 13. Change History

| Version | Date | Changes |
|---|---|---|
| v0.1 | 17-11-2026 | Initial draft: project setup and proposed architecture. |
| v0.2 | 27-11-2026 | Kickoff (FP-02, FP-03): chunk standard in 7, global signal table in 2.4. |
| v0.3 | 27-11-2026 | 4.1: runtime containers are found by group (`projectiles`, `pickups`). |
| v0.4 | 28-11-2026 | FP-04a, FP-04: `game.tscn` scene tree and main scene (4), `game.gd` emits `run_started` and `run_ended` (2.4), no-container rule for `WeaponMount` and the `add_container()` / `expect_error()` test helpers (4.1). |
| v0.5 | 29-11-2026 | 2.4: start-of-run order rules for `RunState` readers, restart mid-run abandons the run (also 9). 5.3: pickups also mask `world`. |
| v0.6 | 05-12-2026 | FP-10: 5.4 Gem contract (scene, spawner contract, magnet, pickup). |
| v0.7 | 05-12-2026 | FP-13: `RunState.gems` and `gems_changed`, reset on `run_started`, shown on the debug overlay (2.4). |
| v0.8 | 05-12-2026 | FP-11: `GemDropper` is a Node2D with `@export health`, `gem_scene` and `count` (5.1). |
| v0.9 | 05-12-2026 | FP-12: 5.5 Breakable block (scene, collision, components, placing). |
| v0.10 | 05-12-2026 | FP-14: 4.2 HUD (layout, data sources, wiring, debug overlay toggle). `WellFrame` no longer draws labels. |
| v0.11 | 05-12-2026 | FP-15: 4.3 Run Results (content, trigger, retry signal, wiring). `SaveData.total_gems` added (empty until FP-17). |
| v0.12 | 05-12-2026 | FP-17: `SaveData` loads and saves `user://save.cfg` with a version, banks the run's gems on `run_ended` (9). Test runner uses a scratch save file. |
| v0.13 | 05-12-2026 | FP-16: `ChunkStack` stacks chunks in a fixed order and sets the camera's bottom limit (7). |
| v0.14 | 05-12-2026 | FP-09: Windows export preset (10). |
| v0.15 | 06-12-2026 | Merge step, part 1: HUD and Run Results wired into `game.tscn` (4, 4.2, 4.3). `toggle_debug` is F3 (2.2). |
| v0.16 | 08-12-2026 | FP-05: hit feedback, `Events.enemy_killed` (2.4), F4 `toggle_screen_shake` (2.2), camera only moves down (10), camera recenters on the floor. |
| v0.17 | 08-12-2026 | `DescentCamera` follows the player up and down like Downwell, with a fixed offset and no look-ahead from fall speed (10). |
| v0.18 | 09-12-2026 | Docs synced with the code: `player_health_changed` listeners (2.4), chunk list wording (7). File ownership dropped (production plan 3.7). |
| v0.19 | 10-12-2026 | Vertical slice plan: approved `Events.frenzy_started` / `frenzy_ended` and the `&"biome_cleared"` cause (2.4), `RunState` streak and upgrade API (2.4), run upgrade architecture (8). |
| v0.20 | 13-12-2026 | Chunk exit rule dropped with its tests and `LevelChunk.EXIT_COLUMNS`: where a chunk opens at the bottom is up to the Level Designer (7). Gems held and gems collected are separate counts, streak timer pauses in the choice panel (2.4, 9). |
| v0.21 | 13-12-2026 | VS-03: terrain spikes (5.6) and the optional `Hazards` node (7). VS-02: landing on `LevelFloor` wins the run (2.4, 7, 9), English Run Results with a short input lock (4.3). |
| v0.22 | 14-12-2026 | The game pauses while the choice panel is open (2.4). `game.gd` hands the run's stat copies to the player and the weapon, one tileset atlas per biome (8). |
| v0.23 | 14-12-2026 | FP-32: the player is drawn by `PlayerVisual` instead of a placeholder polygon (6.3). |
| v0.24 | 14-12-2026 | VS-30: `TerrainArt` draws the biome tileset over the grey-box terrain (7), `BiomeData.tileset_atlas` (8). |
| v0.25 | 14-12-2026 | F11 `toggle_fullscreen` (2.2) and the `FullscreenToggle` node in `game.tscn` (4). |
| v0.26 | 15-12-2026 | VS-20, VS-15: zone-based chunk naming (`chunk_z<zone>_<height>_<desc>`), `BiomeData` 3-zone pools and height-measured `ChunkLoader` with boundary special rooms (7). |
| v0.27 | 15-12-2026 | VS-31: optional `Sprite` child of `PatrolEnemy` plays `walk` and faces the walking direction (5.2). |
| v0.28 | 15-12-2026 | VS-10: gem streak and Frenzy in `RunState` (2.4), `StreakTuning`, `WeaponData.frenzy_damage` and Frenzy bullets (6.2). |
| v0.29 | 15-12-2026 | VS-11: run copies of `PlayerTuning` and `WeaponData` in `RunState`, `UpgradeData`, `add_upgrade()` / `has_upgrade()` / `upgrades_changed`; `game.gd` gives the copies to the player (8). |
| v0.30 | 15-12-2026 | VS-12: `ChoicePanel` (4.4), `PowerUpStation` (5.7), `Player.interact_requested` and `can_interact()` (6.1), `Groups.CHOICE_PANEL`, `ChoicePanel` added to `game.tscn` (4). |
| v0.31 | 15-12-2026 | VS-13: Blast stomp, Spring legs, Gem reload and Jet brake with `UpgradePool` (8), `PlayerTuning.bounce_scale` and jet brake numbers, `WeaponData.gem_reload_ratio`, `StompRules.blast_*`. |
| v0.33 | 16-12-2026 | VS-13: Extra choice upgrade; `RunState.extra_choices` (8), `PowerUpStation` offers `choice_count + extra_choices` (5.7). |
| v0.34 | 16-12-2026 | VS-13: Piercing rounds upgrade; `WeaponData.pierce` and `PlayerBullet.pierce` (8). |
| v0.35 | 16-12-2026 | VS-13: Chain break upgrade; `Breakable` joins group `breakable_blocks` and gets `chain_delay`, `chain_break()` (5.5, 8). |
| v0.36 | 16-12-2026 | VS-13: Gem shot upgrade; `WeaponData.gem_shot_damage`, `WeaponMount._fire_gem_shots()` (8). |
| v0.37 | 16-12-2026 | VS-13: Slow moment upgrade; `RunState.world_speed`, `start_slow_moment()`, `Player` hooks `Health.damaged`, `PatrolEnemy` reads `world_speed` (8). |
| v0.40 | 16-12-2026 | Extra upgrade Gem magnet (not in GDD 3.9, proposed); `RunState.gem_magnet_scale`, `Gem` refreshes its radius (8). |
| v0.41 | 16-12-2026 | Extra upgrade Drill stomp (not in GDD 3.9, proposed); `Player._drill_stomp()`, `RunState.drill_stomp_damage` (6.1, 8). |
| v0.32 | 16-12-2026 | 5.5: second kind of breakable block without gems (`breakable_block_plain.tscn`), `GemMark` on the gem block. |
| v0.42 | 17-12-2026 | VS-05: gem streak, streak timer and Frenzy on the HUD (4.2). |
| v0.43 | 17-12-2026 | VS-16: `big_gem.tscn`, the huge gem vein (5.5). |
| v0.44 | 17-12-2026 | Gem blocks are random: `Breakable.random_gems`, `remove_gems()`, `ChunkStack.gem_block_chance` and `rng` (5.5, 7). |
| v0.45 | 17-12-2026 | VS-14: the shop. `ShopStation`, `ShopItemData`, `ShopStock`, `RunState.gems_collected` and `spend_gems()`, `HealthComponent.heal()` and `raise_max()` (2.4, 4.4, 5.8). |

### 5.8 Shop (VS-14, GDD 3.8, D-20, D-26, D-27)

`scenes/rooms/shop_station.tscn`, script `scripts/rooms/shop_station.gd` (`class_name ShopStation`, an `Area2D` like `PowerUpStation`). Level Designer places it at the `Shop` marker of `shop_1.tscn` (VS-23). It is not placed in any chunk yet.

* **Data:** `ShopItemData` (`scripts/shop/shop_item_data.gd`, one `.tres` per item in `resources/shop/`): `price_units`, `heal`, `max_health`, `max_ammo`, `is_basic_heal`. `ShopStock` (`resources/shop/shop_stock.tres`): the list of items, `gems_per_unit` (60) and `round_to` (10). Four items from GDD 3.8: Small Fish (1x, heal 1), Cat Bowl (1.7x, heal 2), Extra Magazine (1x, +1 max ammo), Onigiri (3x, +1 max health and heal 1). The GDD calls them Repair Kit, Large Repair Kit, Extra Magazine and Armour Plate; only `display_name` was renamed, so the file names and ids (`repair_kit`, `large_repair_kit`, `extra_magazine`, `armour_plate`) stay. Prices: 60 / 100 / 60 / 180 gems.
* **Offer:** `ShopStation.pick_offer()` picks `choice_count` (3) different items. Slot 1 is a random cheap item (1x or less); if the cat has 1 health or less it is the Small Fish (`is_basic_heal`). The offer is rolled the first time the shop opens and kept, so leaving and returning does not reroll it.
* **Buying:** the panel opens with `allow_exit = true`. A slot is disabled if the cat holds fewer gems than the price, or if a plain heal would do nothing at full health. Only the first case sets `ChoiceEntry.too_expensive`, so only that price is red. `buy(index)` spends through `RunState.spend_gems()`, then calls `HealthComponent.heal()` / `raise_max()` or `RunState.add_max_ammo()`. The panel closes after each purchase and the button opens it again; a bought slot shows "Sold out" and the shop is spent when all are sold.
* **Biome prices:** `price_scale` (default 1.0) multiplies every price. The shop of a later biome sets it above 1 (value not decided).
* **Member card (GDD 3.9 row 12):** `MemberCardUpgrade` sets `RunState.shop_price_scale` to 0.9; `price_at()` multiplies it with the biome `price_scale` and rounds as before (60 becomes 50, 100 becomes 90, 180 becomes 160). Test: `test_upgrade_member_card.gd`.
* **Art (VS-31b):** the child `Sprite` is a `Sprite2D` showing `assets/sprites/rooms/shop_keeper.png` (24×30 px, one frame): an old cat in a purple hooded cloak with glasses and a cane, drawn by the Lead with colours outside the biome palette. Its bottom sits 8 px below the node, where the old 16×16 box ended, so a shop at a `Shop` marker stands on the same floor. No text prompt, like the power-up station. A spent shop tints her with `spent_color`. No shop sign (Lead, 18-12-2026).
* **Tests:** `tests/unit/test_shop.gd`.

### 5.9 Character classes (proposal, not in the GDD yet)

Four classes, each one a `CharacterClass` resource (`scripts/classes/character_class.gd`, files in `resources/classes/`): `max_health`, `damage_scale`, `kill_heal_chance` and `kill_heal_amount`, `gem_drop_scale`, `room_chance_scale`. Names and numbers are proposals for the Lead; there is no class screen yet.

| Class | Health | Damage | Other |
| :-- | :-- | :-- | :-- |
| `balanced` | 3 | 10 (Frenzy 15) | none |
| `sturdy` | 5 | 5 (Frenzy 8) | none |
| `lucky` | 2 | normal | a kill gives back 1 health with a 10% chance |
| `prospector` | 3 | normal | 1.5x gems from every dropper; power-up rooms and shops half as likely |

* **Choice:** `RunState.selected_class` (never null, default `balanced`). It is not run data, so `reset()` keeps it and a restart plays the same class, and `game.gd` may read it in `_ready()` (the level needs it before `run_started`). Until a class screen exists it is set from code.
* **At the start of a run:** `RunState.reset()` copies the class's numbers (`max_health`, `gem_drop_scale`, `kill_heal_chance`, `kill_heal_amount`) and scales `damage` and `frenzy_damage` of the run's weapon copy, so no `.tres` changes. `game.gd` then calls `HealthComponent.start_run(RunState.max_health)`.
* **Heal on a kill:** `game.gd` calls `RunState.roll_kill_heal()` on `Events.enemy_killed` and heals the cat through `HealthComponent.heal()`. Only enemies count, not blocks.
* **Gems:** `GemDropper.drop_count()` is `count` times `RunState.gem_drop_scale`, rounded. It also scales big gem veins (30 become 45) and blocks. `RunState.gems_collected` and the streak count the extra gems like any other.
* **Rooms:** `ChunkLoader.build_sequence()` and `populate_stack()` take `room_chance_scale` and multiply the chance of the power-up rooms and the shop (the second power-up room too). Big gem rooms are not scaled. At 0.5 about half of the levels have no shop.
* **Not in this task:** the class screen, saving the choice, art, and gem shot damage (it does not follow `damage_scale`).
* **Tests:** `tests/unit/test_character_classes.gd`, `start_run` in `test_health_component.gd`.
| v0.46 | 17-12-2026 | Removed the extra upgrades Heavy rounds and Big magazine: GDD 3.9 forbids upgrades that add damage or max ammo (D-19, D-20), shops sell max ammo. |
| v0.47 | 17-12-2026 | Upgrade Member card (GDD 3.9 row 12): `RunState.shop_price_scale`, `ShopStation.price_at()` (5.8). |
| v0.48 | 17-12-2026 | VS-31b: art of the huge gem vein, `GemVeinSprite` (5.5). |
| v0.49 | 18-12-2026 | VS-31b: art of the power-up station, a gem in a bubble that pops when taken; the "JUMP" prompt is gone (5.7). |
| v0.50 | 18-12-2026 | VS-31b: art of the shop, the shop keeper sprite; the "JUMP" prompt is gone (5.8). |
| v0.51 | 19-12-2026 | VS-34: pixel fonts and the project-wide UI theme (4.5). The choice panel marks the selected slot with a border (4.4). |
| v0.52 | 19-12-2026 | VS-04: title screen, pause menu and settings (4.6, 9). `main.tscn`, `FullscreenToggle`, F4 and F11 are gone; R works only in the sandbox scenes (2.2, 2.4, 4). The debug overlay starts hidden (4.2). |
| v0.53 | 19-12-2026 | VS-32: HUD widgets with sprites, the streak meter inside the well (4.2), Run Results sequence (4.3), choice band and `ChoiceEntry.too_expensive` (4.4, 5.8), `CursorButton` replaces `SelectedPanel` (4.5). |
| v0.54 | 24-12-2026 | Character classes (proposal): `CharacterClass`, `RunState.selected_class`, `HealthComponent.start_run()`, `GemDropper.drop_count()`, `room_chance_scale` of `ChunkLoader` (5.9). |
| v0.55 | 24-12-2026 | First sound effect: `WeaponData.shot_sound`, `WeaponMount` plays it on the `SFX` bus (2.5). |
| v0.56 | 24-12-2026 | Stomp sound: `StompRules.sound`, `Player.play_sfx()` (2.5). |
| v0.57 | 24-12-2026 | Defeat sound: `Game.enemy_defeat_sound`, `defeat_pitch_range` (2.5). |
| v0.58 | 24-12-2026 | Block sounds: `Breakable.hit_sound`, `break_sound`, `gem_break_sound`, `OneShotSfx` (2.5). |
| v0.59 | 24-12-2026 | Gem pickup sound: `GemTuning.collect_sound` and its pitch and interval, `OneShotSfx` base pitch (2.5). |
| v0.60 | 24-12-2026 | Hurt sound: `Player.hurt_sound` (2.5). |
| v0.64 | 25-12-2026 | Menu sounds: selection move, shop purchase, upgrade taken; `OneShotSfx` runs while paused (2.5). |
| v0.65 | 25-12-2026 | The upgrade chosen during the fall between zones plays the upgrade sound (`ZoneTransition.take_sound`, 2.5). |
| v0.61 | 24-12-2026 | `MusicPlayer`: music for the mouth of the well, the descent and game over (2.5, 6). |
| v0.66 | 25-12-2026 | `MusicPlayer.State.BIOME_CLEAR`: a jingle when the last zone is cleared, instead of fading the music out (2.5). |
| v0.56 | 24-12-2026 | VS-35, VS-08: the `effects` container and its no-error exception (4.1); `Hurtbox.bullet_proof`, the turtle is bullet-proof (5.1, 5.2); 5.9 Effects (flash, smoke, debris, bullet impact, shell spark, gem pickup, the turtle's shell). |
| v0.57 | 24-12-2026 | Gem magnet waits `magnet_delay` and speeds up from `magnet_start_speed` (5.4). |
| v0.62 | 25-12-2026 | D-35: Frenzy bullet size (`WeaponData.frenzy_bullet_scale`, `PlayerBullet.size_scale`, 6.2), `RunState.hold_timers()` between zones (2.4). |
| v0.63 | 25-12-2026 | `ChunkStack.is_reward_room()`: a big gem room is found by any marker named `BigGem*`, so `big_gem_1` (two veins) keeps all its blocks (5.1). |

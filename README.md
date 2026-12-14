# Nine Feet Downward

Welcome to the **Nine Feet Downward** development repository! This project is a 2D pixel platformer built with **Godot 4** and edited using **Visual Studio Code**.

Follow this setup guide to get your local environment properly configured for coding, art, and audio collaboration.

## 📚 Documentation

| Document | What it covers |
|---|---|
| [Game Design Document](docs/Nine_Feet_Downward_GDD_v1.0.md) | **What** the game is: rules, enemies, biomes, UI, scope. v1.3 includes the decision log (D-xx, 15.4) and open questions (Q-xx, 15.1) |
| [Technical Design Document](docs/technical_design.md) | **How** it is built: settings, architecture, components, roadmap, open technical decisions |
| [Production Plan](docs/production_plan.md) | **Who does what, when**: roles, phases after the prototype, First Playable task list (FP-xx), the rule for editing files |
| [Code Workflow](docs/code_workflow.md) | **How to code a task**: branch, test, PR flow, commit format, GDScript and architecture conventions, review checklist |
| [Prototype Parameters](docs/prototype_parameters.md) | Every tuning value of the mechanics prototype, derived numbers (jump height, safe drop heights), level dimensions, tuning log |
| [Level Metrics](docs/level_metrics.md) | Numbers for building levels and drawing sprites (jump reach, fall speed, camera view), and the chunk standard every level chunk follows |

Read the GDD first, then the TDD before writing code.

---

## 📋 Prerequisites

Before starting, make sure you have the following installed on your machine:

1. **Godot Engine 4.7.2 — standard version** (Download from [godotengine.org](https://godotengine.org/download/archive/))
   * Everyone must use **exactly 4.7.2**. Opening the project with a different version can silently rewrite scene files and create merge conflicts for the whole team.
   * Use the **standard** build, **not** the `.NET`/`mono` build — we only use GDScript.
2. **Visual Studio Code** (Download from [code.visualstudio.com](https://code.visualstudio.com/))
3. **Git** & **Git LFS** (Download from [git-scm.com](https://git-scm.com/) and [git-lfs.github.com](https://git-lfs.github.com/))
   * Linux: `sudo apt install git-lfs`
4. **VS Code Extensions**:
   * [Godot Tools](https://marketplace.visualstudio.com/items?itemName=geequlim.godot-tools) (by *geequlim*)
   * VS Code will suggest it automatically when you open the project (see the **Recommended** section in the Extensions tab), or run: `code --install-extension geequlim.godot-tools`

---

## 🚀 Quick Setup Guide

### 1. Clone the Repository & Initialize Git LFS

Open your terminal or command prompt and run:

```bash
# Clone the repository
git clone https://github.com/nmdat23/NINE-FEET-DOWNWARD.git
cd NINE-FEET-DOWNWARD

# Initialize Git LFS (CRITICAL for art & audio assets)
git lfs install
git lfs pull
```

> ⚠️ **IMPORTANT:** Always ensure `git lfs install` is executed. If skipped, game assets (`.png`, `.wav`, `.ogg`) will load as plain text pointers instead of actual game files.

---

### 2. Configure VS Code (Local Godot Path)

To enable GDScript syntax highlighting, code completion, and debugging inside VS Code, you must tell VS Code where your local Godot executable lives.

1. Open **VS Code**.
2. Press `Ctrl + ,` (or `Cmd + ,` on macOS) to open **Settings**.
3. At the top left of the Settings tab, select the **User** tab (not Workspace).
4. Search for `godotTools.editorPath.godot4`.
5. Enter the full path to your Godot executable:
   * **Windows Example:** `C:\Users\<YourName>\Desktop\Godot_v4.x-stable_win64.exe`
   * **macOS Example:** `/Applications/Godot.app/Contents/MacOS/Godot`
   * **Linux Example:** `/usr/bin/godot`

---

### 3. Configure Godot (External Editor)

To make Godot open files directly in VS Code when you double-click a script:

1. Open **Godot Engine** and open the `NINE-FEET-DOWNWARD` project.
2. In the top menu, go to **Editor > Editor Settings**.
3. In the left panel, scroll down to **Text Editor > External**.
4. Set the following settings:
   * **Use External Editor:** `ON` (Checked)
   * **Exec Path:** Path to your local VS Code executable:
     * **Windows:** `C:\Users\<YourName>\AppData\Local\Programs\Microsoft VS Code\Code.exe`
     * **macOS:** `/Applications/Visual Studio Code.app/Contents/MacOS/Electron`
     * **Linux:** `/usr/bin/code`
   * **Exec Flags:** `{project} --goto {file}:{line}:{col}`
5. Click **Close**.

---

### 4. Verify Everything Works

1. Open the project in the **Godot editor** and keep it open.
   * The top-right corner of the editor must show **Compatibility**.
2. Open the project folder in **VS Code**. The status bar should show that Godot Tools is connected.
   * Code completion and error checking in VS Code **only work while the Godot editor is open** — VS Code asks Godot about your code through port `6005`.
3. Press **F5** in VS Code (or in Godot). `game.tscn` opens: the well built from the Upper Caverns chunks, starting with the intro. Use **A/D** or the **arrow keys** to move, **Space** or **Shift** to jump on the ground (in the air, press and hold to shoot downward; with no ammo it gives a small brake), **R** to restart, **F3** to show or hide the debug overlay and **F4** to turn screen shake on or off. Landing is always safe; stomp enemies to bounce and refill ammo.

---

## ⚙️ Project Settings (Do Not Change Without Asking the Team)

These are already configured in `project.godot`. Changing them affects everyone's work, so discuss in the group first.

| Setting | Value | Why |
|---|---|---|
| Renderer | **Compatibility** (OpenGL) | Lightweight, runs on weak laptops, can export to Web. Effects/shaders may look different on other renderers. |
| Base resolution | **640 × 360** *(prototype value — [TDD 11.1](docs/technical_design.md#111-base-resolution--tbd))* | The game is drawn at this size, then scaled up. |
| Window size | 1280 × 720 (2×) | Default window size when running. |
| Stretch | `viewport` + `integer` scale | Pixels always stay square and crisp — no blurry or uneven pixels. |
| Texture filter | **Nearest** | Pixel art stays sharp. No need to change the filter on each texture. |
| Pixel snap | On | Prevents sprites from jittering between pixels when moving. |
| Main scene | `scenes/game/game.tscn` | Scene that runs when pressing F5. `test_level.tscn` is a sandbox (open it and press F6). |

### Input actions

Always use these action names in code (`Input.is_action_pressed("jump")`), never raw keys or `ui_*` actions.

| Action | Keyboard / Mouse | Gamepad |
|---|---|---|
| `move_left` | A, ← | D-pad left, left stick |
| `move_right` | D, → | D-pad right, left stick |
| `jump` | Space, Shift (physical key) | A |
| `pause` | Esc | Start |
| `restart` | R *(prototype only)* | — |
| `toggle_debug` | F3 *(shows or hides the debug overlay)* | — |
| `toggle_screen_shake` | F4 *(turns screen shake on or off)* | — |
| `toggle_fullscreen` | F11 *(switches between a window and full screen)* | — |

### Physics layers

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

### Autoloads (global singletons)

| Name | Purpose |
|---|---|
| `Events` | Global signal bus, e.g. `Events.gem_collected.emit(1)` |
| `RunState` | Data of the **current run** only — cleared on death (GDD 3.6) |
| `SaveData` | **Persistent** data saved to disk: gem tally, unlocks, settings (GDD 3.11) |

Never store persistent data in `RunState` or run data in `SaveData`.

### Audio buses

`Master` → `Music`, `SFX`. Set the `bus` property of every `AudioStreamPlayer` to `Music` or `SFX` so volume settings work.

---

## 🎨 Art Guidelines

* Draw everything at **1× size** (native pixel size). Do **not** upscale sprites before exporting — Godot scales the whole game for us.
* The whole screen is **640 × 360 pixels** (prototype value). Tiles are **16 × 16 px**. As a reference, the placeholder player is **10 × 16 px**.
* ⚠️ The base resolution and tile size are **not final yet** ([TDD 11.1–11.2](docs/technical_design.md#11-open-technical-decisions)). Wait for the team decision before producing final sprites; concept sketches are fine.
* Export as `.png`. Source files (`.aseprite`, `.psd`) can also be committed.
* All image, audio and font files go through **Git LFS** automatically — just make sure you ran `git lfs install` once.

---

## 💻 Coding Guidelines

* **Indent GDScript with tabs**, not spaces (Godot's standard). The VS Code workspace settings already enforce this for `.gd` files.
* **Use static types**: `var speed: float = 100.0`, `func jump() -> void:`. The project shows a warning for untyped declarations.
* Use `_physics_process(delta)` for movement and collisions, `_process(delta)` for visuals/UI.
* **Call down, signal up:** a node may call methods on its children, but never reaches up or sideways (no `get_node("../../HUD")`). Emit a signal instead, or use `Events` for game-wide events.
* **Build enemies from components** (`HealthComponent`, `Hitbox`, `Hurtbox`, `StompBox`…) instead of deep inheritance. See [TDD section 5](docs/technical_design.md#5-combat-components-proposed).
* **Tunable numbers go in Resources** (`resources/*.tres`) or `@export` variables, not hard-coded in scripts.
* Node names in scenes use `PascalCase` (e.g. `Player`, `CollisionShape2D`); files and folders use `snake_case`.
* **Commit `.uid` files** (e.g. `player.gd.uid`) together with their scripts — Godot uses them to keep references between files. They are hidden in VS Code's Explorer, but `git add` still picks them up.
* Never commit the `.godot/` folder (already in `.gitignore`).

---

## 🧪 Running Tests

Game logic is checked by small headless tests in `tests/unit/` (plain GDScript, no add-on). From the project folder:

```bash
godot --headless --path . --import
godot --headless --path . res://tests/run_tests.tscn
```

Replace `godot` with the path to your Godot 4.7.2 executable. The first line refreshes the class list (needed after adding a new `class_name`). The second prints `PASS`/`FAIL` per test and `N/M passed`; its exit code is 1 if any test failed.

To add tests, create `tests/unit/test_<thing>.gd` that `extends TestCase`, write methods named `test_...` and call `check(condition, message)` or `check_eq(actual, expected)`. Each test runs on a fresh node inside the scene tree and may `await get_tree().physics_frame`.

---

## 📦 Building for Windows

The export preset **Windows Desktop** lives in `export_presets.cfg` (committed). It makes one file, `build/windows/NineFeetDownward.exe`, with the game data inside, so you can send that single file to a tester. Tests and `docs/` are left out. The `build/` output is not committed (`*.exe` is in `.gitignore`).

1. **Once per machine:** in the Godot editor open *Editor → Manage Export Templates* and download the templates for **4.7.2**. The templates must match the editor version exactly.
2. Build from the project folder:

```bash
mkdir build/windows                                       # first time only
godot --headless --path . --import
godot --headless --path . --export-release "Windows Desktop"
```

   Or in the editor: *Project → Export → Windows Desktop → Export Project*, with "Export With Debug" off.
3. Run the `.exe` by double-clicking it. The save file goes to `%APPDATA%\Godot\app_userdata\NINE FEET DOWNWARD\save.cfg`.

Notes:

* The `.exe` is not signed, so Windows SmartScreen may warn on another machine ("More info → Run anyway").
* The exe has the default icon and no version info yet. Setting them needs `rcedit` and an `.ico`, which is later work.
* The preset ticks the S3TC/BPTC texture format, because Godot refuses to export with none ticked. If the export then says that format needs *Import S3TC BPTC* in the project settings, that is a `project.godot` change (*Project Settings → Rendering → Textures → VRAM Compression*): ask the Lead, do not commit it yourself.
* Before handing a build to testers, run it on a machine without Godot installed (production plan 3.6).

## 📂 Project Structure

```text
res://
├── assets/                  <-- Raw art & audio (tracked by Git LFS)
│   ├── sprites/             <-- player/ enemies/ biomes/ ui/ fx/
│   ├── audio/               <-- music/ sfx/
│   └── fonts/
├── scenes/                  <-- Godot scenes (.tscn)
│   ├── game/                <-- game.tscn (main scene)
│   ├── player/              <-- player.tscn
│   ├── enemies/             <-- patrol_enemy.tscn, spiked_enemy.tscn
│   ├── bosses/
│   ├── projectiles/         <-- player_bullet.tscn
│   ├── pickups/             <-- gem.tscn
│   ├── breakables/          <-- breakable_block.tscn
│   ├── camera/              <-- descent_camera.tscn
│   ├── ui/                  <-- HUD, Run Results, well frame, debug overlay
│   └── levels/              <-- test_level.tscn (sandbox), chunk_template.tscn, test_chunk_gen.tscn
│       └── upper_caverns/ occupied_depth/ core/ nest/   <-- one folder per biome, one chunk per file
├── scripts/                 <-- GDScript files (.gd), same folders as scenes/, plus:
│   ├── autoloads/           <-- Events, RunState, SaveData (see below)
│   ├── components/          <-- Reusable nodes: health, hitbox, hurtbox, stomp box, spike top, gem dropper
│   ├── game/                <-- game.gd, groups.gd, hit_stop.gd
│   ├── levels/              <-- level_chunk.gd, chunk_stack.gd, chunk_loader.gd, biome_data.gd
│   └── weapons/             <-- weapon_mount.gd, weapon_data.gd
├── resources/               <-- Data files (.tres): player/, weapons/, enemies/, pickups/, biomes/, tilesets/, upgrades/
├── tests/                   <-- Test runner (run_tests.tscn, test_case.gd) and unit/ tests
├── docs/                    <-- GDD and Technical Design Document
├── .vscode/                 <-- Shared VS Code settings, F5 launch config, recommended extensions
├── default_bus_layout.tres  <-- Audio buses: Master, Music, SFX
└── project.godot            <-- Main project configuration
```

---

## 🛠️ Collaboration Guidelines & Workflow

* **Always Pull Before Working:** Run `git pull` before starting a work session to avoid merge conflicts with team members.
* **Branches and Pull Requests:** follow the three levels in [Code Workflow 1.2](docs/code_workflow.md): docs-only changes by the Lead go straight to `main`; small fixes outside a task are batched on one `chore/<topic>` branch with one PR; each FP task gets its own `feature/fp-<number>-<short-name>` branch and PR. Only the Lead merges.
* **Anyone may edit any file** through a PR with the whole test suite passing ([Production Plan 3.7](docs/production_plan.md)).
* **One Person Edits a Scene at a Time:** Godot `.tscn` files are text-based scene graphs. If two people modify the same scene at the same time, resolving git merge conflicts can be difficult. Tell the team before editing a scene, and keep scenes small and modular.
* **Naming Conventions:** Use lowercase `snake_case` for all folder and file names (e.g., `player_movement.gd`, `coin_pickup.wav`).

# CLAUDE.md

Guidance for Claude Code in this repository, for every team member's Claude. This file points to the docs instead of repeating them. The docs in `docs/` are the source of truth: if this file and a doc disagree, follow the doc and tell the Lead.

Project: **Nine Feet Downward**, a 2D platformer about falling down a well. Godot **4.7.2** (standard build, GDScript only). Team docs are written in Vietnamese, except the TDD, which is in English.

## 1. Read before coding

| What you need | Where |
| :-- | :-- |
| Your area and its backlog (VS-xx), who decides what, the rule for editing files | `docs/production_plan.md` sections 4.2, 4.3, 5 |
| Task workflow, GDScript conventions, architecture rules, how to write tests, review checklist | `docs/code_workflow.md` (read all of it, especially sections 4 and 6) |
| Architecture: scene tree, containers, components, collision, signals | `docs/technical_design.md` (TDD), especially 2.4, 4, 4.1, 5.3, 7 |
| Level-building numbers and the chunk standard | `docs/level_metrics.md` |
| Current tuning values | `docs/prototype_parameters.md` |
| Game rules and design decisions (D-xx) | `docs/Nine_Feet_Downward_GDD_v1.0.md` |

Read the FP-xx task and every GDD/TDD section it refers to **before** writing the first line of code.

## 2. Hard rules

- **Branches and PRs follow the three levels in `code_workflow.md` 1.2.** Never merge a PR: the Lead reviews and merges.
  - **A, docs only** (no `.gd`, `.tscn`, `.tres`, `.cfg` or `project.godot`): the Lead commits straight to `main`. For anyone else, fold it into their next PR.
  - **B, small work outside an FP task** (small fix, cleanup, tuning value, code comment) that changes no contract between roles and adds no signal, input action, physics layer or autoload: batch it on one `chore/<topic>` branch with one PR, one commit per item.
  - **C, an FP-xx task or anything that touches a contract between roles:** one branch per task (`feature/fp-<number>-<short-name>` or `fix/...`), one PR per branch.
  - When unsure, pick the higher level. Apart from level A, never commit directly to `main`.
- **Anyone may edit any file** (`production_plan.md` 5). Judge a change by whether the feature is sound and complete, not by who wrote the file.
- **Never edit `project.godot` yourself** (input actions, physics layers, autoloads, display settings) and **never add signals to `Events` yourself**. Both need the Lead's approval.
- **One person edits a `.tscn` at a time.** Before editing a scene, tell your user to let the team know, because merge conflicts in `.tscn` files are very hard to resolve.
- **Architecture** (reasons in `code_workflow.md` section 4):
  - Call down, signal up. No `get_node("../..")`.
  - Every death goes through `HealthComponent` (`take_damage()` or `kill()`). Never `queue_free()` to kill.
  - Nodes spawned during play (bullets, gems) go into a container found by group through `Groups.*` (TDD 4.1). Never use `get_tree().current_scene`.
  - Tunable values live in a `.tres` Resource or an `@export`, never hard-coded.
  - Collision layers and masks follow the table in TDD 5.3.
- **GDScript:**
  - Indent with tabs and type every declaration.
  - Put a `##` doc comment at the top of each script and on each public function.
  - Write code comments in English.
  - Commit each `.uid` file with its script or scene. Never commit `.godot/`.
- **Commits:**
  - Use `type(scope): description` in English (`code_workflow.md` 2.1).
  - Stage files one by one. Never use `git add -A`.
- **Do not build ahead** of what the task needs (TDD 3.5).

## 3. Missing decision: who decides

Since 16-12-2026 each role owns an area and makes the design decisions inside it (`production_plan.md` 4.2). Find out which area the task belongs to and whether your user owns it.

**Design decision inside your user's own area** (Level Designer: enemies, chunks; Systems Programmer: upgrades, shop, prices; anyone: tuning values of their own feature): do not ask the Lead. Lay out the options with one recommendation, let your user choose, then record the choice in the GDD (the section concerned and a new D-xx line in the decision log) in the same PR. A value the docs already state may change only through such a recorded decision by the area's owner. When the idea comes from Downwell or another game, take the mechanic, not its names, art or exact numbers (GDD 15.2). The PR does not need to say where the idea came from.

**A design decision in another role's area:** stop and let your user agree it with that area's owner.

**Stop, do not guess, and let your user ask the Lead** for technical contracts and conflicts:

- A new signal, input action, physics layer or autoload.
- A node name, group name, signal name or path that another system will rely on, but the docs do not state yet.
- Docs that contradict each other, or contradict the code.

Once a decision is made, record it in the docs (GDD, TDD or `production_plan.md`) in the same PR, not only in the conversation.

## 4. Tests

```bash
godot --headless --path . --import                       # after adding a new class_name
godot --headless --path . res://tests/run_tests.tscn     # run the whole suite
```

Replace `godot` with the path to your Godot 4.7.2 executable (README, "Running Tests"). The runner prints `PASS`/`FAIL` per test and `N/M passed`. An engine error logged while a test runs also fails that test.

- For logic, write the test first, run it and watch it fail, then write the code (`code_workflow.md` 1.3 and 5).
- **The whole suite must pass** before opening a PR, not only your own tests.
- **Contracts between roles get tests.** When you build something another role relies on (a signal, a node name, a group, a container, a Resource field, the chunk standard), add a test that fails if the contract breaks. Example: `tests/unit/test_chunk_standard.gd`.
- **Never edit a contract test to make your code pass.** If it fails, your code is breaking the contract: fix the code, or stop and ask the Lead.

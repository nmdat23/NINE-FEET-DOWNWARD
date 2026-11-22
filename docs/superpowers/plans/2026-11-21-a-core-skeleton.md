# Khung sườn vai A — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Dựng vòng lặp thô chạy được từ đầu đến cuối — chạy, nhảy, rơi có tốc độ tối đa, bắn xuống có recoil và ammo, đọc vận tốc lúc tiếp đất, restart — có sẵn điểm nối cho B và C.

**Architecture:** Một script `player.gd` (CharacterBody2D) duy nhất ghi `velocity`, có node con `WeaponMount` lo bắn và ammo, giao tiếp theo kiểu "call down, signal up" (TDD 3). Thông số nằm trong hai Resource `PlayerTuning` và `WeaponData`. Camera và debug overlay là scene riêng, gắn vào phòng test.

**Tech Stack:** Godot 4.7.2 (standard), GDScript có static typing, renderer Compatibility.

**Spec:** `docs/superpowers/specs/2026-11-21-a-core-skeleton-design.md`

## Global Constraints

- Base resolution **640×360**, cửa sổ 1280×720 (2×), stretch `viewport` + `integer`.
- GDScript **static typing** ở mọi khai báo (project bật cảnh báo `untyped_declaration`). Thụt lề bằng **tab**. Dòng kết thúc LF, có newline cuối file.
- Code chỉ dùng **tên action** (`move_left`, `move_right`, `jump`, `fire`, `restart`), không dùng mã phím trực tiếp, không dùng `ui_*`.
- Tên file và thư mục **snake_case**. Comment trong code viết **tiếng Anh** như code hiện có.
- Physics layers theo project: 1 `world`, 2 `player`, 3 `enemy`, 4 `player_projectile`, 8 `breakable`. Giá trị bitmask: `world`=1, `player`=2, `enemy`=4, `player_projectile`=8, `breakable`=128.
- **Commit cả file `.uid`** đi kèm mỗi script mới (Godot tạo khi mở editor). Không commit `.godot/`.
- `project.godot` có thể đang chứa thay đổi local không thuộc task (công cụ cá nhân trên máy của A). **Chỉ commit phần thay đổi của task**, theo cách ở Task 1. Không nhắc tên công cụ đó trong bất kỳ file nào được commit.
- Kiểm tra bằng **checklist thủ công** trong Godot editor (F5) và bảng **Debugger → Remote** để xem property lúc đang chạy. Không thêm test framework.
- Commit message kết thúc bằng dòng: `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`
- Làm trên nhánh `feature/a-core-skeleton`.

## File Structure

| File | Trách nhiệm | Task |
| :-- | :-- | :-- |
| `project.godot` | Resolution 640×360, action `restart` | 1 |
| `scripts/player/player_tuning.gd` | Resource thông số movement | 2 |
| `resources/player/player_tuning.tres` | Giá trị movement mặc định | 2 |
| `scripts/player/player.gd` | Di chuyển, trọng lực, tiếp đất, API công khai | 2, 3 |
| `scenes/player/player.tscn` | Cây node của player | 2, 3 |
| `scripts/weapons/weapon_data.gd` | Resource thông số vũ khí | 3 |
| `resources/weapons/basic_blaster.tres` | Vũ khí mặc định | 3 |
| `scripts/projectiles/player_bullet.gd` + `scenes/projectiles/player_bullet.tscn` | Đạn đi xuống | 3 |
| `scripts/weapons/weapon_mount.gd` | Bắn, ammo, cooldown | 3 |
| `scripts/camera/descent_camera.gd` + `scenes/camera/descent_camera.tscn` | Camera bám trục dọc | 4 |
| `scripts/ui/debug_overlay.gd` + `scenes/ui/debug_overlay.tscn` | Hiện vy, ammo, tiếp đất | 4 |
| `scripts/levels/test_level.gd` + `scenes/levels/test_level.tscn` | Phòng test giếng dọc, restart | 4 |
| `README.md`, `docs/technical_design.md`, `docs/Prototype_Team_Plan.md`, `docs/skeleton_notes.md` | Tài liệu | 5 |

Ghi chú: spec liệt kê "Tiếp đất (A-06)" là một commit riêng. Plan gộp A-06 vào Task 2 vì chỉ có vài dòng và cần kiểm tra cùng lúc với trọng lực. Phần nạp ammo khi đáp đất nằm ở Task 3.

---

### Task 1: Cấu hình project (A-00)

**Files:**
- Modify: `project.godot` (mục `[display]` và `[input]`)

**Interfaces:**
- Produces: action `restart` (phím R), viewport 640×360. Task 4 dùng `restart`.

- [ ] **Step 1: Viết script áp thay đổi**

Tạo script ở thư mục tạm (không commit), ví dụ `$SCRATCH/apply_a00.py`, với `$SCRATCH` là thư mục scratch của bạn:

```python
import sys

RESTART_BLOCK = (
    'restart={\n'
    '"deadzone": 0.2,\n'
    '"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"",'
    '"device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,'
    '"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":82,"key_label":0,'
    '"unicode":0,"location":0,"echo":false,"script":null)\n'
    ']\n'
    '}\n'
)

path = sys.argv[1]
text = open(path, encoding="utf-8").read()
text = text.replace("window/size/viewport_width=320", "window/size/viewport_width=640")
text = text.replace("window/size/viewport_height=180", "window/size/viewport_height=360")
if "\nrestart={" not in text:
    text = text.replace("}\n\n[layer_names]", "}\n" + RESTART_BLOCK + "\n[layer_names]", 1)
open(path, "w", encoding="utf-8", newline="\n").write(text)
```

- [ ] **Step 2: Áp vào file đang làm việc và kiểm tra**

```bash
python3 "$SCRATCH/apply_a00.py" project.godot
grep -n "viewport_width\|viewport_height\|^restart=" project.godot
```

Expected:
```
window/size/viewport_width=640
window/size/viewport_height=360
restart={
```

- [ ] **Step 3: Kiểm tra trong editor**

Mở project trong Godot editor → Project → Project Settings:
- Display → Window: Viewport Width 640, Viewport Height 360.
- Input Map: có action `restart` gán phím R.

Nhấn F5: phòng test cũ vẫn chạy, không lỗi trong Output. Sàn cũ chỉ phủ nửa trái màn hình, như vậy là bình thường, Task 4 sẽ thay phòng.

- [ ] **Step 4: Chỉ stage phần thay đổi của task**

Dựng bản staged từ HEAD cộng đúng hai thay đổi trên, để các thay đổi local khác không bị commit:

```bash
git show HEAD:project.godot > "$SCRATCH/project.godot.staged"
python3 "$SCRATCH/apply_a00.py" "$SCRATCH/project.godot.staged"
git update-index --cacheinfo 100644,"$(git hash-object -w "$SCRATCH/project.godot.staged")",project.godot
git diff --cached project.godot
```

Expected: diff chỉ có hai dòng viewport và khối `restart={...}`, không có gì khác.

- [ ] **Step 5: Commit**

```bash
git commit -m "chore: set prototype resolution to 640x360 and add restart action

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
git status --short
```

Expected: `project.godot` vẫn hiện ` M` (các thay đổi local khác còn nguyên trong working tree).

---

### Task 2: Movement, trọng lực và tiếp đất (A-01, A-02, A-06)

**Files:**
- Create: `scripts/player/player_tuning.gd`
- Create: `resources/player/player_tuning.tres`
- Modify: `scripts/player/player.gd` (viết lại toàn bộ)
- Modify: `scenes/player/player.tscn` (viết lại toàn bộ)

**Interfaces:**
- Produces:
  - `class_name PlayerTuning extends Resource` với các field `run_speed`, `ground_accel`, `ground_decel`, `air_accel`, `gravity`, `jump_velocity`, `max_fall_speed: float`, `can_fire_on_ground: bool`.
  - `class_name Player extends CharacterBody2D` với `signal landed(impact_speed: float)`, `signal died(cause: StringName)`, `var is_dead: bool`, `func bounce(force: float) -> void`, `func die(cause: StringName) -> void`.
  - Node con `Health` (Node) và `LandingCheck` (Node), không có script.

- [ ] **Step 1: Tạo `scripts/player/player_tuning.gd`**

```gdscript
class_name PlayerTuning
extends Resource
## Movement tuning for the player (owner: A).
##
## Values are prototype placeholders (Design Decisions v1.1, section 4).
## Units: px/s for speeds, px/s² for accelerations. Positive y is down.

@export_group("Run")
@export var run_speed: float = 150.0
@export var ground_accel: float = 1200.0
@export var ground_decel: float = 1600.0
@export var air_accel: float = 900.0

@export_group("Jump and fall")
@export var gravity: float = 980.0
@export var jump_velocity: float = 330.0
## Terminal falling speed (D-01). Keep well below ~960 px/s to avoid tunnelling (TDD 6.1).
@export var max_fall_speed: float = 480.0

@export_group("Weapon")
@export var can_fire_on_ground: bool = false
```

- [ ] **Step 2: Tạo `resources/player/player_tuning.tres`**

```
[gd_resource type="Resource" script_class="PlayerTuning" format=3]

[ext_resource type="Script" path="res://scripts/player/player_tuning.gd" id="1_tuning"]

[resource]
script = ExtResource("1_tuning")
run_speed = 150.0
ground_accel = 1200.0
ground_decel = 1600.0
air_accel = 900.0
gravity = 980.0
jump_velocity = 330.0
max_fall_speed = 480.0
can_fire_on_ground = false
```

- [ ] **Step 3: Viết lại `scripts/player/player.gd`**

```gdscript
class_name Player
extends CharacterBody2D
## The cat in its mech suit (owner: A). Public API: see docs/skeleton_notes.md.
##
## Only this script writes `velocity`. Other nodes change it through the
## public methods below (bounce, die).

signal landed(impact_speed: float)
signal died(cause: StringName)

const DEAD_COLOR: Color = Color(0.45, 0.45, 0.45, 1.0)

@export var tuning: PlayerTuning

var is_dead: bool = false

@onready var _placeholder: Polygon2D = $Placeholder


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	var was_on_floor: bool = is_on_floor()
	_apply_horizontal(delta, was_on_floor)

	if not was_on_floor:
		velocity.y += tuning.gravity * delta

	if was_on_floor and Input.is_action_just_pressed("jump"):
		velocity.y = -tuning.jump_velocity

	velocity.y = minf(velocity.y, tuning.max_fall_speed)

	# Must be read BEFORE move_and_slide(): it zeroes velocity.y on landing (TDD 6.1).
	var pre_landing_vy: float = velocity.y
	move_and_slide()

	if not was_on_floor and is_on_floor():
		landed.emit(pre_landing_vy)


## Sets an upward speed, e.g. after stomping an enemy. Not limited by the recoil cap.
func bounce(force: float) -> void:
	velocity.y = -force


## Ends the run for this player. Safe to call more than once.
func die(cause: StringName) -> void:
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	_placeholder.color = DEAD_COLOR
	died.emit(cause)
	Events.run_ended.emit(cause)


func _apply_horizontal(delta: float, on_floor: bool) -> void:
	var direction: float = Input.get_axis("move_left", "move_right")
	var target_speed: float = direction * tuning.run_speed
	var accel: float = tuning.air_accel
	if on_floor:
		accel = tuning.ground_accel if direction != 0.0 else tuning.ground_decel
	velocity.x = move_toward(velocity.x, target_speed, accel * delta)
```

- [ ] **Step 4: Viết lại `scenes/player/player.tscn`**

```
[gd_scene format=3]

[ext_resource type="Script" path="res://scripts/player/player.gd" id="1_player"]
[ext_resource type="Resource" path="res://resources/player/player_tuning.tres" id="2_tuning"]

[sub_resource type="RectangleShape2D" id="RectangleShape2D_body"]
size = Vector2(10, 16)

[node name="Player" type="CharacterBody2D"]
collision_layer = 2
collision_mask = 129
script = ExtResource("1_player")
tuning = ExtResource("2_tuning")

[node name="Placeholder" type="Polygon2D" parent="."]
color = Color(0.36, 0.75, 0.95, 1)
polygon = PackedVector2Array(-5, -8, 5, -8, 5, 8, -5, 8)

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
shape = SubResource("RectangleShape2D_body")

[node name="Health" type="Node" parent="."]

[node name="LandingCheck" type="Node" parent="."]
```

`collision_mask = 129` là `world` (1) + `breakable` (128), theo TDD 5.3.

- [ ] **Step 5: Kiểm tra trong editor**

Mở Godot editor để editor nhận class mới và tạo file `.uid`. Output không có lỗi hay cảnh báo nào từ các file vừa tạo.

Nhấn F5 với phòng test cũ, mở **Debugger → Remote**, chọn node `Player` để xem `velocity`:

| Thao tác | Kết quả đúng |
| :-- | :-- |
| A/D, mũi tên | Tăng tốc lên 150, buông thì giảm về 0 nhanh hơn lúc tăng |
| Space trên sàn | Nhảy lên khoảng 55 px. Space trên không thì không có gì |
| Đi sang phải ra khỏi mép sàn (x > 320) để rơi | `velocity.y` tăng rồi dừng ở **480**, không vượt quá |

- [ ] **Step 6: Commit**

```bash
git add scripts/player/player_tuning.gd scripts/player/player_tuning.gd.uid \
        resources/player/player_tuning.tres \
        scripts/player/player.gd scenes/player/player.tscn
git commit -m "feat(player): movement, gravity, max fall speed and landing signal

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 3: Bắn xuống, recoil và ammo (A-03, A-04, A-05)

**Files:**
- Create: `scripts/weapons/weapon_data.gd`
- Create: `scripts/projectiles/player_bullet.gd`
- Create: `scenes/projectiles/player_bullet.tscn`
- Create: `resources/weapons/basic_blaster.tres`
- Create: `scripts/weapons/weapon_mount.gd`
- Modify: `scripts/player/player.gd` (viết lại toàn bộ)
- Modify: `scenes/player/player.tscn` (viết lại toàn bộ)
- Tạm thời (không commit): `res://check_recoil.gd`

**Interfaces:**
- Consumes (Task 2): `Player`, `PlayerTuning.can_fire_on_ground`, `PlayerTuning.max_fall_speed`, `signal landed`.
- Produces:
  - `class_name WeaponData extends Resource`: `damage: int`, `fire_rate: float`, `projectile_speed: float`, `projectile_scene: PackedScene`, `recoil: float`, `max_recoil_rise: float`, `max_ammo: int`.
  - `class_name PlayerBullet extends Area2D`: `var speed: float`, `var damage: int`. Gọi `take_hit(damage: int)` trên vật thể nó chạm vào, nếu vật thể có hàm đó.
  - `class_name WeaponMount extends Node2D`: `signal fired(recoil: float, max_rise: float)`, `signal ammo_changed(current: int, maximum: int)`, `var ammo: int`, `func try_fire(shooter_vy: float) -> bool`, `func refill() -> void`.
  - Thêm vào `Player`: `signal shot_fired`, `signal ammo_changed(current: int, maximum: int)`, `func apply_recoil(force: float, max_rise: float) -> void`, `func refill_ammo() -> void`, `static func recoil_velocity(vy: float, recoil: float, max_rise: float) -> float`.

- [ ] **Step 1: Tạo `scripts/weapons/weapon_data.gd`**

```gdscript
class_name WeaponData
extends Resource
## Stats of one weapon (TDD 8). Recoil and ammo follow Design Decisions D-03 and D-04.

@export var damage: int = 1
## Shots per second. The cooldown between shots is 1 / fire_rate.
@export var fire_rate: float = 8.0
## Base bullet speed in px/s. The shooter's falling speed is added on top.
@export var projectile_speed: float = 600.0
@export var projectile_scene: PackedScene

@export_group("Recoil")
## Upward push per shot, in px/s, subtracted from the falling speed.
@export var recoil: float = 160.0
## Recoil can never push the player upward faster than this (px/s).
@export var max_recoil_rise: float = 60.0

@export_group("Ammo")
@export var max_ammo: int = 8
```

- [ ] **Step 2: Tạo `scripts/projectiles/player_bullet.gd`**

```gdscript
class_name PlayerBullet
extends Area2D
## A bullet fired downward by the player.
##
## Contract for enemies and breakables: implement `take_hit(damage: int)`
## on the body or Area2D (hurtbox) that the bullet touches.

var speed: float = 600.0
var damage: int = 1

@onready var _notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D


func _ready() -> void:
	body_entered.connect(_on_hit)
	area_entered.connect(_on_hit)
	_notifier.screen_exited.connect(queue_free)


func _physics_process(delta: float) -> void:
	position.y += speed * delta


func _on_hit(target: Node2D) -> void:
	if is_queued_for_deletion():
		return
	if target.has_method("take_hit"):
		target.call("take_hit", damage)
	queue_free()
```

- [ ] **Step 3: Tạo `scenes/projectiles/player_bullet.tscn`**

```
[gd_scene format=3]

[ext_resource type="Script" path="res://scripts/projectiles/player_bullet.gd" id="1_bullet"]

[sub_resource type="RectangleShape2D" id="RectangleShape2D_bullet"]
size = Vector2(4, 8)

[node name="PlayerBullet" type="Area2D"]
collision_layer = 8
collision_mask = 133
script = ExtResource("1_bullet")

[node name="Placeholder" type="Polygon2D" parent="."]
color = Color(1, 0.85, 0.3, 1)
polygon = PackedVector2Array(-2, -4, 2, -4, 2, 4, -2, 4)

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
shape = SubResource("RectangleShape2D_bullet")

[node name="VisibleOnScreenNotifier2D" type="VisibleOnScreenNotifier2D" parent="."]
rect = Rect2(-2, -4, 4, 8)
```

`collision_layer = 8` là `player_projectile`. `collision_mask = 133` là `world` (1) + `enemy` (4) + `breakable` (128).

- [ ] **Step 4: Tạo `resources/weapons/basic_blaster.tres`**

```
[gd_resource type="Resource" script_class="WeaponData" format=3]

[ext_resource type="Script" path="res://scripts/weapons/weapon_data.gd" id="1_weapon"]
[ext_resource type="PackedScene" path="res://scenes/projectiles/player_bullet.tscn" id="2_bullet"]

[resource]
script = ExtResource("1_weapon")
damage = 1
fire_rate = 8.0
projectile_speed = 600.0
projectile_scene = ExtResource("2_bullet")
recoil = 160.0
max_recoil_rise = 60.0
max_ammo = 8
```

- [ ] **Step 5: Tạo `scripts/weapons/weapon_mount.gd`**

```gdscript
class_name WeaponMount
extends Node2D
## Fires the current weapon downward and tracks ammo (D-03, D-04).
##
## The player calls try_fire() and refill(). This node never touches the
## player's velocity: it reports recoil through the `fired` signal.

signal fired(recoil: float, max_rise: float)
signal ammo_changed(current: int, maximum: int)

@export var data: WeaponData

var ammo: int = 0
var _cooldown: float = 0.0


func _ready() -> void:
	ammo = data.max_ammo
	# Deferred so listeners that connect in their own _ready() get the first value.
	ammo_changed.emit.call_deferred(ammo, data.max_ammo)


func _physics_process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)


## Returns true if a shot was fired. shooter_vy is the shooter's vertical speed.
func try_fire(shooter_vy: float) -> bool:
	if _cooldown > 0.0 or ammo <= 0:
		return false
	ammo -= 1
	_cooldown = 1.0 / data.fire_rate
	_spawn_bullet(shooter_vy)
	ammo_changed.emit(ammo, data.max_ammo)
	fired.emit(data.recoil, data.max_recoil_rise)
	return true


func refill() -> void:
	if ammo == data.max_ammo:
		return
	ammo = data.max_ammo
	ammo_changed.emit(ammo, data.max_ammo)


func _spawn_bullet(shooter_vy: float) -> void:
	var bullet: PlayerBullet = data.projectile_scene.instantiate() as PlayerBullet
	# Inherit the fall speed so bullets stay ahead of a fast-falling player.
	bullet.speed = data.projectile_speed + maxf(shooter_vy, 0.0)
	bullet.damage = data.damage
	# Bullets live in the level, not under the player (TDD 4).
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = global_position
```

- [ ] **Step 6: Viết lại `scripts/player/player.gd`**

```gdscript
class_name Player
extends CharacterBody2D
## The cat in its mech suit (owner: A). Public API: see docs/skeleton_notes.md.
##
## Only this script writes `velocity`. Other nodes change it through the
## public methods below (apply_recoil, bounce, die).

signal landed(impact_speed: float)
signal shot_fired
signal ammo_changed(current: int, maximum: int)
signal died(cause: StringName)

const DEAD_COLOR: Color = Color(0.45, 0.45, 0.45, 1.0)

@export var tuning: PlayerTuning

var is_dead: bool = false

@onready var _placeholder: Polygon2D = $Placeholder
@onready var _weapon: WeaponMount = $WeaponMount


func _ready() -> void:
	_weapon.fired.connect(_on_weapon_fired)
	_weapon.ammo_changed.connect(_on_weapon_ammo_changed)


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	var was_on_floor: bool = is_on_floor()
	_apply_horizontal(delta, was_on_floor)

	if not was_on_floor:
		velocity.y += tuning.gravity * delta

	if was_on_floor and Input.is_action_just_pressed("jump"):
		velocity.y = -tuning.jump_velocity

	if Input.is_action_just_pressed("fire") and (not was_on_floor or tuning.can_fire_on_ground):
		# On success the weapon emits `fired`, which applies recoil right away.
		_weapon.try_fire(velocity.y)

	velocity.y = minf(velocity.y, tuning.max_fall_speed)

	# Must be read BEFORE move_and_slide(): it zeroes velocity.y on landing (TDD 6.1).
	var pre_landing_vy: float = velocity.y
	move_and_slide()

	if not was_on_floor and is_on_floor():
		landed.emit(pre_landing_vy)
		_weapon.refill()


## Pushes the player up by `force` px/s without ever rising faster than `max_rise`.
func apply_recoil(force: float, max_rise: float) -> void:
	velocity.y = recoil_velocity(velocity.y, force, max_rise)


## Sets an upward speed, e.g. after stomping an enemy. Not limited by the recoil cap.
func bounce(force: float) -> void:
	velocity.y = -force


func refill_ammo() -> void:
	_weapon.refill()


## Ends the run for this player. Safe to call more than once.
func die(cause: StringName) -> void:
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	_placeholder.color = DEAD_COLOR
	died.emit(cause)
	Events.run_ended.emit(cause)


## Vertical speed after one shot of recoil. Positive y is down.
## Never rises faster than max_rise, and never cancels an existing faster rise (e.g. a jump).
static func recoil_velocity(vy: float, recoil: float, max_rise: float) -> float:
	return maxf(vy - recoil, minf(vy, -max_rise))


func _apply_horizontal(delta: float, on_floor: bool) -> void:
	var direction: float = Input.get_axis("move_left", "move_right")
	var target_speed: float = direction * tuning.run_speed
	var accel: float = tuning.air_accel
	if on_floor:
		accel = tuning.ground_accel if direction != 0.0 else tuning.ground_decel
	velocity.x = move_toward(velocity.x, target_speed, accel * delta)


func _on_weapon_fired(recoil: float, max_rise: float) -> void:
	apply_recoil(recoil, max_rise)
	shot_fired.emit()


func _on_weapon_ammo_changed(current: int, maximum: int) -> void:
	ammo_changed.emit(current, maximum)
```

- [ ] **Step 7: Viết lại `scenes/player/player.tscn`**

```
[gd_scene format=3]

[ext_resource type="Script" path="res://scripts/player/player.gd" id="1_player"]
[ext_resource type="Resource" path="res://resources/player/player_tuning.tres" id="2_tuning"]
[ext_resource type="Script" path="res://scripts/weapons/weapon_mount.gd" id="3_weapon_mount"]
[ext_resource type="Resource" path="res://resources/weapons/basic_blaster.tres" id="4_blaster"]

[sub_resource type="RectangleShape2D" id="RectangleShape2D_body"]
size = Vector2(10, 16)

[node name="Player" type="CharacterBody2D"]
collision_layer = 2
collision_mask = 129
script = ExtResource("1_player")
tuning = ExtResource("2_tuning")

[node name="Placeholder" type="Polygon2D" parent="."]
color = Color(0.36, 0.75, 0.95, 1)
polygon = PackedVector2Array(-5, -8, 5, -8, 5, 8, -5, 8)

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
shape = SubResource("RectangleShape2D_body")

[node name="WeaponMount" type="Node2D" parent="."]
position = Vector2(0, 12)
script = ExtResource("3_weapon_mount")
data = ExtResource("4_blaster")

[node name="Health" type="Node" parent="."]

[node name="LandingCheck" type="Node" parent="."]
```

`WeaponMount` đặt ở y = 12, ngay dưới chân player (thân cao 16, tâm ở 0).

- [ ] **Step 8: Kiểm tra công thức recoil bằng EditorScript tạm**

Tạo `res://check_recoil.gd` (**không commit**):

```gdscript
@tool
extends EditorScript


func _run() -> void:
	var cases: Array[Vector2] = [
		Vector2(480.0, 320.0),
		Vector2(0.0, -60.0),
		Vector2(-330.0, -330.0),
		Vector2(-30.0, -60.0),
	]
	var failures: int = 0
	for c: Vector2 in cases:
		var got: float = Player.recoil_velocity(c.x, 160.0, 60.0)
		if not is_equal_approx(got, c.y):
			failures += 1
			printerr("recoil_velocity(%s) = %s, expected %s" % [c.x, got, c.y])
	print("recoil_velocity: %d/%d passed" % [cases.size() - failures, cases.size()])
```

Mở file trong Script editor của Godot → **File → Run** (Ctrl+Shift+X).

Expected trong Output: `recoil_velocity: 4/4 passed`

Sau đó xoá file:

```bash
rm -f check_recoil.gd check_recoil.gd.uid
```

- [ ] **Step 9: Kiểm tra bắn trong game**

Nhấn F5 với phòng test cũ, xem `Player.velocity` và `Player/WeaponMount.ammo` trong **Debugger → Remote**. Đi sang phải khỏi mép sàn để rơi:

| Thao tác | Kết quả đúng |
| :-- | :-- |
| Đang rơi ở 480, nhấn J | Đạn vàng bay xuống, nhanh hơn player. `velocity.y` giảm còn khoảng 320. `ammo` giảm 1 |
| Giữ J | Chỉ bắn 1 phát |
| Nhấn J 8 lần, rồi nhấn thêm | Phát thứ 9 không bắn, `velocity.y` không đổi |
| Đứng trên sàn, nhấn J | Không có gì xảy ra |
| Nhảy lên rồi nhấn J ở đỉnh cú nhảy | Nhích lên nhẹ, `velocity.y` không nhỏ hơn -60 |
| Nhảy rồi bắn vài phát, chạm sàn | `ammo` về lại 8 |

Output không có lỗi.

- [ ] **Step 10: Commit**

```bash
git status --short
git add scripts/weapons/ scripts/projectiles/ scenes/projectiles/player_bullet.tscn \
        resources/weapons/basic_blaster.tres \
        scripts/player/player.gd scenes/player/player.tscn
git commit -m "feat(player): downward shooting with recoil, ammo and refill on landing

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

Kiểm tra trước khi commit: `git status` không còn `check_recoil.gd`, và đã có các file `.uid` của `weapon_data.gd`, `weapon_mount.gd`, `player_bullet.gd`.

---

### Task 4: Phòng test, camera, overlay và restart (A-07)

**Files:**
- Create: `scripts/camera/descent_camera.gd`
- Create: `scenes/camera/descent_camera.tscn`
- Create: `scripts/ui/debug_overlay.gd`
- Create: `scenes/ui/debug_overlay.tscn`
- Create: `scripts/levels/test_level.gd`
- Modify: `scenes/levels/test_level.tscn` (viết lại toàn bộ)

**Interfaces:**
- Consumes: action `restart` (Task 1). `Player.velocity`, `Player.is_on_floor()`, `signal landed(impact_speed: float)`, `signal ammo_changed(current: int, maximum: int)`, `signal died(cause: StringName)` (Task 2, 3).
- Produces: `class_name DescentCamera extends Camera2D` (`target: Node2D`, `fixed_x: float`, `look_down_offset: float`). `class_name DebugOverlay extends CanvasLayer` (`player: Player`). B sở hữu hai scene này sau bàn giao.

- [ ] **Step 1: Tạo `scripts/camera/descent_camera.gd`**

```gdscript
class_name DescentCamera
extends Camera2D
## Follows the target vertically; x stays fixed at the centre of the room.
##
## Owner after handoff: B (look-ahead by falling speed is task B-03).

@export var target: Node2D
@export var fixed_x: float = 320.0
## Shows more of the area below the player than above it.
@export var look_down_offset: float = 40.0


func _ready() -> void:
	_follow_target()
	reset_smoothing()


func _physics_process(_delta: float) -> void:
	_follow_target()


func _follow_target() -> void:
	if target == null:
		return
	global_position = Vector2(fixed_x, target.global_position.y + look_down_offset)
```

- [ ] **Step 2: Tạo `scenes/camera/descent_camera.tscn`**

```
[gd_scene format=3]

[ext_resource type="Script" path="res://scripts/camera/descent_camera.gd" id="1_camera"]

[node name="DescentCamera" type="Camera2D"]
process_callback = 0
limit_left = 0
limit_top = 0
limit_right = 640
limit_bottom = 1080
position_smoothing_enabled = true
position_smoothing_speed = 8.0
script = ExtResource("1_camera")
```

`process_callback = 0` là chế độ Physics, cùng nhịp với player để camera không bị giật.

- [ ] **Step 3: Tạo `scripts/ui/debug_overlay.gd`**

```gdscript
class_name DebugOverlay
extends CanvasLayer
## Prototype debug readout: vertical speed, ammo, floor state, last impact speed.
##
## Owner after handoff: B (adds thresholds, health and toggle states in B-06).

@export var player: Player

var _ammo_text: String = "-"
var _last_impact: float = 0.0
var _death_text: String = ""

@onready var _label: Label = $Label


func _ready() -> void:
	player.ammo_changed.connect(_on_ammo_changed)
	player.landed.connect(_on_landed)
	player.died.connect(_on_died)


func _process(_delta: float) -> void:
	var floor_text: String = "yes" if player.is_on_floor() else "no"
	_label.text = "vy: %d   ammo: %s   floor: %s\nlast impact: %d%s" % [
		roundi(player.velocity.y), _ammo_text, floor_text, roundi(_last_impact), _death_text,
	]


func _on_ammo_changed(current: int, maximum: int) -> void:
	_ammo_text = "%d/%d" % [current, maximum]


func _on_landed(impact_speed: float) -> void:
	_last_impact = impact_speed


func _on_died(cause: StringName) -> void:
	_death_text = "\nDEAD (%s) - press R" % cause
```

- [ ] **Step 4: Tạo `scenes/ui/debug_overlay.tscn`**

```
[gd_scene format=3]

[ext_resource type="Script" path="res://scripts/ui/debug_overlay.gd" id="1_overlay"]

[node name="DebugOverlay" type="CanvasLayer"]
layer = 10
script = ExtResource("1_overlay")

[node name="Label" type="Label" parent="."]
offset_left = 8.0
offset_top = 8.0
offset_right = 400.0
offset_bottom = 80.0
text = "vy: 0"
```

- [ ] **Step 5: Tạo `scripts/levels/test_level.gd`**

```gdscript
extends Node2D
## Sandbox room for the core skeleton. Press R (action `restart`) to reload at any time.


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
```

- [ ] **Step 6: Viết lại `scenes/levels/test_level.tscn`**

Giếng 640×1080. Mỗi khối là `StaticBody2D` (layer `world` mặc định = 1) với `position` là tâm khối, `CollisionShape2D` và `Polygon2D` cùng kích thước.

| Khối | Tâm | Kích thước | Mép trên (y) |
| :-- | :-- | :-- | :-- |
| WallLeft | (8, 540) | 16×1080 | 0 |
| WallRight | (632, 540) | 16×1080 | 0 |
| StartLedge | (88, 104) | 144×16 | 96 |
| Platform1 | (256, 168) | 64×16 | 160 |
| Platform2 | (384, 136) | 64×16 | 128 |
| Platform3 | (128, 232) | 64×16 | 224 |
| LongDropLedge | (536, 296) | 176×16 | 288 |
| Floor | (320, 1072) | 608×16 | 1064 |

Player xuất hiện ở (64, 80). Từ mép trái của LongDropLedge (x = 448), cú rơi xuống Floor dài 776 px.

```
[gd_scene format=3]

[ext_resource type="Script" path="res://scripts/levels/test_level.gd" id="1_level"]
[ext_resource type="PackedScene" path="res://scenes/player/player.tscn" id="2_player"]
[ext_resource type="PackedScene" path="res://scenes/camera/descent_camera.tscn" id="3_camera"]
[ext_resource type="PackedScene" path="res://scenes/ui/debug_overlay.tscn" id="4_overlay"]

[sub_resource type="RectangleShape2D" id="RectangleShape2D_wall"]
size = Vector2(16, 1080)

[sub_resource type="RectangleShape2D" id="RectangleShape2D_start"]
size = Vector2(144, 16)

[sub_resource type="RectangleShape2D" id="RectangleShape2D_platform"]
size = Vector2(64, 16)

[sub_resource type="RectangleShape2D" id="RectangleShape2D_drop_ledge"]
size = Vector2(176, 16)

[sub_resource type="RectangleShape2D" id="RectangleShape2D_floor"]
size = Vector2(608, 16)

[node name="TestLevel" type="Node2D"]
script = ExtResource("1_level")

[node name="Geometry" type="Node2D" parent="."]

[node name="WallLeft" type="StaticBody2D" parent="Geometry"]
position = Vector2(8, 540)

[node name="Placeholder" type="Polygon2D" parent="Geometry/WallLeft"]
color = Color(0.3, 0.3, 0.35, 1)
polygon = PackedVector2Array(-8, -540, 8, -540, 8, 540, -8, 540)

[node name="CollisionShape2D" type="CollisionShape2D" parent="Geometry/WallLeft"]
shape = SubResource("RectangleShape2D_wall")

[node name="WallRight" type="StaticBody2D" parent="Geometry"]
position = Vector2(632, 540)

[node name="Placeholder" type="Polygon2D" parent="Geometry/WallRight"]
color = Color(0.3, 0.3, 0.35, 1)
polygon = PackedVector2Array(-8, -540, 8, -540, 8, 540, -8, 540)

[node name="CollisionShape2D" type="CollisionShape2D" parent="Geometry/WallRight"]
shape = SubResource("RectangleShape2D_wall")

[node name="StartLedge" type="StaticBody2D" parent="Geometry"]
position = Vector2(88, 104)

[node name="Placeholder" type="Polygon2D" parent="Geometry/StartLedge"]
color = Color(0.3, 0.3, 0.35, 1)
polygon = PackedVector2Array(-72, -8, 72, -8, 72, 8, -72, 8)

[node name="CollisionShape2D" type="CollisionShape2D" parent="Geometry/StartLedge"]
shape = SubResource("RectangleShape2D_start")

[node name="Platform1" type="StaticBody2D" parent="Geometry"]
position = Vector2(256, 168)

[node name="Placeholder" type="Polygon2D" parent="Geometry/Platform1"]
color = Color(0.3, 0.3, 0.35, 1)
polygon = PackedVector2Array(-32, -8, 32, -8, 32, 8, -32, 8)

[node name="CollisionShape2D" type="CollisionShape2D" parent="Geometry/Platform1"]
shape = SubResource("RectangleShape2D_platform")

[node name="Platform2" type="StaticBody2D" parent="Geometry"]
position = Vector2(384, 136)

[node name="Placeholder" type="Polygon2D" parent="Geometry/Platform2"]
color = Color(0.3, 0.3, 0.35, 1)
polygon = PackedVector2Array(-32, -8, 32, -8, 32, 8, -32, 8)

[node name="CollisionShape2D" type="CollisionShape2D" parent="Geometry/Platform2"]
shape = SubResource("RectangleShape2D_platform")

[node name="Platform3" type="StaticBody2D" parent="Geometry"]
position = Vector2(128, 232)

[node name="Placeholder" type="Polygon2D" parent="Geometry/Platform3"]
color = Color(0.3, 0.3, 0.35, 1)
polygon = PackedVector2Array(-32, -8, 32, -8, 32, 8, -32, 8)

[node name="CollisionShape2D" type="CollisionShape2D" parent="Geometry/Platform3"]
shape = SubResource("RectangleShape2D_platform")

[node name="LongDropLedge" type="StaticBody2D" parent="Geometry"]
position = Vector2(536, 296)

[node name="Placeholder" type="Polygon2D" parent="Geometry/LongDropLedge"]
color = Color(0.3, 0.3, 0.35, 1)
polygon = PackedVector2Array(-88, -8, 88, -8, 88, 8, -88, 8)

[node name="CollisionShape2D" type="CollisionShape2D" parent="Geometry/LongDropLedge"]
shape = SubResource("RectangleShape2D_drop_ledge")

[node name="Floor" type="StaticBody2D" parent="Geometry"]
position = Vector2(320, 1072)

[node name="Placeholder" type="Polygon2D" parent="Geometry/Floor"]
color = Color(0.3, 0.3, 0.35, 1)
polygon = PackedVector2Array(-304, -8, 304, -8, 304, 8, -304, 8)

[node name="CollisionShape2D" type="CollisionShape2D" parent="Geometry/Floor"]
shape = SubResource("RectangleShape2D_floor")

[node name="Player" parent="." instance=ExtResource("2_player")]
position = Vector2(64, 80)

[node name="DescentCamera" parent="." node_paths=PackedStringArray("target") instance=ExtResource("3_camera")]
target = NodePath("../Player")

[node name="DebugOverlay" parent="." node_paths=PackedStringArray("player") instance=ExtResource("4_overlay")]
player = NodePath("../Player")
```

- [ ] **Step 7: Mở scene trong editor**

Mở `scenes/levels/test_level.tscn` trong Godot editor. Kiểm tra:
- Viewport 2D hiện đúng giếng như bảng ở Step 6.
- Inspector của `DescentCamera` có `Target` = `Player`. Inspector của `DebugOverlay` có `Player` = `Player`.
- Output không có lỗi.

Nhấn Ctrl+S để editor lưu lại scene theo định dạng của nó (có thể thêm `uid` và `unique_id`, như vậy là bình thường).

- [ ] **Step 8: Chạy checklist đầy đủ (spec mục 4)**

Nhấn F5:

| # | Thao tác | Kết quả đúng |
| :-- | :-- | :-- |
| 1 | Nhấn F5 | Phòng test mở ở 640×360, phóng 2× trong cửa sổ 1280×720, pixel sắc nét |
| 2 | A/D, mũi tên, Space | Chạy có tăng tốc và giảm tốc. Nhảy từ StartLedge sang Platform1, lên Platform2, rồi sang LongDropLedge được |
| 3 | Bước khỏi mép trái LongDropLedge | `vy` tăng dần rồi dừng ở 480. Camera bám theo xuống |
| 4 | Đang rơi, nhấn J | Mỗi phát `vy` giảm khoảng 160, ammo giảm 1. Giữ J không tự bắn liên tục |
| 5 | Gần như đứng yên trên không, nhấn J liên tục | `vy` không bao giờ nhỏ hơn -60, không leo ngược lên được |
| 6 | Hết ammo, nhấn J | Không bắn, `vy` không đổi |
| 7 | Chạm Floor sau cú rơi dài không bắn | `last impact` khoảng 480, ammo về 8/8 |
| 8 | Đứng trên đất, nhấn J | Không có gì xảy ra |
| 9 | Quan sát đạn | Đạn bay xuống nhanh hơn player, biến mất khi chạm sàn hoặc ra khỏi màn hình |
| 10 | Nhấn R ở bất kỳ lúc nào | Màn tải lại từ đầu, overlay hiện lại `ammo: 8/8` |
| 11 | Xem Output | Không có lỗi, không có cảnh báo kiểu dữ liệu |

Ở mục 9, có thể mở **Debugger → Remote** và xem cây scene: sau khi bắn xong vài giây, không còn node `PlayerBullet` nào.

- [ ] **Step 9: Commit**

```bash
git status --short
git add scripts/camera/ scenes/camera/ scripts/ui/ scenes/ui/debug_overlay.tscn \
        scripts/levels/ scenes/levels/test_level.tscn
git commit -m "feat(level): vertical test shaft with descent camera, debug overlay and restart

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

Kiểm tra trước khi commit: đã có file `.uid` của `descent_camera.gd`, `debug_overlay.gd`, `test_level.gd`.

---

### Task 5: Tài liệu và ghi chú bàn giao

**Files:**
- Modify: `README.md` (bảng Project Settings, bảng Input actions, mục Art Guidelines, mục Verify)
- Modify: `docs/technical_design.md` (mục 2.1, 2.2, 6.2, 8, 11.1)
- Modify: `docs/Prototype_Team_Plan.md` (mục 1)
- Create: `docs/skeleton_notes.md`

**Interfaces:**
- Consumes: toàn bộ API ở Task 2–4.

- [ ] **Step 1: Sửa `README.md`**

Trong bảng Project Settings, thay hai dòng:

```
| Base resolution | **320 × 180** *(under review — [TDD 11.1](docs/technical_design.md#111-base-resolution--tbd))* | The game is drawn at this size, then scaled up. |
| Window size | 1280 × 720 (4×) | Default window size when running. |
```

bằng:

```
| Base resolution | **640 × 360** *(prototype value — [TDD 11.1](docs/technical_design.md#111-base-resolution--tbd))* | The game is drawn at this size, then scaled up. |
| Window size | 1280 × 720 (2×) | Default window size when running. |
```

Trong bảng Input actions, thêm dòng sau dòng `pause`:

```
| `restart` | R *(prototype only)* | — |
```

Trong Art Guidelines, thay:

```
* The whole screen is **320 × 180 pixels**. As a reference, the placeholder player is **10 × 16 px**.
```

bằng:

```
* The whole screen is **640 × 360 pixels** (prototype value). Tiles are **16 × 16 px**. As a reference, the placeholder player is **10 × 16 px**.
```

Trong mục "4. Verify Everything Works", thay bước 3 bằng:

```
3. Press **F5** in VS Code (or in Godot). A test shaft opens: use **A/D** or the **arrow keys** to move, **Space** to jump, **J** to shoot downward while airborne and **R** to restart.
```

- [ ] **Step 2: Sửa `docs/technical_design.md`**

Mục 2.1, thay `| Base resolution | 320 × 180 — **TBD, see 11.1** |` bằng `| Base resolution | 640 × 360 — prototype value, final decision in 11.1 |`.

Mục 2.2, thêm dòng sau dòng `pause`:

```
| `restart` | R (prototype only) | — |
```

Mục 6.2, thêm vào cuối đoạn:

```
Implemented in the core skeleton: `scripts/weapons/weapon_mount.gd`. The player calls `try_fire(shooter_vy)` and `refill()`; the mount reports recoil through its `fired(recoil, max_rise)` signal. See `docs/skeleton_notes.md`.
```

Mục 8, trong khối code `WeaponData`, thay toàn bộ khối bằng:

```gdscript
class_name WeaponData extends Resource

@export var damage: int = 1
@export var fire_rate: float = 8.0         # shots per second
@export var projectile_speed: float = 600.0
@export var projectile_scene: PackedScene
@export var recoil: float = 160.0          # upward push per shot (D-03)
@export var max_recoil_rise: float = 60.0  # recoil never rises faster than this
@export var max_ammo: int = 8              # refilled on landing or stomp (D-04)
```

và trong bảng ngay dưới, thay `| `WeaponData` | Damage, fire rate, projectile count, spread, speed (GDD 3.3) |` bằng `| `WeaponData` | Damage, fire rate, speed, recoil, ammo (GDD 3.3, D-03, D-04). Projectile count and spread are added when a weapon needs them. |`.

Mục 11.1, thêm vào cuối mục:

```
Prototype decision (21-11-2026): the mechanics prototype uses **640 × 360** with a full-width test room. The final value and the playfield layout (Q-04) are decided with the artist after the core skeleton.
```

- [ ] **Step 3: Sửa `docs/Prototype_Team_Plan.md` mục 1**

Thay:

```
**Collision layers:** player, terrain, enemy, projectile, hazard.
```

bằng:

```
**Collision layers:** dùng các layer đã có trong project: `world`, `player`, `enemy`, `player_projectile`, `enemy_projectile`, `hazard`, `pickup`, `breakable`.
```

Thay:

```
- Hàm công khai: `apply_recoil(force)`, `bounce(force)`, `refill_ammo()`, `get_velocity()`.
```

bằng:

```
- Hàm công khai: `apply_recoil(force, max_rise)`, `bounce(force)`, `refill_ammo()`, `die(cause)`. Vận tốc đọc trực tiếp qua property `velocity` có sẵn của engine.
- Hợp đồng cho quái và vật phá được: có hàm `take_hit(damage: int)` thì bị đạn bắn trúng.
```

- [ ] **Step 4: Tạo `docs/skeleton_notes.md`**

```markdown
# Ghi chú bàn giao — Khung sườn (vai A)

Đọc file này trước buổi walkthrough. Spec đầy đủ: `docs/superpowers/specs/2026-11-21-a-core-skeleton-design.md`.

## Chạy thử

Nhấn F5. Phím: A/D hoặc mũi tên để chạy, Space để nhảy, J để bắn xuống (chỉ khi đang ở trên không), R để chơi lại. Góc trên bên trái là debug overlay.

## Cây scene của player

| Node | Vai trò | Ai sở hữu |
| :-- | :-- | :-- |
| `Player` (`player.gd`) | Chạy, nhảy, trọng lực, kẹp tốc độ rơi, phát hiện tiếp đất. **Chỉ script này ghi `velocity`** | A |
| `WeaponMount` (`weapon_mount.gd`) | Bắn, ammo, cooldown. Báo recoil qua signal | A |
| `Health` | Để trống | B gắn script |
| `LandingCheck` | Để trống. Viết `evaluate_impact()` ở đây | B gắn script |

Camera (`scenes/camera/descent_camera.tscn`) và overlay (`scenes/ui/debug_overlay.tscn`) là scene riêng, B sở hữu sau bàn giao.

## API công khai của Player

| Thành phần | Dùng để |
| :-- | :-- |
| `signal landed(impact_speed: float)` | Vận tốc dọc ngay trước khi chạm đất (px/s, dương là đi xuống) |
| `signal shot_fired` | Mỗi lần bắn thành công |
| `signal ammo_changed(current: int, maximum: int)` | Mỗi lần ammo thay đổi |
| `signal died(cause: StringName)` | Khi player chết |
| `apply_recoil(force: float, max_rise: float)` | Đẩy lên nhưng không bao giờ lên nhanh hơn `max_rise` |
| `bounce(force: float)` | Đặt `velocity.y = -force`, không bị kẹp. Dùng cho nảy sau stomp |
| `refill_ammo()` | Nạp đầy ammo. Dùng khi dẫm quái |
| `die(cause: StringName)` | Kết thúc run. Gọi nhiều lần cũng an toàn. Phát `died` và `Events.run_ended` |
| `velocity` | Property có sẵn của engine. **Chỉ đọc**, không ghi từ bên ngoài |
| `is_dead: bool` | Đã chết hay chưa |

**Hợp đồng cho quái và vật phá được:** có hàm `take_hit(damage: int)` trên body hoặc hurtbox `Area2D` thì bị đạn bắn trúng. Đạn tự xoá sau khi chạm.

## Thông số tuning

`resources/player/player_tuning.tres` (`PlayerTuning`, nhóm của A):

| Thông số | Giá trị | Ý nghĩa |
| :-- | :-- | :-- |
| `run_speed` | 150 | Tốc độ chạy tối đa (px/s) |
| `ground_accel` / `ground_decel` | 1200 / 1600 | Tăng tốc khi có input / giảm tốc khi buông, trên đất (px/s²) |
| `air_accel` | 900 | Air control (px/s²) |
| `gravity` | 980 | px/s² |
| `jump_velocity` | 330 | Vận tốc nhảy, nhảy cao khoảng 55 px |
| `max_fall_speed` | 480 | Tốc độ rơi tối đa (px/s). Không đặt quá khoảng 900 vì dễ xuyên qua platform mỏng |
| `can_fire_on_ground` | false | Cho phép bắn khi đứng trên đất |

`resources/weapons/basic_blaster.tres` (`WeaponData`, nhóm của A):

| Thông số | Giá trị | Ý nghĩa |
| :-- | :-- | :-- |
| `damage` | 1 | Sát thương mỗi viên |
| `fire_rate` | 8 | Phát mỗi giây (cooldown 0,125 s) |
| `projectile_speed` | 600 | Tốc độ đạn (px/s), cộng thêm tốc độ rơi của player lúc bắn |
| `recoil` | 160 | Lực đẩy lên mỗi phát (px/s) |
| `max_recoil_rise` | 60 | Trần vận tốc đi lên khi bắn (px/s) |
| `max_ammo` | 8 | Số đạn, nạp đầy khi đáp đất hoặc gọi `refill_ammo()` |

Ngưỡng tiếp đất, máu, lực nảy là nhóm thông số của B và C, tạo trong Resource riêng của mỗi người.

## Trạng thái hiện tại

Điền phần này sau khi dựng xong khung:

- **Đã ổn định:** (những phần đã kiểm tra kỹ, người khác có thể dựa vào)
- **Còn chưa chắc:** (những cảm giác hoặc giá trị A thấy chưa đúng)
- **Chưa làm (có chủ đích):** coyote time, nhảy thấp khi buông sớm, toggle giữ J để bắn liên tục (Q-05, A-08), look-ahead (B-03), phản hồi khi hết ammo.
```

Mục "Trạng thái hiện tại" có hai dòng để A tự điền bằng nhận xét thật sau Task 4. Đây là nội dung chủ ý để người dựng khung viết, không phải phần còn thiếu của plan. A điền hai dòng đó trước khi commit ở Step 5.

- [ ] **Step 5: Kiểm tra và commit**

Đọc lại 4 file vừa sửa, kiểm tra không còn chỗ nào ghi 320×180 trong README và TDD, trừ bảng so sánh các phương án ở TDD 11.1:

```bash
grep -n "320 × 180\|320x180" README.md docs/technical_design.md
```

Expected: chỉ còn các dòng trong bảng phương án ở TDD 11.1.

```bash
git add README.md docs/technical_design.md docs/Prototype_Team_Plan.md docs/skeleton_notes.md
git commit -m "docs: update settings for 640x360, document skeleton API and handoff notes

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

## Hoàn thành

- Checklist 11 mục ở Task 4 Step 8 đạt hết.
- `git status` chỉ còn các thay đổi local không thuộc task trong `project.godot`.
- Một người khác (B hoặc C) pull nhánh `feature/a-core-skeleton`, nhấn F5 là chơi được ngay, không có lỗi.

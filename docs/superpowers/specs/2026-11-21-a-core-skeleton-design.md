# Spec — Khung sườn vai A (Core owner)

- **Ngày:** 21-11-2026
- **Nhánh:** `feature/a-core-skeleton`
- **Phạm vi:** nhiệm vụ A-00 đến A-07 trong `docs/Prototype_Team_Plan.md`
- **Tài liệu liên quan:** `docs/Nine_Feet_Downward_GDD_v1.0.md`, `docs/Design_Decisions_v1.1.md`, `docs/technical_design.md`

---

## 0. Mục tiêu và các quyết định đã chốt

**Mục tiêu:** một vòng lặp thô nhưng chạy được từ đầu đến cuối — chạy, nhảy, rơi, bắn xuống có recoil và ammo, đọc vận tốc lúc tiếp đất, restart — có sẵn điểm nối để B và C gắn phần của họ mà không phải sửa code lõi.

| Quyết định | Lựa chọn |
| :-- | :-- |
| Resolution | **640×360**, tile 16×16, phóng 2× trong cửa sổ 1280×720 |
| Kiểm tra | **Checklist thủ công** + debug overlay. Logic quan trọng viết thành hàm tĩnh thuần để sau này dễ thêm test |
| Kiến trúc | **Một script player gọn, có các node con thành phần.** Chưa dùng state machine |
| Bắn trên đất | **Không** (`can_fire_on_ground = false`) |
| Cách bắn | **Nhấn từng phát** (`just_pressed`), có cooldown. Toggle giữ phím (Q-05) để dành cho A-08 |
| Coyote time, nhảy thấp khi buông sớm | **Chưa làm.** Cân nhắc ở A-08 |

**Ngoài phạm vi spec này:** máu, luật tiếp đất, quái, stomp, look-ahead, báo hiệu tốc độ nguy hiểm (thuộc B và C), và mọi thứ trong danh sách "Ngoài phạm vi" của kế hoạch nhóm.

---

## 1. Cấu trúc

### 1.1. Cây scene của player

```
Player (CharacterBody2D)       player.gd: chạy, nhảy, trọng lực, tiếp đất, signal
├── Placeholder (Polygon2D)    hình khối 10×16, giữ như hiện tại
├── CollisionShape2D
├── WeaponMount (Node2D)       weapon_mount.gd: bắn, ammo, recoil
├── Health (Node)              để trống, B gắn script vào
└── LandingCheck (Node)        để trống, B viết evaluate_impact() ở đây
```

Chỉ Player ghi vào `velocity`. Các node khác tác động lên vận tốc thông qua API công khai (mục 2.5).

### 1.2. Danh sách file

| File | Mới / sửa | Nội dung |
| :-- | :-- | :-- |
| `scripts/player/player.gd` | Sửa | Viết lại theo mục 2 |
| `scripts/player/player_tuning.gd` | Mới | `class_name PlayerTuning extends Resource` |
| `resources/player/player_tuning.tres` | Mới | Giá trị movement (mục 1.3) |
| `scenes/player/player.tscn` | Sửa | Thêm 3 node con |
| `scripts/weapons/weapon_data.gd` | Mới | `class_name WeaponData extends Resource` |
| `scripts/weapons/weapon_mount.gd` | Mới | Bắn, ammo, cooldown |
| `resources/weapons/basic_blaster.tres` | Mới | Vũ khí mặc định |
| `scenes/projectiles/player_bullet.tscn` | Mới | Đạn đi xuống |
| `scripts/projectiles/player_bullet.gd` | Mới | |
| `scenes/camera/descent_camera.tscn` | Mới | Camera bám trục dọc. B sở hữu sau bàn giao |
| `scripts/camera/descent_camera.gd` | Mới | |
| `scenes/ui/debug_overlay.tscn` | Mới | |
| `scripts/ui/debug_overlay.gd` | Mới | |
| `scenes/levels/test_level.tscn` | Sửa | Phòng test dạng giếng dọc (mục 3.1) |
| `scripts/levels/test_level.gd` | Mới | Xử lý restart |
| `project.godot` | Sửa | Viewport 640×360, action `restart` (R) |
| `README.md`, `docs/technical_design.md` | Sửa | Resolution, action `restart` |
| `docs/Prototype_Team_Plan.md` | Sửa | Cập nhật hợp đồng (mục 1.4) |
| `docs/skeleton_notes.md` | Mới | Ghi chú bàn giao |

Camera và overlay là **scene riêng**, không đặt làm con của Player, để sau bàn giao B sửa camera mà không phải mở `player.tscn`.

### 1.3. Thông số tuning khởi điểm

**`PlayerTuning`**

| Thông số | Giá trị | Ghi chú |
| :-- | :-- | :-- |
| `run_speed` | 150 px/s | |
| `ground_accel` | 1200 px/s² | Khi có input trên đất |
| `ground_decel` | 1600 px/s² | Khi buông input trên đất |
| `air_accel` | 900 px/s² | Trên không, cả khi có và không có input |
| `gravity` | 980 px/s² | |
| `jump_velocity` | 330 px/s | Nhảy cao khoảng 55 px (khoảng 3,5 tile) |
| `max_fall_speed` | 480 px/s | Đạt sau khoảng 0,5 s. Thấp hơn ngưỡng tunneling khoảng 960 px/s (TDD 6.1) |
| `can_fire_on_ground` | false | |

**`WeaponData`** (theo TDD 8, bỏ `projectile_count` và `spread_degrees` vì chưa dùng)

| Thông số | Giá trị | Ghi chú |
| :-- | :-- | :-- |
| `damage` | 1 | |
| `fire_rate` | 8 phát/s | Cooldown = 1 / `fire_rate` |
| `projectile_speed` | 600 px/s | Cộng thêm tốc độ rơi của player lúc bắn |
| `projectile_scene` | `player_bullet.tscn` | |
| `recoil` | 160 px/s | Khoảng 1/3 `max_fall_speed` (D-03) |
| `max_recoil_rise` | 60 px/s | Trần vận tốc đi lên khi bắn |
| `max_ammo` | 8 | (D-04) |

### 1.4. Chỉnh hợp đồng so với kế hoạch nhóm

- **Bỏ `get_velocity()`.** `CharacterBody2D` đã có property `velocity` với getter `get_velocity()`. Người khác đọc trực tiếp `player.velocity`.
- **`apply_recoil(force, max_rise)`** thay cho `apply_recoil(force)`, vì trần nằm trong `WeaponData`.
- **Tên layer theo project:** `world` thay cho `terrain`.
- **Thêm hợp đồng `take_hit(damage: int)`** cho C: vật thể nào có hàm này thì bị đạn bắn được.

---

## 2. Logic

### 2.1. Thứ tự xử lý mỗi frame trong `player.gd`

```
_physics_process(delta):
  if is_dead: return
  1. was_on_floor = is_on_floor()
  2. Ngang: velocity.x = move_toward(velocity.x, hướng × run_speed, accel × delta)
       accel = ground_accel / ground_decel trên đất, air_accel trên không
  3. Trọng lực: nếu không ở trên đất → velocity.y += gravity × delta
  4. Nhảy: nhấn jump và đang ở trên đất → velocity.y = -jump_velocity
  5. Bắn: nhấn fire (just_pressed) và (đang ở trên không hoặc can_fire_on_ground)
       → weapon.try_fire(velocity.y)
       nếu bắn được, WeaponMount phát fired → player.apply_recoil(recoil, max_rise)
  6. Kẹp: velocity.y = min(velocity.y, max_fall_speed)
  7. pre_landing_vy = velocity.y        ← lưu TRƯỚC move_and_slide (TDD 6.1)
  8. move_and_slide()
  9. Nếu not was_on_floor và is_on_floor():
       emit landed(pre_landing_vy)
       weapon.refill()                  (D-04)
```

### 2.2. Công thức recoil

```gdscript
static func recoil_velocity(vy: float, recoil: float, max_rise: float) -> float:
    return maxf(vy - recoil, minf(vy, -max_rise))
```

| Tình huống | `vy` trước | `vy` sau |
| :-- | :-- | :-- |
| Đang rơi tối đa | 480 | 320 |
| Gần như đứng yên | 0 | -60 |
| Đang nhảy lên | -330 | -330 (giữ nguyên cú nhảy) |
| Đang lên chậm | -30 | -60 |

Recoil không bao giờ đẩy player lên nhanh hơn `max_rise`, và cũng không làm mất vận tốc đi lên đã có sẵn.

### 2.3. WeaponMount

```
@export data: WeaponData
ammo: int = data.max_ammo, cooldown: float = 0
signal fired(recoil: float, max_rise: float)
signal ammo_changed(current: int, maximum: int)

_physics_process(delta): cooldown = max(cooldown - delta, 0)

try_fire(shooter_vy: float) -> bool:
  nếu cooldown > 0 hoặc ammo <= 0 → return false
  ammo -= 1, cooldown = 1 / data.fire_rate
  sinh đạn tại global_position của WeaponMount (ngay dưới player)
    speed = data.projectile_speed + max(shooter_vy, 0), damage = data.damage
    add_child vào get_tree().current_scene
  emit ammo_changed(ammo, data.max_ammo), emit fired(data.recoil, data.max_recoil_rise)
  return true

refill(): nếu ammo < data.max_ammo → ammo = data.max_ammo, emit ammo_changed
```

Đạn thêm vào `current_scene` để không bay theo player và không bị xoá cùng player (TDD 4). Hết ammo thì không bắn và không có phản hồi riêng, overlay hiện `ammo 0/8`.

### 2.4. Đạn (`player_bullet`)

- `Area2D`. Layer `player_projectile` (4). Mask `world` (1), `enemy` (3), `breakable` (8).
- Placeholder `Polygon2D` 4×8.
- Mỗi frame: `position.y += speed × delta`.
- Nghe cả `body_entered` và `area_entered`, vì quái của C có thể là body hoặc là hurtbox `Area2D` (TDD 5.1).
- Chạm vật thể có `take_hit(damage: int)` → gọi hàm đó rồi `queue_free()`.
- Chạm `world` → `queue_free()`.
- `VisibleOnScreenNotifier2D.screen_exited` → `queue_free()`.

### 2.5. API công khai của Player

| Thành phần | Dùng bởi | Hành vi |
| :-- | :-- | :-- |
| `signal landed(impact_speed: float)` | B (LandingCheck), overlay | Vận tốc dọc ngay trước khi chạm đất |
| `signal shot_fired` | Overlay, sau này SFX | Phát lại từ `WeaponMount.fired` |
| `signal ammo_changed(current: int, maximum: int)` | Overlay | Phát lại từ `WeaponMount.ammo_changed` |
| `signal died(cause: StringName)` | Level, overlay | |
| `apply_recoil(force: float, max_rise: float)` | WeaponMount | `velocity.y = recoil_velocity(velocity.y, force, max_rise)` |
| `bounce(force: float)` | C (stomp, nảy) | `velocity.y = -force`, không bị kẹp bởi trần recoil |
| `refill_ammo()` | C (stomp) | Gọi `weapon.refill()` |
| `die(cause: StringName)` | B (Health, LandingCheck) | Nếu đã chết thì bỏ qua. Đặt `is_dead = true`, `velocity = Vector2.ZERO`, đổi màu placeholder sang xám, phát `died(cause)` và `Events.run_ended.emit(cause)` |
| `velocity` | B, C, camera, overlay | Property có sẵn của engine, chỉ đọc |

---

## 3. Phòng test, camera, overlay, restart

### 3.1. Phòng test (`test_level.tscn`)

Giếng dọc rộng 640 px, cao 1080 px (3 màn hình), dựng bằng `StaticBody2D` (layer `world`) + `Polygon2D`, không dùng tileset.

```
y=0     ┌──────────────────────────────┐
        │▓ Gờ xuất phát                │  ← player xuất hiện ở đây
        │▓▓▓▓▓▓                        │
        │        ▓▓▓▓     ▓▓▓▓         │  ← 3 platform so le, cách nhau ≤ 3 tile
        │   ▓▓▓▓                       │
        │                      ▓▓▓▓▓▓▓▓│  ← gờ trước cú rơi dài
        │                              │
        │                              │  ← khoảng rơi dài khoảng 600 px
        │                              │
y=1080  │▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓│  ← sàn đáy
        └──────────────────────────────┘
          tường trái và phải dày 16 px chạy suốt chiều cao
```

```
TestLevel (Node2D, test_level.gd)
├── Geometry (Node2D)        tường, gờ, platform, sàn
├── Player                   instance player.tscn
├── DescentCamera            instance descent_camera.tscn
└── DebugOverlay             instance debug_overlay.tscn
```

### 3.2. Camera (`descent_camera`)

- `Camera2D`, `@export var target: Node2D`, `@export var look_down_offset: float = 40.0`.
- x cố định ở 320 (giữa phòng). y = `target.global_position.y + look_down_offset`.
- Bật `position_smoothing`. `limit_top = 0`, `limit_bottom = 1080`.
- Chưa có look-ahead theo tốc độ rơi (B-03).

### 3.3. Debug overlay

- `CanvasLayer` + `Label` ở góc trên bên trái, luôn hiện.
- `@export var player: Player`. Nghe `ammo_changed`, `landed`, `died`. Đọc `player.velocity.y` mỗi frame.

```
vy: 312   ammo: 5/8   floor: no
last impact: 480
DEAD (<cause>), nhấn R           ← chỉ hiện khi đã chết
```

### 3.4. Restart

- Action `restart` trong `project.godot`, phím R.
- `test_level.gd`: `_unhandled_input` → nếu `event.is_action_pressed("restart")` thì `get_tree().reload_current_scene()`. Bấm R lúc nào cũng được.

---

## 4. Kiểm tra thủ công

| # | Thao tác | Kết quả đúng |
| :-- | :-- | :-- |
| 1 | Nhấn F5 | Phòng test mở ở 640×360, phóng 2× trong cửa sổ 1280×720, pixel sắc nét |
| 2 | A/D, mũi tên, Space | Chạy có tăng tốc và giảm tốc, nhảy lên được platform |
| 3 | Bước khỏi gờ, rơi xuống khoảng dài | `vy` tăng dần rồi dừng ở 480 |
| 4 | Đang rơi, nhấn J | Mỗi phát `vy` giảm khoảng 160, ammo giảm 1. Giữ J không tự bắn liên tục |
| 5 | Gần như đứng yên trên không, nhấn J liên tục | `vy` không bao giờ nhỏ hơn -60, không leo ngược lên được |
| 6 | Hết ammo, nhấn J | Không bắn, `vy` không đổi |
| 7 | Chạm sàn sau cú rơi dài | `last impact` khoảng 480, ammo nạp lại 8/8 |
| 8 | Đứng trên đất, nhấn J | Không có gì xảy ra |
| 9 | Quan sát đạn | Đạn bay xuống nhanh hơn player, biến mất khi chạm sàn hoặc ra khỏi màn hình |
| 10 | Nhấn R ở bất kỳ lúc nào | Màn tải lại từ đầu |
| 11 | Xem Output | Không có lỗi, không có cảnh báo kiểu dữ liệu |

`die()` chưa có nơi nào gọi tới trong khung, nên được kiểm tra khi B gắn `Health` và `LandingCheck`.

**Hoàn thành khi:** đạt đủ 11 mục, và B hoặc C pull nhánh về, nhấn F5 là chơi được ngay.

---

## 5. Commit và tài liệu

**Thứ tự commit trên `feature/a-core-skeleton`:**

1. Cấu hình (A-00): `project.godot` (resolution, `restart`).
2. Movement (A-01, A-02): `PlayerTuning`, `player.gd` phần di chuyển, `player.tscn`.
3. Weapon và đạn (A-03 đến A-05).
4. Tiếp đất (A-06).
5. Phòng test, camera, overlay, restart (A-07).
6. Tài liệu: README, TDD, kế hoạch nhóm, `skeleton_notes.md`.

**`project.godot`:** chỉ commit phần resolution và action `restart`. Các thay đổi khác đang có trong file (công cụ cá nhân trên máy của A, không có trong repo) chỉ để local.

**Nội dung `docs/skeleton_notes.md`** (giai đoạn 2 của kế hoạch nhóm):

- Cây scene của player và vai trò từng node.
- API công khai (mục 2.5) và hợp đồng `take_hit(damage)`.
- Ý nghĩa từng thông số trong `PlayerTuning` và `WeaponData`.
- Phần nào đã ổn định, phần nào còn chưa chắc, ghi lại từ quá trình dựng khung.

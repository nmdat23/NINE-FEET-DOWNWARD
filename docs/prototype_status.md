# Mechanics Prototype — Trạng thái và kế hoạch

Cập nhật: 23-11-2026. Tài liệu thiết kế: `Nine_Feet_Downward_GDD_v1.0.md`, `Design_Decisions_v1.1.md`, `technical_design.md`.

**Câu hỏi prototype cần trả lời:** vòng lặp "rơi → bắn xuống để diệt quái và hãm tốc → canh để không đáp đất quá nhanh" có vui không? (giả thuyết H-01, H-02)

**Phạm vi:** Design Decisions mục 4. **Ngoài phạm vi:** gem, đồ phá được, shop, Frenzy, điểm, unlock, nhiều vũ khí, nhiều loại quái, ghép chunk, art thật, âm thanh, menu.

---

## 1. Chạy thử

Nhấn F5. Phím: A/D hoặc mũi tên để chạy, Space để nhảy, J để bắn xuống (chỉ khi đang ở trên không), R để chơi lại. Góc trên bên trái là debug overlay.

---

## 2. Những gì đang có

### 2.1. Di chuyển và rơi

`scripts/player/player.gd`, thông số trong `resources/player/player_tuning.tres`.

- Chạy tối đa 150 px/s. Tăng tốc 1200 px/s², buông phím thì giảm tốc 1600 px/s². Air control 900 px/s².
- Nhảy cao khoảng 58 px (khoảng 3,5 tile).
- Trọng lực 980 px/s², tốc độ rơi tối đa 480 px/s (D-01), đạt sau khoảng 0,5 s rơi.
- Khi chạm đất, player phát signal `landed(impact_speed)` với vận tốc dọc ngay trước va chạm. Signal phát đúng một lần mỗi lần tiếp đất. Hiện **chưa có luật nào xử lý** giá trị này.

### 2.2. Bắn xuống, recoil và ammo

`scripts/weapons/weapon_mount.gd`, `scripts/projectiles/player_bullet.gd`, thông số trong `resources/weapons/basic_blaster.tres`.

- J bắn một viên đạn thẳng xuống, chỉ khi đang ở trên không. Giữ J chỉ ra một phát. Cooldown 0,125 s.
- Mỗi phát trừ 160 px/s vào tốc độ rơi (D-03). Bắn liên tục khi gần đứng yên chỉ nhích lên được, tối đa 60 px/s, không leo ngược màn chơi được.
- 8 viên ammo (D-04). Hết ammo thì không bắn. Đáp đất thì nạp đầy.
- Tốc độ đạn là 600 px/s cộng với tốc độ rơi của player lúc bắn, nên đạn luôn bay trước player.
- Đạn tự xoá khi chạm tường hoặc sàn, hoặc khi ra khỏi màn hình. Đạn chạm vật thể nào có hàm `take_hit(damage)` thì gọi hàm đó.

### 2.3. Chết và chơi lại

- `player.die(cause)`: player chuyển màu xám, đứng yên, phát `died(cause)` và `Events.run_ended(cause)`. Gọi nhiều lần vẫn chỉ phát một lần.
- Hiện **chưa có gì gọi `die()`**: chưa có máu, chưa có luật tiếp đất.
- R tải lại màn từ đầu, bấm lúc nào cũng được, kể cả khi đã chết.

### 2.4. Camera

`scenes/camera/descent_camera.tscn`.

- Camera đứng cố định theo trục ngang ở giữa phòng, bám theo player theo trục dọc, lệch xuống 40 px để nhìn thấy phía dưới nhiều hơn. Có làm mượt (smoothing).
- **Vấn đề đã biết:** khi rơi ở 480 px/s, smoothing làm camera trễ sau player khoảng 50 px. Phần nhìn thấy bên dưới player còn khoảng 170 px thay vì khoảng 220 px. Lúc rơi nhanh nhất lại nhìn thấy phía dưới ít nhất.

### 2.5. Debug overlay

`scenes/ui/debug_overlay.tscn`. Hiện vận tốc dọc, ammo, có đang đứng trên đất không, tốc độ lúc tiếp đất gần nhất, và dòng `DEAD (<cause>) - press R` khi player chết.

### 2.6. Phòng test

`scenes/levels/test_level.tscn`. Giếng 640×1080 (3 màn hình):

- Gờ xuất phát → Platform1 → Platform2 → gờ trước cú rơi dài. Đi hết được bằng cách nhảy ở mép từng platform.
- Từ mép trái gờ cuối, rơi khoảng 776 px xuống sàn đáy, đủ để chạm tốc độ tối đa.
- Platform3 ở bên trái để thử rơi ngắn.
- Chưa có quái, chưa có hazard.

### 2.7. Cấu hình project

- Resolution 640×360, phóng 2× trong cửa sổ 1280×720, tile 16×16.
- Input: `move_left`, `move_right`, `jump`, `fire` (J), `pause`, `restart` (R).

---

## 3. Cấu trúc hiện có

### 3.1. Cây scene của player

```
Player (CharacterBody2D)       player.gd — script duy nhất ghi `velocity`
├── Placeholder (Polygon2D)
├── CollisionShape2D
├── WeaponMount (Node2D)       weapon_mount.gd — bắn, ammo, cooldown
├── Health (Node)              trống, chưa có script
└── LandingCheck (Node)        trống, chưa có script
```

Camera và overlay là scene riêng, gắn vào màn chơi, không nằm trong player.

### 3.2. API của Player

| Thành phần | Ý nghĩa |
| :-- | :-- |
| `signal landed(impact_speed: float)` | Vận tốc dọc ngay trước khi chạm đất (px/s, dương là đi xuống) |
| `signal shot_fired` | Mỗi lần bắn thành công |
| `signal ammo_changed(current: int, maximum: int)` | Mỗi lần ammo thay đổi |
| `signal died(cause: StringName)` | Khi player chết |
| `apply_recoil(force: float, max_rise: float)` | Đẩy lên nhưng không bao giờ lên nhanh hơn `max_rise` |
| `bounce(force: float)` | Đặt `velocity.y = -force`, không bị kẹp bởi trần recoil |
| `refill_ammo()` | Nạp đầy ammo |
| `die(cause: StringName)` | Kết thúc run |
| `velocity` | Property có sẵn của engine. Chỉ đọc từ bên ngoài, không ghi |
| `is_dead: bool` | Đã chết hay chưa |

**Quy ước bị bắn:** vật thể nào có hàm `take_hit(damage: int)` trên body hoặc hurtbox `Area2D` thì bị đạn của player bắn trúng.

### 3.3. Thông số

`PlayerTuning` (`resources/player/player_tuning.tres`):

| Thông số | Giá trị | Ý nghĩa |
| :-- | :-- | :-- |
| `run_speed` | 150 | Tốc độ chạy tối đa (px/s) |
| `ground_accel` / `ground_decel` | 1200 / 1600 | Tăng tốc / giảm tốc trên đất (px/s²) |
| `air_accel` | 900 | Air control (px/s²) |
| `gravity` | 980 | px/s² |
| `jump_velocity` | 330 | Vận tốc nhảy |
| `max_fall_speed` | 480 | Tốc độ rơi tối đa (px/s). Không đặt quá khoảng 900 vì dễ xuyên qua platform mỏng |
| `can_fire_on_ground` | false | Cho phép bắn khi đứng trên đất |

`WeaponData` (`resources/weapons/basic_blaster.tres`):

| Thông số | Giá trị | Ý nghĩa |
| :-- | :-- | :-- |
| `damage` | 1 | Sát thương mỗi viên |
| `fire_rate` | 8 | Phát mỗi giây |
| `projectile_speed` | 600 | Tốc độ đạn cơ bản (px/s) |
| `recoil` | 160 | Lực đẩy lên mỗi phát (px/s) |
| `max_recoil_rise` | 60 | Trần vận tốc đi lên khi bắn (px/s) |
| `max_ammo` | 8 | Số đạn |

### 3.4. Physics layers đang dùng

| Đối tượng | Layer | Mask |
| :-- | :-- | :-- |
| Player | `player` | `world`, `breakable` |
| Đạn của player | `player_projectile` | `world`, `enemy`, `breakable` |
| Tường, sàn, platform | `world` | — |

---

## 4. Những gì cần xây dựng thêm

Các mục dưới đây là phần còn thiếu của Mechanics Prototype (Design Decisions mục 4). Làm xong thì chơi thử theo phần 5. Mỗi mục ghi rõ gắn vào chỗ nào trong cấu trúc hiện có.

**Thứ tự làm** (theo phụ thuộc): 4.1 Máu → 4.2 Luật tiếp đất → 4.5 Quái → 4.6 Va chạm gây sát thương (cần 4.1) → 4.7 Stomp (cần 4.2) → 4.3, 4.4, 4.8, 4.9 → 4.10 Màn chơi.

**Đã chốt trước khi viết code** (23-11-2026). Đây là giá trị khởi đầu, sẽ chỉnh qua chơi thử. Đổi thông số nào thì ghi vào nhật ký ở mục 8.

| Câu hỏi | Mục | Đã chốt |
| :-- | :-- | :-- |
| Máu tối đa | 4.1 | **3**, bắt đầu run với 3 máu. Quái chạm vào mất 1 máu, tiếp đất ở mức HURT mất 1 máu. |
| API nhận sát thương, khoảng bất tử nằm ở đâu | 4.1, 4.6 | `HealthComponent.take_damage(amount: int) -> bool`, trả về `false` nếu đang bất tử. Khoảng bất tử nằm **trong `Health`** (`invulnerable_time`: player 1,0 s, quái 0), áp dụng cho mọi sát thương đi qua `take_damage`, kể cả tiếp đất mức HURT. |
| Chữ ký `evaluate_impact`, ai gọi `player.die()` | 4.2, 4.7 | `LandingCheck.evaluate_impact(speed: float) -> Result` với `Result { SAFE, HURT, LETHAL }`. Hàm chỉ tính toán, không có tác dụng phụ. **Player điều phối:** hàm public `resolve_impact(speed)` áp dụng kết quả, signal `landed` và `StompBox` đều gọi hàm này. Chỉ `player.gd` gọi `die()`. |
| Ngưỡng tiếp đất, sát thương khi vượt ngưỡng | 4.2 | `safe_speed = 400`, tương đương rơi tự do khoảng 5 tile. `critical_speed = 460`, khoảng 6,7 tile. `hurt_damage = 1`. Có 3 mode `DAMAGE` / `DEATH` / `TIERED`, mặc định `TIERED`. Bảng luật ở 4.2. |
| Vừa dẫm quái vừa chạm đất trong cùng một frame | 4.7 | **Stomp thắng, chỉ xét một lần.** Mỗi physics frame chỉ xét tiếp đất một lần, lấy tốc độ lớn nhất trong frame đó. Stomp vẫn có đủ hiệu ứng: quái chết, nạp ammo, nảy nếu toggle bật. Cách này không phụ thuộc vào thứ tự Godot phát signal. |

### 4.1. Máu

- **Tạo mới:** `scripts/components/health_component.gd` (`class_name HealthComponent`). Player và quái dùng chung (TDD 5.1).
  - `@export var max_health: int = 3`: máu tối đa, máu lúc bắt đầu bằng giá trị này.
  - `@export var invulnerable_time: float = 1.0`: số giây bất tử sau mỗi lần mất máu. Quái đặt 0.
  - `take_damage(amount: int) -> bool`: trừ máu và trả về `true`. Đang bất tử hoặc đã chết thì không trừ, trả về `false`.
  - Signal: `health_changed(current: int, maximum: int)`, `damaged(amount: int)`, `died`. `died` phát đúng một lần.
- **Gắn vào:** gắn script vào node `Health` có sẵn trong player.
- **Nối trong `player.gd`:** `health.died` gọi `die(&"health")`. `health.health_changed` phát lại thành `Events.player_health_changed` (đã khai báo sẵn trong `Events`) để overlay hiển thị.
- Mức LETHAL ở 4.2 **không đi qua `Health`**: gọi thẳng `die()`, bỏ qua cả máu lẫn khoảng bất tử.

### 4.2. Luật tiếp đất

- **Resource mới:** `scripts/player/landing_rules.gd` (`class_name LandingRules`), file dữ liệu `resources/player/landing_rules.tres`. Không nhét vào `PlayerTuning`.
  - `@export var mode: LandingMode = TIERED`, với `enum LandingMode { DAMAGE, DEATH, TIERED }` (D-02, Q-01).
  - `@export var safe_speed: float = 400.0`
  - `@export var critical_speed: float = 460.0`: chỉ dùng ở mode `TIERED`.
  - `@export var hurt_damage: int = 1`
- **Gắn vào:** node `LandingCheck` trong player, `@export var rules: LandingRules`. Hàm `evaluate_impact(speed: float) -> Result` chỉ tính toán, không có tác dụng phụ. "Vượt ngưỡng" nghĩa là lớn hơn hẳn (`>`).

| Mode | `speed ≤ 400` | `400 < speed ≤ 460` | `speed > 460` |
| :-- | :-- | :-- | :-- |
| `DAMAGE` | SAFE | HURT | HURT |
| `DEATH` | SAFE | LETHAL | LETHAL |
| `TIERED` (mặc định) | SAFE | HURT | LETHAL |

- **Áp dụng kết quả:** hàm public `Player.resolve_impact(speed: float)`. Kết quả HURT thì gọi `health.take_damage(rules.hurt_damage)`, LETHAL thì gọi `die(&"critical_landing")`. Signal `landed` nối vào hàm này. Stomp gọi cùng hàm này (D-06).
- **Mỗi frame chỉ xét một lần:** `resolve_impact` ghi nhớ frame vật lý (`Engine.get_physics_frames()`) và tốc độ đã xét. Nếu trong cùng frame lại được gọi với tốc độ lớn hơn thì chỉ xét phần nâng mức (ví dụ SAFE lên HURT), không trừ máu lần thứ hai.
- **Ràng buộc:** cả hai ngưỡng phải nằm trong khoảng **337 đến 480**.
  - Thấp hơn 480 (D-01), để rơi tự do đủ lâu là chắc chắn vượt ngưỡng.
  - Cao hơn khoảng 337, là tốc độ chạm đất khi nhảy tại chỗ với thông số hiện tại. Thấp hơn mức này thì nhảy thường cũng bị phạt.
  - Đổi `jump_velocity` hoặc `gravity` thì tính lại mốc 337 theo công thức v = √(2·g·h).
- **Tham khảo:** một phát bắn hãm được 160 px/s, nên đang rơi ở 480 mà bắn một phát thì còn 320, tức là an toàn.

### 4.3. Báo hiệu tốc độ nguy hiểm

- **Gắn vào:** một node hiển thị riêng (ví dụ một node con của player, hoặc một phần của overlay). Đọc `player.velocity.y` và so với ngưỡng ở 4.2.
- **Lưu ý:** `player.gd` đang tự đổi màu `Placeholder` khi chết. Nếu báo hiệu cũng đổi màu nhân vật, dùng `modulate` của một node riêng để hai việc không ghi đè lên nhau.
- Không chỉ dựa vào màu sắc (GDD 7.3, 8.6).

### 4.4. Camera nhìn trước theo tốc độ rơi

- **Gắn vào:** `scripts/camera/descent_camera.gd`.
- Độ lệch xuống tăng theo tốc độ rơi (TDD 10, GDD 5.3), đồng thời bù phần trễ do smoothing ở 2.4.
- **Kiểm tra bằng:** khi rơi ở 480 px/s, player phải nằm ở phía trên giữa màn hình.

### 4.5. Quái đi qua lại

- **Tạo mới:** scene trong `scenes/enemies/`. Body hoặc hurtbox đặt ở layer `enemy` và có hàm `take_hit(damage: int)`, như vậy là đạn hiện có bắn trúng được ngay.
- Đi qua lại trên một platform, bị bắn hoặc bị dẫm đều chết (Design Decisions mục 4).
- Dựng theo các component ở TDD 5.1: `HealthComponent`, `Hurtbox`, `StompBox`.

### 4.6. Quái chạm vào player gây sát thương

- `Hitbox` (`Area2D`, mask `player`) trên thân quái phát hiện body của player và gọi `take_damage(1)` trên body đó. Player chuyển lời gọi sang `Health`.
- Khoảng bất tử dùng `invulnerable_time` của `Health` (4.1), `Hitbox` không giữ thời gian chờ riêng.
- Đây là nguồn sát thương thứ hai ngoài tiếp đất. Tài liệu thiết kế không ghi rõ, nhưng cần có thì máu mới có ý nghĩa.

### 4.7. Stomp và nảy

- **Gắn vào:** `StompBox` trên đầu quái, phát hiện player đang rơi xuống từ trên (`velocity.y > 0`).
- **Khi dẫm, làm theo thứ tự:**
  1. Quái chết.
  2. Gọi `player.resolve_impact(player.velocity.y)` (4.2, D-06).
  3. Nếu player chưa chết thì gọi `player.refill_ammo()`.
  4. Nếu toggle nảy đang bật thì gọi `player.bounce(force)`.
- **Thông số:** Resource riêng `StompRules` gồm `bounce_enabled = true` (Q-08) và `bounce_force = 165`, tức khoảng 1/2 lực nhảy.
- **Cùng frame với chạm đất (đã chốt):** stomp thắng. Tiếp đất chỉ được xét một lần, theo quy tắc mỗi frame một lần ở 4.2. Signal `landed` đã ghi tốc độ trước va chạm, nên dù `velocity.y` đã về 0 thì stomp vẫn không làm mất mức phạt. Quái vẫn chết, ammo vẫn được nạp, cú nảy vẫn xảy ra và đưa player rời khỏi mặt đất.
- **Cần thử:** combo dẫm → nảy → bắn → dẫm.

### 4.8. Chế độ bắn và tinh chỉnh vũ khí

- Toggle giữ J để bắn liên tục, thay vì nhấn từng phát (Q-05). Gắn vào chỗ đọc input `fire` trong `player.gd`, thêm một trường bật tắt trong `PlayerTuning` hoặc `WeaponData`.
- Chỉnh số ammo, lực hãm, trần vận tốc đi lên (Q-06) trực tiếp trong `basic_blaster.tres`.

### 4.9. Mở rộng debug overlay

- **Gắn vào:** `scripts/ui/debug_overlay.gd`.
- Thêm máu, ngưỡng tiếp đất, trạng thái các toggle (Q-01, Q-05, Q-08).

### 4.10. Màn chơi thử nghiệm

- Các đoạn rơi ngắn và rơi dài để thử ngưỡng tiếp đất.
- Các đoạn có quái để thử bắn và dẫm.
- Mỗi đoạn là một scene riêng trong `scenes/levels/`, để dễ thay và ghép lại. `test_level.tscn` giữ làm phòng thử nhanh.

---

## 5. Chơi thử và chốt

**Feel session** sau mỗi đợt tính năng lớn: cả nhóm chơi bản trên main, mỗi người nói một điều thấy "sai" và một điều thấy "đã". Trước playtest, cả nhóm đã thử đủ các toggle (Q-01, Q-05, Q-08).

**Playtest:** cho 3–5 người chưa từng chơi, **không giải thích gì**, rồi quan sát xem họ có:

- tự hiểu rằng chỉ bắn xuống được;
- hiểu vì sao mình chết khi đáp đất;
- chủ động bắn để hãm tốc;
- muốn chơi lại.

Ghi thêm: thời gian tới phát bắn trúng đầu tiên, số lần chết do tiếp đất và người chơi có hiểu vì sao không, sát thương đã nhận (GDD 13.3).

**Đầu ra:**

- Câu trả lời cho Q-01, Q-05, Q-06, Q-08 và bộ thông số đã chốt.
- Kết luận: vòng lặp có vui hay không.
- Cập nhật GDD lên v1.1, rồi chuyển sang First Playable.

---

## 6. Cách làm việc

- **Main luôn chạy được.** Mỗi tính năng làm trên một nhánh, chơi thử rồi mới merge.
- **Mỗi lần chỉ đổi một thông số** rồi chơi thử. Thông số quan trọng nào đổi cũng ghi vào nhật ký ở mục 8, commit ghi rõ đổi gì và vì sao, ví dụ `tuning: recoil 120→150, hãm chưa đủ khi rơi dài`.
- **Thông số mới** (luật tiếp đất, quái và stomp) đặt trong Resource riêng, không nhét vào `PlayerTuning`.
- **Kết luận dựa vào playtest**, không dựa vào cảm nhận của người làm ra phần đó.
- **Artist** làm song song: phác silhouette mèo + mech ở 16 / 24 / 32 px để chốt Q-04 cùng resolution, bảng màu và hình dạng placeholder (không chỉ dựa vào màu, GDD 7.3), đề xuất hình ảnh báo hiệu tốc độ nguy hiểm (4.3), thử đưa sprite vào Godot ở nhánh riêng, quan sát playtest.

---

## 7. Vấn đề đã biết

| Vấn đề | Ảnh hưởng | Xử lý ở |
| :-- | :-- | :-- |
| Camera trễ khoảng 50 px khi rơi nhanh | Nhìn thấy phía dưới ít hơn thiết kế đúng lúc cần nhất | 4.4 |
| Đạn sinh ra ngoài màn hình mà không chạm gì thì không tự xoá | Chỉ xảy ra khi đặt player ra ngoài vùng camera. Chơi bình thường không gặp | Theo dõi, chưa cần sửa |
| Các thông số chưa qua chơi thử | Mới kiểm tra bằng số đo, chưa có đánh giá về cảm giác | Phần 5 |

---

## 8. Nhật ký tuning

| Ngày | Thông số | Cũ → mới | Lý do / cảm nhận |
| :-- | :-- | :-- | :-- |
| | | | |

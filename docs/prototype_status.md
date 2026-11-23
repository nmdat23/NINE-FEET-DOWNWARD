# Mechanics Prototype — Trạng thái và kế hoạch

Cập nhật: 23-11-2026. Tài liệu thiết kế: `Nine_Feet_Downward_GDD_v1.0.md`, `Design_Decisions_v1.1.md`, `technical_design.md`.

**Câu hỏi prototype cần trả lời:** vòng lặp "rơi → bắn xuống để diệt quái và hãm tốc → canh để không đáp đất quá nhanh" có vui không? (giả thuyết H-01, H-02)

**Phạm vi:** Design Decisions mục 4. **Ngoài phạm vi:** gem, đồ phá được, shop, Frenzy, điểm, unlock, nhiều vũ khí, nhiều loại quái, ghép chunk ngẫu nhiên, art thật, âm thanh, menu.

**Trạng thái:** đã xây xong toàn bộ phạm vi (mục 4 bản trước, nhánh `feature/mechanics-prototype`). Bước tiếp theo là feel session và playtest (mục 8).

---

## 1. Chạy thử

- **F5** mở `scenes/levels/prototype_level.tscn`, màn grey-box gồm 3 đoạn (mục 3).
- **F6** trên `scenes/levels/test_level.tscn` mở phòng thử nhanh. Phòng này chỉ để thử cơ chế, không dùng để playtest: đi bộ khỏi gờ xuất phát là rơi thẳng xuống đáy và chết.
- Phím: A/D hoặc mũi tên để chạy, Space để nhảy, J để bắn xuống (chỉ khi đang ở trên không), R để chơi lại.
- **Debug overlay** ở góc trên bên trái hiện: tốc độ rơi, ammo, máu, có đang đứng trên đất không, tốc độ lần chạm đất gần nhất, luật tiếp đất và các toggle đang dùng.
- **Test tự động:** xem README, mục "Running Tests". Nên chạy trước khi tạo PR.

> **Sau khi pull code có `class_name` mới, hãy chọn Project → Reload Current Project.** Nếu không, editor có thể ghi đè file cache danh sách class bằng bản cũ, và game sẽ báo `Could not find type ...` rồi không chạy, dù code không có lỗi gì.

---

## 2. Luật chơi hiện có

### 2.1. Di chuyển và rơi

`scripts/player/player.gd`, thông số trong `resources/player/player_tuning.tres`.

- Chạy tối đa 150 px/s. Tăng tốc 1200 px/s², buông phím thì giảm tốc 1600 px/s². Air control 900 px/s².
- Nhảy cao khoảng 58 px (khoảng 3,5 tile). Nhảy tại chỗ rồi rơi về chạm đất ở khoảng 337 px/s.
- Trọng lực 980 px/s², tốc độ rơi tối đa 480 px/s (D-01), đạt được sau khoảng 118 px rơi tự do.

### 2.2. Bắn xuống, recoil và ammo

`scripts/weapons/weapon_mount.gd`, `scripts/projectiles/player_bullet.gd`, thông số trong `resources/weapons/basic_blaster.tres`.

- J bắn một viên đạn thẳng xuống, chỉ khi đang ở trên không. Mặc định mỗi lần nhấn ra một phát. Bật `hold_to_fire` (mục 4) thì giữ J để bắn liên tục, tối đa 8 phát mỗi giây.
- Mỗi phát hãm 160 px/s tốc độ rơi (D-03). Bắn khi gần đứng yên chỉ làm player lơ lửng hoặc nhích lên, tối đa 60 px/s.
- 8 viên ammo (D-04), nạp đầy khi đáp đất hoặc khi dẫm quái.
- Tốc độ đạn là 600 px/s cộng với tốc độ rơi lúc bắn. Đạn gọi `take_hit(damage)` lên vật thể nó chạm vào.

### 2.3. Máu

`scripts/components/health_component.gd`, gắn vào node `Health` của player.

- **3 máu.** Sau mỗi lần mất máu, player **bất tử 1 giây** và nhấp nháy 10 lần mỗi giây.
- Máu về 0 thì chết với lý do `health`.

### 2.4. Luật tiếp đất

`scripts/player/landing_check.gd`, thông số trong `resources/player/landing_rules.tres`.

| Mode | `≤ 400` | `401–460` | `> 460` |
| :-- | :-- | :-- | :-- |
| `DAMAGE` | an toàn | mất 1 máu | mất 1 máu |
| `DEATH` | an toàn | chết | chết |
| **`TIERED`** (mặc định) | an toàn | mất 1 máu | chết |

- Đơn vị là px/s, tốc độ đo ngay trước khi chạm đất. "Vượt ngưỡng" nghĩa là lớn hơn hẳn.
- Chết vì tiếp đất có lý do `critical_landing`. Mức chết bỏ qua cả máu lẫn khoảng bất tử.
- Đổi ra độ cao rơi tự do: **dưới 81 px là an toàn, 82–108 px là mất máu, trên 108 px là chết** nếu không bắn hãm.
- Đang rơi ở 480 mà bắn một phát thì còn 320, tức là an toàn, nhưng tốc độ sẽ tăng lại trên quãng rơi còn lại.
- **Ràng buộc:** hai ngưỡng phải nằm trong khoảng **337 đến 480**. Thấp hơn 337 thì nhảy thường cũng bị phạt. Cao hơn 480 thì không bao giờ bị phạt. Nếu đổi `gravity` hoặc `jump_velocity` thì tính lại mốc 337 theo công thức v = √(2·g·h).

### 2.5. Báo hiệu tốc độ nguy hiểm

`scripts/player/danger_indicator.gd`, node `DangerIndicator` trên đầu player.

- Khi đang ở trên không, báo hiệu cho biết điều gì sẽ xảy ra nếu chạm đất ngay lúc đó.
- Mức mất máu: **1 tam giác vàng**, nhấp nháy chậm (4 Hz). Mức chết: **2 tam giác đỏ**, nhấp nháy nhanh (10 Hz). Ý nghĩa nằm ở số lượng và tốc độ nhấp nháy, không chỉ ở màu (GDD 7.3).
- Báo hiệu tắt khi đứng trên đất hoặc đã chết.

### 2.6. Quái đi qua lại

`scenes/enemies/patrol_enemy.tscn`.

- Đi qua lại quanh vị trí được đặt, 40 px/s, quay đầu sau `patrol_distance` px mỗi bên.
- **1 viên đạn** là chết.
- Chạm vào thân quái thì player mất 1 máu. Đứng chồng lên quái thì cứ khoảng 1 giây lại mất thêm 1 máu (do khoảng bất tử).
- Placeholder là hình mái vòm màu đỏ, khác cả màu lẫn hình dạng so với player.

### 2.7. Dẫm quái và nảy

`scripts/components/stomp_box.gd`, thông số trong `resources/enemies/stomp_rules.tres`.

- Rơi xuống đầu quái (đang đi xuống, không phải nhảy lên xuyên qua thân) thì tính là dẫm. Thứ tự xử lý:
  1. quái chết;
  2. cú dẫm được xét như một lần tiếp đất (D-06), nên **dẫm khi đang rơi quá nhanh vẫn mất máu hoặc chết**;
  3. nếu còn sống thì ammo được nạp đầy;
  4. nếu toggle nảy đang bật thì player nảy lên với lực 165 (cao khoảng 14 px).
- Dẫm quái và chạm sàn trong cùng một lúc chỉ bị xét **một lần**. Các va chạm cách nhau không quá 1 physics frame được gộp lại và lấy mức nặng nhất.

### 2.8. Camera

`scripts/camera/descent_camera.gd`.

- Camera đứng cố định theo trục ngang, bám theo player theo trục dọc.
- Độ lệch xuống là `40 + tốc độ rơi × 0,25` px. Khi rơi ở 480 px/s, player nằm cao hơn tâm màn hình khoảng 100 px và **nhìn thấy khoảng 272 px phía dưới chân** (trước đây khoảng 170 px).
- Khi bắn hãm, camera chậm lại rồi tăng tốc dần, không bị giật ngược lên.

### 2.9. Chết và chơi lại

- Player chết thì chuyển màu xám, đứng yên, overlay hiện `DEAD (<lý do>) - press R`. Lý do là `health` hoặc `critical_landing`.
- R tải lại màn từ đầu, bấm lúc nào cũng được.

---

## 3. Màn chơi grey-box

`scenes/levels/prototype_level.tscn` ghép 3 đoạn trong `scenes/levels/sections/`, xếp chồng từ trên xuống. Các đoạn được dời xuống 96 px để player không bị overlay che lúc xuất phát.

| Đoạn | Dạy gì | Nội dung |
| :-- | :-- | :-- |
| **Drops** | Rơi ngắn, rơi dài, bắn hãm | Các bậc rơi 48, 64, 80 px (an toàn), rồi 96 px (mất máu nếu không bắn), rồi một cú rơi 352 px bắt buộc phải bắn hãm |
| **Enemies** | Bắn và dẫm | 5 quái. P1 và P2 cách nhau 80 px, mỗi platform có một quái. Rơi 224 px xuống P3 có 2 quái: dẫm khi chưa hãm tốc thì vẫn chết |
| **Finale** | Kết hợp | 3 gờ có quái, rơi 144–208 px, kết thúc bằng sàn có chữ `END - press R to play again` |

Đã chơi thử bằng script qua cả màn: đi bộ trúng từng bậc ở đoạn Drops, mất máu đúng ở bậc 96 px, chết ở cú rơi dài nếu không bắn, sống nếu bắn hãm, và đi qua lỗ sang đoạn sau thì luôn an toàn.

---

## 4. Toggle cần thử trước playtest

| Câu hỏi | Toggle | File | Mặc định |
| :-- | :-- | :-- | :-- |
| Q-01: tiếp đất mạnh thì mất máu hay chết? | `mode` = DAMAGE / DEATH / TIERED | `resources/player/landing_rules.tres` | TIERED |
| Q-05: giữ J để bắn liên tục, hay nhấn từng phát? | `hold_to_fire` | `resources/player/player_tuning.tres` | tắt |
| Q-08: có nảy lên sau khi dẫm không, nảy cao bao nhiêu? | `bounce_enabled`, `bounce_force` | `resources/enemies/stomp_rules.tres` | bật, 165 |
| Q-06: số ammo, lực hãm, trần vận tốc đi lên | `max_ammo`, `recoil`, `max_recoil_rise` | `resources/weapons/basic_blaster.tres` | 8, 160, 60 |

**Cách đổi:** chọn file `.tres` trong FileSystem, sửa trong Inspector, lưu rồi chạy lại game. Overlay luôn hiện cấu hình đang dùng, nên khi ghi chép playtest hãy chụp hoặc ghi lại hai dòng cuối của overlay.

---

## 5. Cấu trúc code

### 5.1. Cây scene

```
Player (CharacterBody2D)        player.gd: script duy nhất ghi velocity và gọi die()
├── Placeholder (Polygon2D)
├── CollisionShape2D
├── WeaponMount (Node2D)        weapon_mount.gd: bắn, ammo, cooldown
├── Health (Node)               health_component.gd: 3 máu, bất tử 1 s
├── LandingCheck (Node)         landing_check.gd: chỉ tính SAFE / HURT / LETHAL
└── DangerIndicator (Node2D)    danger_indicator.gd: 1 hoặc 2 tam giác

PatrolEnemy (Node2D)            patrol_enemy.gd: đi qua lại, xét stomp trước khi gây sát thương
├── Placeholder (Polygon2D)
├── Health (Node)               health_component.gd: 1 máu, không bất tử
├── Hurtbox (Area2D)            nhận đạn, chuyển sát thương sang Health
├── Hitbox (Area2D)             gây sát thương cho player khi chạm
└── StompBox (Area2D)           phát hiện và xử lý cú dẫm

PrototypeLevel (Node2D)         test_level.gd: R để chơi lại
├── Headroom                    hai đoạn tường ngắn phía trên đoạn đầu
├── Sections                    Drops, Enemies, Finale (dời xuống 96 px)
├── Player
├── DescentCamera               limit_bottom = 2240
└── DebugOverlay
```

### 5.2. API của Player

| Thành phần | Ý nghĩa |
| :-- | :-- |
| `signal landed(impact_speed: float)` | Vận tốc dọc ngay trước khi chạm đất (px/s, dương là đi xuống) |
| `signal shot_fired` | Mỗi lần bắn thành công |
| `signal ammo_changed(current: int, maximum: int)` | Mỗi lần ammo thay đổi |
| `signal died(cause: StringName)` | Khi player chết: `health` hoặc `critical_landing` |
| `take_damage(amount: int) -> bool` | Trừ máu qua `Health`. Trả về `false` nếu đã chết hoặc đang bất tử |
| `resolve_impact(speed: float) -> LandingCheck.Result` | Xét một lần chạm (đáp đất hoặc dẫm) và áp dụng kết quả. Các lần chạm cách nhau không quá 1 frame được tính một lần |
| `stomp_speed() -> float` | Tốc độ dùng để xét stomp. Nhớ tốc độ chạm đất trong 1 frame, vì lúc chạm đất `velocity.y` đã về 0 |
| `apply_recoil(force: float, max_rise: float)` | Đẩy lên nhưng không bao giờ đi lên nhanh hơn `max_rise` |
| `bounce(force: float)` | Đặt `velocity.y = -force`. Không làm gì khi đã chết |
| `refill_ammo()` | Nạp đầy ammo |
| `die(cause: StringName)` | Kết thúc run. Gọi nhiều lần vẫn chỉ có tác dụng một lần |
| `health: HealthComponent` | Chỉ đọc: `current`, `max_health`, `is_invulnerable()` |
| `last_fall_speed: float` | Chỉ đọc. `velocity.y` ngay trước lần `move_and_slide()` gần nhất |
| `velocity`, `is_dead` | Chỉ đọc từ bên ngoài |
| `IMPACT_MERGE_FRAMES = 1` | Va chạm cách nhau không quá 1 frame tính là một |

Player phát `Events.player_health_changed(current, maximum)` mỗi khi máu thay đổi.

### 5.3. Component dùng chung (`scripts/components/`)

| Component | Vai trò | Cách dùng |
| :-- | :-- | :-- |
| `HealthComponent` | Giữ máu và khoảng bất tử | `max_health`, `invulnerable_time`. `take_damage(n) -> bool`. Signal `health_changed`, `damaged`, `died` (phát một lần) |
| `Hurtbox` | Nhận đạn của player | Layer `enemy`. Gán `health`. Đạn gọi `take_hit(damage)` |
| `Hitbox` | Gây sát thương khi chạm | Mask `player`. Chủ sở hữu gọi `hit_overlapping()` mỗi physics frame |
| `StompBox` | Cho phép dẫm | Mask `player`. Gán `rules` (`StompRules`). Chủ sở hữu gọi `try_stomp()` **trước** `hit_overlapping()`, trả về `true` thì chủ sở hữu chết |

### 5.4. Thông số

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
| `hold_to_fire` | false | Q-05: giữ J để bắn liên tục |

`WeaponData` (`resources/weapons/basic_blaster.tres`):

| Thông số | Giá trị | Ý nghĩa |
| :-- | :-- | :-- |
| `damage` | 1 | Sát thương mỗi viên |
| `fire_rate` | 8 | Phát mỗi giây |
| `projectile_speed` | 600 | Tốc độ đạn cơ bản (px/s) |
| `recoil` | 160 | Lực hãm mỗi phát (px/s) |
| `max_recoil_rise` | 60 | Trần vận tốc đi lên khi bắn (px/s) |
| `max_ammo` | 8 | Số đạn |

`LandingRules` (`resources/player/landing_rules.tres`):

| Thông số | Giá trị | Ý nghĩa |
| :-- | :-- | :-- |
| `mode` | TIERED | DAMAGE / DEATH / TIERED (Q-01) |
| `safe_speed` | 400 | Chạm đất nhanh hơn mức này thì bị phạt |
| `critical_speed` | 460 | Chỉ dùng ở TIERED: nhanh hơn mức này thì chết |
| `hurt_damage` | 1 | Số máu mất khi tiếp đất mạnh |

`StompRules` (`resources/enemies/stomp_rules.tres`):

| Thông số | Giá trị | Ý nghĩa |
| :-- | :-- | :-- |
| `bounce_enabled` | true | Q-08: có nảy lên sau khi dẫm không |
| `bounce_force` | 165 | Vận tốc nảy lên (px/s), khoảng 1/2 lực nhảy |

Các thông số khác:

| Ở đâu | Thông số | Giá trị |
| :-- | :-- | :-- |
| `Health` trong `player.tscn` | `max_health`, `invulnerable_time` | 3, 1,0 s |
| `PatrolEnemy` | `speed`, `patrol_distance` | 40 px/s, chỉnh theo từng quái |
| `Hitbox` của quái | `damage` | 1 |
| `DescentCamera` | `look_down_offset`, `look_ahead_time` | 40 px, 0,25 s |

### 5.5. Physics layers đang dùng

| Đối tượng | Layer | Mask |
| :-- | :-- | :-- |
| Player | `player` | `world`, `breakable` |
| Đạn của player | `player_projectile` | `world`, `enemy`, `breakable` |
| Tường, sàn, platform (`Block`) | `world` | — |
| `Hurtbox` của quái | `enemy` | — |
| `Hitbox`, `StompBox` của quái | — | `player` |

---

## 6. Hướng dẫn làm tiếp

### 6.1. Viết code

- **Chỉ `player.gd` được ghi `velocity` và gọi `die()`.** Muốn gây sát thương cho player thì gọi `player.take_damage(n)`. Muốn xét một cú chạm thì gọi `player.resolve_impact(speed)`.
- **Làm quái mới bằng cách ghép component** ở mục 5.3. Trong `_physics_process` của quái, gọi `try_stomp()` trước `hit_overlapping()`.
- **Thông số mới đặt trong Resource riêng**, không đặt vào `PlayerTuning` (trừ thông số về cách điều khiển).
- **Viết test** trong `tests/unit/test_<tên>.gd`, kế thừa `TestCase`.

### 6.2. Dựng màn

- **Dùng node `Block`** (`scripts/levels/block.gd`): thêm một `StaticBody2D`, gắn script này, chỉnh `size` trong Inspector. Khối hiện đúng hình ngay trong editor. Hình và collision được tạo bằng code nên file màn chỉ lưu vị trí và kích thước.
- **Mỗi đoạn màn rộng 640, cao 720:**
  - platform vào ở `x 16..160`, mặt trên tại `y = 16`;
  - sàn ra (trừ đoạn cuối) ở `x 96..624`, mặt trên tại `y = 656`, chừa lỗ ra ở `x 16..96` bên trái;
  - theo quy ước này, rơi từ đoạn trước sang đoạn sau là 80 px, luôn an toàn.
- **Tâm khối** = (mép trái + rộng/2, mặt trên + 8).
- **Quái không va chạm với tường hay sàn.** Đặt quái bằng tay, tâm cao hơn mặt platform 8 px, và chọn `patrol_distance` sao cho quái không đi ra khỏi platform.

---

## 7. Quyết định đã chốt trước khi viết code

Chốt ngày 23-11-2026. Đây là giá trị khởi đầu, sẽ chỉnh qua chơi thử. Thông số nào đổi thì ghi vào nhật ký ở mục 10.

| Câu hỏi | Đã chốt |
| :-- | :-- |
| Máu tối đa | **3**. Quái chạm vào mất 1 máu, tiếp đất mạnh mất 1 máu |
| API nhận sát thương, khoảng bất tử nằm ở đâu | `HealthComponent.take_damage(amount) -> bool`. Khoảng bất tử nằm **trong `Health`** (player 1,0 s, quái 0) và áp dụng cho mọi sát thương đi qua `take_damage` |
| Chữ ký `evaluate_impact`, ai gọi `die()` | `LandingCheck.evaluate_impact(speed) -> Result { SAFE, HURT, LETHAL }`, chỉ tính toán. **Player điều phối** qua `resolve_impact(speed)`. Chỉ `player.gd` gọi `die()` |
| Ngưỡng tiếp đất | `safe_speed = 400`, `critical_speed = 460`, `hurt_damage = 1`. 3 mode, mặc định TIERED |
| Vừa dẫm quái vừa chạm đất cùng lúc | **Stomp thắng, chỉ xét một lần.** Các lần chạm cách nhau không quá 1 frame được gộp, lấy mức nặng nhất. Quái vẫn chết, ammo vẫn được nạp, cú nảy vẫn xảy ra |

---

## 8. Chơi thử và chốt

**Feel session:** cả nhóm chơi bản mới nhất, thử đủ các toggle ở mục 4, mỗi người nói một điều thấy "sai" và một điều thấy "đã".

**Playtest:** cho 3–5 người chưa từng chơi, **không giải thích gì**, rồi quan sát xem họ có:

- tự hiểu rằng chỉ bắn xuống được;
- hiểu vì sao mình chết khi đáp đất;
- chủ động bắn để hãm tốc;
- muốn chơi lại.

Ghi thêm: thời gian tới phát bắn trúng đầu tiên, số lần chết do tiếp đất và người chơi có hiểu vì sao không, sát thương đã nhận (GDD 13.3).

**Những điểm cần quan sát thêm.** Đây là các điều ghi nhận được lúc kiểm tra. Chúng không phải lỗi, nhưng có thể ảnh hưởng tới cảm giác chơi:

1. **Tam giác báo hiệu khá nhỏ** (6×5 px). Khi rơi nhanh, người chơi có để ý tới nó không?
2. **Bắn hãm ngay trên đầu quái thì đạn giết quái trước khi kịp dẫm.** Muốn hãm rồi dẫm thì phải lệch sang ngang 10–14 px so với quái. Người chơi có dùng được combo "dẫm để nạp ammo" không, hay hầu như chỉ bắn?
3. **Rất dễ đáp ngay cạnh quái và bị đụng.** Nhảy tại chỗ cũng bị đụng tiếp, vì lúc nhảy lên xuyên qua thân quái thì không tính là dẫm. Người chơi mới có thấy bất công không?

**Đầu ra:**

- Câu trả lời cho Q-01, Q-05, Q-06, Q-08 và bộ thông số đã chốt.
- Kết luận: vòng lặp có vui hay không.
- Cập nhật GDD lên v1.1, rồi chuyển sang First Playable.

---

## 9. Cách làm việc

- **Main luôn chạy được.** Mỗi tính năng làm trên một nhánh, chạy test và chơi thử rồi mới merge.
- **Mỗi lần chỉ đổi một thông số** rồi chơi thử. Thông số quan trọng nào đổi cũng ghi vào nhật ký ở mục 10, commit ghi rõ đổi gì và vì sao, ví dụ `tuning: recoil 120→150, hãm chưa đủ khi rơi dài`.
- **Kết luận dựa vào playtest**, không dựa vào cảm nhận của người làm ra phần đó.
- **Artist** làm song song: phác silhouette mèo + mech ở 16 / 24 / 32 px để chốt Q-04 cùng resolution, bảng màu và hình dạng placeholder (không chỉ dựa vào màu, GDD 7.3), đề xuất hình ảnh báo hiệu tốc độ nguy hiểm thay cho các tam giác (mục 2.5), thử đưa sprite vào Godot ở nhánh riêng, quan sát playtest.

---

## 10. Vấn đề đã biết

| Vấn đề | Ảnh hưởng | Xử lý |
| :-- | :-- | :-- |
| Editor không tự cập nhật danh sách class sau khi pull hoặc thêm `class_name` | Game không chạy, báo `Could not find type ...` | Project → Reload Current Project |
| Quái không có va chạm vật lý | Đặt sai vị trí hoặc `patrol_distance` quá lớn thì quái đi ra khỏi platform | Kiểm tra khi dựng màn |
| Đạn bắn ra ngoài màn hình mà không chạm gì thì không tự xoá | Chỉ xảy ra khi đặt player ra ngoài vùng camera. Chơi bình thường không gặp | Theo dõi, chưa cần sửa |
| Các thông số chưa qua chơi thử thật | Mới kiểm tra bằng số đo, chưa có đánh giá về cảm giác | Mục 8 |

---

## 11. Nhật ký tuning

| Ngày | Thông số | Cũ → mới | Lý do / cảm nhận |
| :-- | :-- | :-- | :-- |
| | | | |

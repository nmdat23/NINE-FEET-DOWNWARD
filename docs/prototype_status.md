# Mechanics Prototype — Trạng thái và kế hoạch

Cập nhật: 23-11-2026. Tài liệu thiết kế: `Nine_Feet_Downward_GDD_v1.0.md`, `Design_Decisions_v1.1.md`, `technical_design.md`.

**Câu hỏi prototype cần trả lời:** vòng lặp "rơi → bắn xuống để diệt quái và hãm tốc → canh để không đáp đất quá nhanh" có vui không? (giả thuyết H-01, H-02)

**Phạm vi:** Design Decisions mục 4. **Ngoài phạm vi:** gem, đồ phá được, shop, Frenzy, điểm, unlock, nhiều vũ khí, nhiều loại quái, ghép chunk ngẫu nhiên, art thật, âm thanh, menu.

**Trạng thái:** đã xây xong toàn bộ phạm vi trên nhánh `feature/mechanics-prototype`. Bước tiếp theo là feel session của cả nhóm (mục 8).

---

## 1. Chạy thử

- **F5** mở `scenes/levels/prototype_level.tscn`, màn grey-box gồm 3 đoạn (mục 3).
- **F6** trên `scenes/levels/test_level.tscn` mở phòng thử nhanh. Phòng này chỉ để thử cơ chế, không dùng cho feel session: đi bộ khỏi gờ xuất phát là rơi thẳng xuống đáy và chết.
- Phím: A/D hoặc mũi tên để chạy, Space để nhảy, J để bắn xuống (chỉ khi đang ở trên không), R để chơi lại.
- **Debug overlay** ở góc trên bên trái hiện: tốc độ rơi, ammo, máu, có đang đứng trên đất không, tốc độ lần chạm đất gần nhất, luật tiếp đất và các toggle đang dùng.
- **Test tự động:** xem README, mục "Running Tests". Nên chạy trước khi tạo PR.

> **Sau khi pull code có `class_name` mới, hãy chọn Project → Reload Current Project.** Nếu không, editor có thể ghi đè file cache danh sách class bằng bản cũ, và game sẽ báo `Could not find type ...` rồi không chạy, dù code không có lỗi gì.

---

## 2. Luật chơi hiện có

Mục này mô tả hành vi. Giá trị thông số nằm ở mục 5.4. Các con số suy ra (độ cao, tầm nhìn) tính theo giá trị hiện tại.

### 2.1. Di chuyển và rơi

`scripts/player/player.gd`, thông số trong `resources/player/player_tuning.tres`.

- Nhảy cao khoảng 58 px (khoảng 3,5 tile). Nhảy tại chỗ rồi rơi về chạm đất ở khoảng 337 px/s.
- Tốc độ rơi bị giới hạn ở `max_fall_speed` (D-01), đạt được sau khoảng 118 px rơi tự do.

### 2.2. Bắn xuống, recoil và ammo

`scripts/weapons/weapon_mount.gd`, `scripts/projectiles/player_bullet.gd`, thông số trong `resources/weapons/basic_blaster.tres`.

- J bắn một viên đạn thẳng xuống, chỉ khi đang ở trên không. Mặc định mỗi lần nhấn ra một phát. Bật `hold_to_fire` (mục 4) thì giữ J để bắn liên tục theo `fire_rate`.
- Mỗi phát hãm `recoil` tốc độ rơi (D-03). Bắn khi gần đứng yên chỉ làm player lơ lửng hoặc nhích lên, không nhanh hơn `max_recoil_rise`.
- Ammo (D-04) nạp đầy khi đáp đất hoặc khi dẫm quái.
- Tốc độ đạn là `projectile_speed` cộng với tốc độ rơi lúc bắn. Đạn gọi `take_hit(damage)` lên vật thể nó chạm vào.

### 2.3. Máu

`scripts/components/health_component.gd`, gắn vào node `Health` của player.

- Sau mỗi lần mất máu, player bất tử trong `invulnerable_time` và nhấp nháy 10 lần mỗi giây.
- Máu về 0 thì chết với lý do `health`.

### 2.4. Luật tiếp đất

`scripts/player/landing_check.gd`, thông số trong `resources/player/landing_rules.tres`.

| Mode | `≤ safe_speed` | đến `critical_speed` | `> critical_speed` |
| :-- | :-- | :-- | :-- |
| `DAMAGE` | an toàn | mất máu | mất máu |
| `DEATH` | an toàn | chết | chết |
| **`TIERED`** (mặc định) | an toàn | mất máu | chết |

- Tốc độ đo ngay trước khi chạm đất. "Vượt ngưỡng" nghĩa là lớn hơn hẳn.
- Chết vì tiếp đất có lý do `critical_landing`. Mức chết bỏ qua cả máu lẫn khoảng bất tử.
- Đổi ra độ cao rơi tự do: **dưới 81 px là an toàn, 82–108 px là mất máu, trên 108 px là chết** nếu không bắn hãm.
- Đang rơi ở tốc độ tối đa mà bắn một phát thì còn 320, tức là an toàn, nhưng tốc độ sẽ tăng lại trên quãng rơi còn lại.
- **Ràng buộc:** hai ngưỡng phải nằm trong khoảng **337 đến `max_fall_speed`**. Thấp hơn 337 thì nhảy thường cũng bị phạt. Cao hơn `max_fall_speed` thì không bao giờ bị phạt. Nếu đổi `gravity` hoặc `jump_velocity` thì tính lại mốc 337 theo công thức v = √(2·g·h).

### 2.5. Báo hiệu tốc độ nguy hiểm

`scripts/player/danger_indicator.gd`, node `DangerIndicator` trên đầu player.

- Khi đang ở trên không, báo hiệu cho biết điều gì sẽ xảy ra nếu chạm đất ngay lúc đó.
- Mức mất máu: **1 tam giác vàng**, nhấp nháy chậm (4 Hz). Mức chết: **2 tam giác đỏ**, nhấp nháy nhanh (10 Hz). Ý nghĩa nằm ở số lượng và tốc độ nhấp nháy, không chỉ ở màu (GDD 7.3).
- Báo hiệu tắt khi đứng trên đất hoặc đã chết.

### 2.6. Quái đi qua lại

`scenes/enemies/patrol_enemy.tscn`.

- Đi qua lại quanh vị trí được đặt, quay đầu sau `patrol_distance` px mỗi bên.
- **1 viên đạn** là chết.
- Chạm vào thân quái thì player mất máu. Đứng chồng lên quái thì cứ hết khoảng bất tử lại mất thêm.
- Placeholder là hình mái vòm màu đỏ, khác cả màu lẫn hình dạng so với player.

### 2.7. Dẫm quái và nảy

`scripts/components/stomp_box.gd`, thông số trong `resources/enemies/stomp_rules.tres`.

- Rơi xuống đầu quái (đang đi xuống, không phải nhảy lên xuyên qua thân) thì tính là dẫm. Thứ tự xử lý:
  1. quái chết;
  2. cú dẫm được xét như một lần tiếp đất (D-06), nên **dẫm khi đang rơi quá nhanh vẫn mất máu hoặc chết**;
  3. nếu còn sống thì ammo được nạp đầy;
  4. nếu `bounce_enabled` thì player nảy lên với lực `bounce_force` (hiện cao khoảng 14 px).
- Dẫm quái và chạm sàn trong cùng một lúc chỉ bị xét **một lần**. Các va chạm cách nhau không quá 1 physics frame được gộp lại và lấy mức nặng nhất.

### 2.8. Camera

`scripts/camera/descent_camera.gd`.

- Camera đứng cố định theo trục ngang, bám theo player theo trục dọc.
- Độ lệch xuống là `look_down_offset + tốc độ rơi × look_ahead_time`. Khi rơi ở tốc độ tối đa, player nằm cao hơn tâm màn hình khoảng 100 px và **nhìn thấy khoảng 272 px phía dưới chân**.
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

---

## 4. Toggle cần thử trong feel session

| Câu hỏi | Toggle | File |
| :-- | :-- | :-- |
| Q-01: tiếp đất mạnh thì mất máu hay chết? | `mode` = DAMAGE / DEATH / TIERED | `resources/player/landing_rules.tres` |
| Q-05: giữ J để bắn liên tục, hay nhấn từng phát? | `hold_to_fire` | `resources/player/player_tuning.tres` |
| Q-08: có nảy lên sau khi dẫm không, nảy cao bao nhiêu? | `bounce_enabled`, `bounce_force` | `resources/enemies/stomp_rules.tres` |
| Q-06: số ammo, lực hãm, trần vận tốc đi lên | `max_ammo`, `recoil`, `max_recoil_rise` | `resources/weapons/basic_blaster.tres` |

**Cách đổi:** chọn file `.tres` trong FileSystem, sửa trong Inspector, lưu rồi chạy lại game. Overlay luôn hiện cấu hình đang dùng, nên khi ghi nhận xét hãy chụp hoặc ghi lại hai dòng cuối của overlay.

---

## 5. Cấu trúc code

### 5.1. Cây scene

```
Player (CharacterBody2D)        player.gd: di chuyển, điều phối sát thương và tiếp đất
├── Placeholder (Polygon2D)
├── CollisionShape2D
├── WeaponMount (Node2D)        weapon_mount.gd: bắn, ammo, cooldown
├── Health (Node)               health_component.gd: máu, bất tử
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

Chỉ liệt kê phần mà quái hoặc màn mới cần dùng. Chi tiết khác xem docstring trong `player.gd`.

| Thành phần | Ý nghĩa |
| :-- | :-- |
| `signal landed(impact_speed: float)` | Vận tốc dọc ngay trước khi chạm đất (px/s, dương là đi xuống) |
| `signal shot_fired` | Mỗi lần bắn thành công |
| `signal ammo_changed(current: int, maximum: int)` | Mỗi lần ammo thay đổi |
| `signal died(cause: StringName)` | Khi player chết: `health` hoặc `critical_landing` |
| `take_damage(amount: int) -> bool` | Trừ máu qua `Health`. Trả về `false` nếu đã chết hoặc đang bất tử |
| `resolve_impact(speed: float) -> LandingCheck.Result` | Xét một lần chạm (đáp đất hoặc dẫm) và áp dụng kết quả |
| `apply_recoil(force: float, max_rise: float)` | Đẩy lên nhưng không bao giờ đi lên nhanh hơn `max_rise` |
| `bounce(force: float)` | Đặt `velocity.y = -force`. Không làm gì khi đã chết |
| `refill_ammo()` | Nạp đầy ammo |
| `die(cause: StringName)` | Kết thúc run. Gọi nhiều lần vẫn chỉ có tác dụng một lần |
| `health`, `velocity`, `is_dead` | Chỉ đọc từ bên ngoài |

Player phát `Events.player_health_changed(current, maximum)` mỗi khi máu thay đổi.

### 5.3. Component dùng chung (`scripts/components/`)

| Component | Vai trò | Cách dùng |
| :-- | :-- | :-- |
| `HealthComponent` | Giữ máu và khoảng bất tử | `max_health`, `invulnerable_time`. `take_damage(n) -> bool`. Signal `health_changed`, `damaged`, `died` (phát một lần) |
| `Hurtbox` | Nhận đạn của player | Layer `enemy`. Gán `health`. Đạn gọi `take_hit(damage)` |
| `Hitbox` | Gây sát thương khi chạm | Mask `player`. Chủ sở hữu gọi `hit_overlapping()` mỗi physics frame |
| `StompBox` | Cho phép dẫm | Mask `player`. Gán `rules` (`StompRules`). Chủ sở hữu gọi `try_stomp()` **trước** `hit_overlapping()`, trả về `true` thì chủ sở hữu chết |

### 5.4. Thông số

Đây là nơi duy nhất ghi giá trị thông số. Đổi giá trị nào thì sửa ở đây và ghi vào nhật ký ở mục 9.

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

## 6. Quy ước khi sửa code và dựng màn

Prototype đã xây xong. Mục này dùng khi cần chỉnh màn hoặc thêm quái trong lúc tuning, và làm nền cho First Playable.

### 6.1. Viết code

- **Chỉ `player.gd` được ghi `velocity` và gọi `die()`.** Muốn gây sát thương cho player thì gọi `player.take_damage(n)`. Muốn xét một cú chạm thì gọi `player.resolve_impact(speed)`.
- **Làm quái mới bằng cách ghép component** ở mục 5.3, theo đúng thứ tự gọi ghi ở đó.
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

Chốt ngày 23-11-2026 và đã hiện thực đúng như mô tả ở mục 2 (máu, luật tiếp đất, gộp va chạm khi dẫm) và mục 6.1 (chỉ player gọi `die()`). Các giá trị ban đầu sẽ chỉnh qua chơi thử.

---

## 8. Feel session

**Mục tiêu:** cả nhóm chơi và trả lời hai việc: vòng lặp rơi, bắn, hãm có vui không, và nên chốt Q-01, Q-05, Q-06, Q-08 thế nào.

### 8.1. Cách chơi

1. **Lượt đầu, chưa đọc mục 2.** Ai chưa làm phần code thì chơi màn chính (F5) mà không đọc luật trước, để biết game có tự cho người chơi hiểu được không.
2. **Chơi ít nhất 3 lượt với cấu hình mặc định** để có mốc so sánh.
3. **Đổi từng toggle một** (mục 4), chơi 2–3 lượt, so với mặc định rồi trả về mặc định trước khi thử toggle khác.
4. Mỗi nhận xét kèm **ảnh chụp hoặc chép lại hai dòng cuối của overlay**, để biết lúc đó đang dùng cấu hình nào.

### 8.2. Những điểm cần để ý

Cố gắng trả lời từng câu bằng một tình huống cụ thể, ví dụ "ở cú rơi 352 px, bắn 3 phát vẫn thấy chưa chậm lại".

**Bắn hãm, phần cốt lõi (Q-06)**

- Mỗi phát bắn có làm player chậm lại thấy rõ không, hay gần như không có tác dụng?
- Khi rơi ở tốc độ tối đa, bạn có cảm giác đang **chủ động điều khiển** tốc độ, hay chỉ bấm liên tục cho tới lúc chạm đất?
- 8 viên có đủ cho cú rơi dài ở đoạn Drops không? Nếu hết đạn giữa không trung, bạn thấy hồi hộp hay thấy bị phạt oan?
- Bắn lúc gần đứng yên làm player lơ lửng. Bạn có dùng nó để căn vị trí không, hay thấy lạ?

**Tiếp đất (Q-01)**

- Mỗi lần mất máu hoặc chết khi chạm đất, bạn có **biết ngay vì sao** không? Có đoán trước được không?
- Ranh giới giữa an toàn, mất máu và chết có dễ đoán không, hay có lúc thấy như ngẫu nhiên?
- So sánh TIERED, DAMAGE, DEATH: mode nào khiến bạn chủ động bắn hãm nhiều nhất mà vẫn không thấy nặng nề?

**Báo hiệu nguy hiểm**

- Lúc rơi nhanh, mắt bạn nhìn vào đâu? Bạn có thấy các tam giác trên đầu player không (hiện chỉ 6×5 px)?
- Đang căng thẳng thì bạn có phân biệt được 1 tam giác vàng và 2 tam giác đỏ không?

**Kiểu bắn (Q-05)**

- So nhấn từng phát với giữ J: kiểu nào cho cảm giác kiểm soát tốt hơn?
- Giữ J có làm hết đạn nhanh tới mức bạn không kịp phản ứng không?

**Quái và dẫm (Q-08)**

- Bắn trúng quái có thấy đã tay không, dù chưa có hiệu ứng?
- Bạn có **cố tình dẫm** quái để nạp ammo không? Hãy thử combo hãm tốc rồi dẫm. Lưu ý là bắn hãm ngay trên đầu quái thì đạn sẽ giết quái trước, phải lệch ngang khoảng 10–14 px. Combo này làm được không, hay quá khó nên rốt cuộc chỉ bắn?
- Có lần bị quái đụng nào mà bạn thấy **bất công** không? Hai tình huống dễ gặp: đáp ngay cạnh quái, và nhảy lên xuyên qua thân quái (không tính là dẫm).
- Nảy sau khi dẫm: thử bật, tắt, và đổi `bounce_force`. Cảm giác nào tốt nhất?

**Camera**

- Khi rơi nhanh, bạn có thấy platform và quái phía dưới kịp lúc để phản ứng không? Có lần nào bị bất ngờ vì không nhìn thấy không?
- Lúc bắn hãm, camera chậm lại có gây khó chịu không?

**Tổng thể**

- Sau khi chết, bạn có muốn bấm R chơi lại ngay không?
- Đoạn nào vui nhất, đoạn nào khó chịu nhất? Bắt đầu thấy chán từ lúc nào?

### 8.3. Ghi nhận

Mỗi người gửi lại:

- **1 điều thấy "sai" và 1 điều thấy "đã"**, nói rõ ở đoạn nào và đang làm gì.
- **Với mỗi toggle đã thử:** chọn cấu hình nào, kèm một câu lý do.
- **Điểm muốn chơi lại**, thang 1–5.

Hãy mô tả cảm giác, chưa cần đề xuất con số. Ví dụ ghi "hãm yếu khi rơi dài", không ghi "recoil nên là 200". Con số sẽ chốt chung sau khi gom đủ nhận xét.

### 8.4. Đầu ra

- Câu trả lời cho Q-01, Q-05, Q-06, Q-08. Bộ thông số đã chốt ghi vào nhật ký ở mục 9.
- Kết luận: vòng lặp có vui hay không.
- Cập nhật GDD lên v1.1, rồi chuyển sang First Playable.

---

## 9. Nhật ký tuning

| Ngày | Thông số | Cũ → mới | Lý do / cảm nhận |
| :-- | :-- | :-- | :-- |
| | | | |

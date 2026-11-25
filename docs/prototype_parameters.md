# Thông số Mechanics Prototype

Cập nhật: 25-11-2026. Đây là nơi duy nhất ghi giá trị thông số của prototype. Đổi giá trị nào thì sửa bảng tương ứng và ghi vào nhật ký ở mục 4.

**Cách đổi:** chọn file `.tres` trong FileSystem, sửa trong Inspector, lưu rồi chạy lại game. Debug overlay luôn hiện cấu hình đang dùng.

---

## 1. Thông số

### 1.1. `PlayerTuning` (`resources/player/player_tuning.tres`)

| Thông số | Giá trị | Ý nghĩa |
| :-- | :-- | :-- |
| `run_speed` | 150 | Tốc độ chạy tối đa (px/s) |
| `ground_accel` / `ground_decel` | 1200 / 1600 | Tăng tốc / giảm tốc trên đất (px/s²) |
| `air_accel` | 900 | Air control (px/s²) |
| `gravity` | 980 | px/s² |
| `jump_velocity` | 330 | Vận tốc nhảy (px/s) |
| `max_fall_speed` | 480 | Tốc độ rơi tối đa (px/s, D-01). Không đặt quá khoảng 900 vì dễ xuyên qua platform mỏng |
| `can_fire_on_ground` | false | Cho phép bắn khi đứng trên đất |
| `hold_to_fire` | false | Q-05: giữ J để bắn liên tục theo `fire_rate` |

### 1.2. `WeaponData` (`resources/weapons/basic_blaster.tres`)

| Thông số | Giá trị | Ý nghĩa |
| :-- | :-- | :-- |
| `damage` | 1 | Sát thương mỗi viên |
| `fire_rate` | 8 | Phát mỗi giây |
| `projectile_speed` | 600 | Tốc độ đạn cơ bản (px/s), cộng thêm tốc độ rơi lúc bắn |
| `recoil` | 160 | Lực hãm mỗi phát (px/s, D-03, Q-06) |
| `max_recoil_rise` | 60 | Trần vận tốc đi lên khi bắn (px/s, Q-06) |
| `max_ammo` | 8 | Số đạn (D-04, Q-06) |

### 1.3. `LandingRules` (`resources/player/landing_rules.tres`)

| Thông số | Giá trị | Ý nghĩa |
| :-- | :-- | :-- |
| `mode` | TIERED | DAMAGE / DEATH / TIERED (Q-01), xem mục 2.2 |
| `safe_speed` | 400 | Chạm đất nhanh hơn hẳn mức này thì bị phạt |
| `critical_speed` | 460 | Chỉ dùng ở TIERED: nhanh hơn hẳn mức này thì chết |
| `hurt_damage` | 1 | Số máu mất khi tiếp đất mạnh |

### 1.4. `StompRules` (`resources/enemies/stomp_rules.tres`)

| Thông số | Giá trị | Ý nghĩa |
| :-- | :-- | :-- |
| `bounce_enabled` | true | Q-08: có nảy lên sau khi dẫm không |
| `bounce_force` | 165 | Vận tốc nảy lên (px/s), khoảng 1/2 lực nhảy |

### 1.5. Thông số khác

| Ở đâu | Thông số | Giá trị |
| :-- | :-- | :-- |
| `Health` trong `player.tscn` | `max_health`, `invulnerable_time` | 3, 1,0 s |
| `PatrolEnemy` | `speed`, `patrol_distance` | 40 px/s, chỉnh theo từng quái |
| `Health` trong `patrol_enemy.tscn` | `max_health` | 1 |
| `Hitbox` của quái | `damage` | 1 |
| `DescentCamera` | `look_down_offset`, `look_ahead_time` | 40 px, 0,25 s |
| Project Settings | Resolution, tile | 640×360, 16×16 |

---

## 2. Con số suy ra từ giá trị hiện tại

Đổi thông số ở mục 1 thì các con số này đổi theo. Công thức: v = √(2·g·h).

### 2.1. Di chuyển, rơi và camera

| Con số | Giá trị |
| :-- | :-- |
| Độ cao nhảy | khoảng 58 px (khoảng 3,5 tile) |
| Tốc độ chạm đất sau khi nhảy tại chỗ | khoảng 337 px/s |
| Quãng rơi tự do để đạt `max_fall_speed` | khoảng 118 px |
| Bắn một phát khi đang rơi ở tốc độ tối đa | còn 320 px/s (an toàn), nhưng tốc độ sẽ tăng lại trên quãng rơi còn lại |
| Độ cao nảy sau khi dẫm | khoảng 14 px |
| Tầm nhìn phía dưới chân khi rơi ở tốc độ tối đa | khoảng 272 px, player nằm cao hơn tâm màn hình khoảng 100 px |

### 2.2. Luật tiếp đất

| Mode | `≤ safe_speed` | đến `critical_speed` | `> critical_speed` |
| :-- | :-- | :-- | :-- |
| `DAMAGE` | an toàn | mất máu | mất máu |
| `DEATH` | an toàn | chết | chết |
| **`TIERED`** (mặc định) | an toàn | mất máu | chết |

Đổi ra độ cao rơi tự do khi không bắn hãm: **dưới 81 px là an toàn, 82–108 px là mất máu, trên 108 px là chết.**

**Ràng buộc:** hai ngưỡng phải nằm trong khoảng **337 đến `max_fall_speed`**. Thấp hơn 337 thì nhảy thường cũng bị phạt. Cao hơn `max_fall_speed` thì không bao giờ bị phạt. Đổi `gravity` hoặc `jump_velocity` thì phải tính lại mốc 337.

---

## 3. Kích thước dựng màn

| Con số | Giá trị |
| :-- | :-- |
| Một đoạn màn (section) | rộng 640, cao 720 |
| Platform vào | `x 16..160`, mặt trên tại `y = 16` |
| Sàn ra (trừ đoạn cuối) | `x 96..624`, mặt trên tại `y = 656`, chừa lỗ ra ở `x 16..96` |
| Rơi từ đoạn này sang đoạn sau | 80 px, luôn an toàn |
| Tâm khối `Block` | (mép trái + rộng/2, mặt trên + 8) |
| Tâm quái | cao hơn mặt platform 8 px |

---

## 4. Nhật ký tuning

| Ngày | Thông số | Cũ → mới | Lý do / cảm nhận |
| :-- | :-- | :-- | :-- |
| | | | |

# Ghi chú bàn giao — Khung sườn (vai A)

Đọc file này trước buổi walkthrough. Spec đầy đủ: `docs/superpowers/specs/2026-11-21-a-core-skeleton-design.md`.

## Chạy thử

Nhấn F5. Phím: A/D hoặc mũi tên để chạy, Space để nhảy, J để bắn xuống (chỉ khi đang ở trên không), R để chơi lại. Góc trên bên trái là debug overlay.

Phòng test (`scenes/levels/test_level.tscn`) là một giếng 640×1080: gờ xuất phát → Platform1 → Platform2 → gờ trước cú rơi dài, rồi rơi khoảng 776 px xuống sàn đáy. Platform3 ở bên trái để thử rơi ngắn.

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
| `jump_velocity` | 330 | Vận tốc nhảy, nhảy cao khoảng 58 px |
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

Phần này được điền từ kết quả đo trong game (22-11-2026). A cập nhật thêm theo cảm nhận sau khi chơi thử.

**Đã ổn định (người khác có thể dựa vào):**

- Chạy: đạt 150 px/s, buông phím thì giảm tốc nhanh hơn lúc tăng tốc.
- Nhảy cao khoảng 58 px. Đi hết phòng test bằng cách nhảy ở mép từng platform được.
- Tốc độ rơi dừng đúng ở 480 px/s.
- `landed` phát đúng một lần mỗi lần tiếp đất, giá trị là vận tốc trước va chạm (rơi dài cho 480).
- Mỗi phát bắn trừ 160 vào tốc độ rơi. Giữ J chỉ ra 1 phát. Bắn liên tục khi gần đứng yên không bao giờ lên nhanh hơn 60 px/s.
- Hết ammo thì không bắn. Đáp đất nạp lại 8/8. Đứng trên đất không bắn được.
- Đạn tự xoá khi chạm `world` hoặc ra khỏi màn hình.
- `die()`: đổi màu xám, player đứng yên, `Events.run_ended` chỉ phát một lần dù gọi nhiều lần. R hồi sinh bình thường.

**Còn chưa chắc:**

- **Camera đi trễ khi rơi nhanh.** Ở 480 px/s, `position_smoothing` làm camera trễ sau player khoảng 50 px, nên player nằm hơi dưới giữa màn hình. Phần nhìn thấy bên dưới chỉ còn khoảng 170 px, thay vì khoảng 220 px như thiết kế. Nói cách khác, lúc cần nhìn xuống nhiều nhất thì lại thấy ít nhất. Đây là việc của B-03 (look-ahead theo tốc độ rơi).
- Cảm giác nhảy, lực hãm và số ammo mới được kiểm tra bằng số liệu, chưa qua feel session.

**Chưa làm (có chủ đích):** coyote time, nhảy thấp khi buông sớm, toggle giữ J để bắn liên tục (Q-05, A-08), look-ahead (B-03), phản hồi khi hết ammo.

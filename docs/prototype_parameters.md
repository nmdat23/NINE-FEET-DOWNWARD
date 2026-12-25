# Thông số Mechanics Prototype

Cập nhật: 13-12-2026. Đây là nơi duy nhất ghi giá trị thông số của prototype. Đổi giá trị nào thì sửa bảng tương ứng và ghi vào nhật ký ở mục 4.

**Cách đổi:** chọn file `.tres` trong FileSystem, sửa trong Inspector, lưu rồi chạy lại game. Debug overlay hiện vận tốc, đạn, máu, tốc độ tiếp đất gần nhất, `jump_cut` và lực nảy đang dùng.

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
| `jump_cut` | 0,5 | Nhả nút khi đang bay lên (nhảy hoặc nảy) thì vận tốc nhân hệ số này một lần |
| `dry_brake` | 240 | Hết đạn: mỗi lần hãm trừ vào tốc độ rơi (px/s, D-16) |
| `dry_brake_max_rise` | 60 | Hãm không đẩy lên nhanh hơn mức này (px/s) |
| `dry_brake_cooldown` | 0,35 | Giây giữa hai lần hãm khi giữ nút; lần bấm đầu sau viên đạn cuối hãm ngay |
| `hurt_knockback` | 120 | Chạm thân quái: mèo bị đẩy ra xa quái với tốc độ ngang này (px/s, D-33) |
| `hurt_hop` | 200 | Chạm thân quái: mèo bị hất lên với tốc độ này (px/s), đủ để lộn hết một vòng trên không (D-33) |

### 1.2. `WeaponData` (`resources/weapons/basic_blaster.tres`)

| Thông số | Giá trị | Ý nghĩa |
| :-- | :-- | :-- |
| `frenzy_damage` | 15 | Sát thương mỗi viên khi đang Frenzy (D-09). Đủ giết quái thường 15 máu bằng một phát |
| `frenzy_bullet_scale` | 1,5 | Đạn Frenzy to gấp 1,5 lần, cả hình lẫn vùng trúng: 4×8 thành 6×12 px (D-35). Vùng trúng không được rộng hơn thân mèo (10 px) |
| `damage` | 10 | Sát thương mỗi viên. Thang damage theo D-19: quái thường 15 máu (2 phát), khối 10 máu (1 phát) |
| `fire_rate` | 8 | Phát mỗi giây |
| `projectile_speed` | 600 | Tốc độ đạn cơ bản (px/s), cộng thêm tốc độ rơi lúc bắn |
| `recoil` | 1000 | Lực hãm mỗi phát (px/s, D-03, Q-06), đủ lớn để cắt hết tốc độ rơi |
| `max_recoil_rise` | 35 | Trần vận tốc đi lên khi bắn (px/s, Q-06). Giữ nút bắn giữa không trung thì chìm khoảng 3 px mỗi phát, 8 phát chìm khoảng 24 px (1,5 tile) trong khoảng 1,07 s |
| `max_ammo` | 8 | Số đạn (D-04, Q-06) |

### 1.3. `StompRules` (`resources/enemies/stomp_rules.tres`)

| Thông số | Giá trị | Ý nghĩa |
| :-- | :-- | :-- |
| `bounce_force` | 330 | Vận tốc nảy lên (px/s), bằng `jump_velocity` (D-06) |

### 1.4. Thông số khác

| Ở đâu | Thông số | Giá trị |
| :-- | :-- | :-- |
| `Health` trong `player.tscn` | `max_health`, `invulnerable_time` | 3, 1,0 s |
| `Player` | `hurt_blink_hz` | 20 lần mỗi giây, tính từ lúc trúng đòn (D-33) |
| `PatrolEnemy` | `speed`, `patrol_distance` | Quái tuần tra 15 px/s như rùa cạn của Downwell (0,25 px mỗi khung × 60), quái gai 40 px/s. Chỉnh theo từng quái. `patrol_distance` = 0 (hoặc `speed` = 0) là đứng yên một chỗ, quay mặt một phía |
| `Health` trong `patrol_enemy.tscn` và `spiked_enemy.tscn` | `max_health` | 15 (2 phát súng thường, D-19). Quái mới dùng bội số của 15 |
| `Health` trong `breakable_block.tscn` | `max_health` | 10 (1 phát súng thường, D-19) |
| `Hitbox` của quái | `damage` | 1 (máu của player dùng thang riêng, không theo thang damage súng) |
| `DescentCamera` | `look_down_offset` | 40 px, không đổi theo tốc độ rơi (không còn `look_ahead_time`) |
| `DescentCamera` (instance trong `scenes/game/game.tscn`) | `fixed_x` | 112 |
| `DescentCamera` (instance trong `scenes/game/game.tscn`) | `limit_left` / `limit_right` | −208 / 432 |
| `DescentCamera` | `max_shake_offset`, `shake_decay` | 6 px, 2,5 /s (rung mạnh nhất tắt sau 0,4 s) |
| `PatrolEnemy` | `death_flash_time`, `death_flash_color` | 0,08 s. Màu: quái tuần tra vàng `Color(1, 0.88, 0.3)`, quái gai trắng `Color(4, 4, 4)` |
| `PatrolEnemy` | `hit_flash_time`, `hit_flash_color` | 0,06 s. Màu như `death_flash_color`. Trúng đạn mà chưa chết thì nháy và đứng yên trong khoảng này |
| `Game` (`game.gd`) | `hurt_hitstop`, `hurt_shake`, `kill_shake` | 0,1 s, 1,0, 0,35 |
| `turtle_shell.tscn` (`FadingCorpse`) | `hold_time`, `fade_time` | 1,0 s, 1,0 s: mai rùa nằm yên rồi mờ dần (D-34) |
| `Breakable` | `debris_count` | 4 mảnh đá mỗi lần khối vỡ |
| `debris.tscn` (`DebrisPiece`) | `speed_min`–`speed_max`, `gravity`, `lifetime`, `spin_fps` | 60–140 px/s, 500 px/s², 0,6 s, 12 khung/s |
| Điều khiển | Nhảy và bắn | Space hoặc Shift (action `jump`), joypad A |
| Project Settings | Resolution, tile | 640×360, 16×16 |

### 1.5. `SpikeTop` (trong `spiked_enemy.tscn` và `terrain_spikes.tscn`)

| Thông số | Giá trị | Ý nghĩa |
| :-- | :-- | :-- |
| `damage` | 1 | Máu mất khi đáp lên quái gai từ trên xuống (D-17), hoặc chạm gai địa hình từ bất kỳ hướng nào (D-23) |
| `bounce_force` | 165 | Vận tốc hất lên (px/s). Nhả nút không cắt cú nảy này, không nạp lại đạn, quái hay gai không mất |
| Vùng gai của `terrain_spikes.tscn` | 12×16 px | Rộng 12 px là đề xuất, chỉnh sau khi chơi thử. Cao 16 px là bắt buộc để không nạp đạn (TDD 5.6) |

### 1.6. Gem (FP-10, Resource trong `resources/pickups/`)

Lead chốt ngày 29-11-2026. Chỉnh lại sau khi chơi thử.

| Thông số | Giá trị | Ý nghĩa |
| :-- | :-- | :-- |
| `amount` | 1 | Số gem mỗi viên cộng vào khi nhặt (`Events.gem_collected(amount)`) |
| `magnet_radius` | 48 px (3 tile) | Player tới gần trong bán kính này thì gem tự bay về phía player |
| `magnet_speed` | 600 px/s (đề xuất) | Tốc độ bay về player. Cao hơn `max_fall_speed` của player (480) để gem đuổi kịp player đang rơi. Gem đã bị hút thì bay tới khi được nhặt, không nhả ra nếu player rời khỏi bán kính |
| `collect_sound_interval` | 0,04 s (đề xuất) | Hai gem nhặt cách nhau ít hơn mức này thì gem sau không phát tiếng riêng, tránh 30 tiếng cùng lúc khi phá gem lớn |
| `collect_pitch_step` | 0,015 (đề xuất) | Mỗi gem trong streak làm tiếng nhặt cao thêm 1,5% so với bản gốc, tối đa tới `collect_pitch_max_streak` |
| `collect_pitch_max_streak` | 30 (đề xuất) | Sau mức này cao độ không tăng nữa, tối đa khoảng 1,45 lần |
| `toss_speed` / `toss_spread` | 140 / 50 px/s (đề xuất) | Văng lên 140 px/s (cao khoảng 16 px) và lệch ngẫu nhiên tối đa 50 px/s sang hai bên |
| `gravity` / `max_fall_speed` | 600 / 360 px/s² và px/s (đề xuất) | Gem rơi nhẹ hơn player |
| `magnet_delay` | 0,25 s | Lead chốt 24-12-2026. Gem mới sinh ra chưa bị hút trong khoảng này, để người chơi thấy gem văng ra. Player đi vào bán kính trong lúc chờ thì gem nhớ player đó, hết giờ chờ là bay theo dù player đã ra khỏi bán kính (mèo rơi nhanh lướt qua gem vẫn được đuổi theo). Chạm vào gem vẫn nhặt được ngay |
| `magnet_start_speed` / `magnet_acceleration` | 250 px/s / 800 px/s² | Lead chốt 24-12-2026. Gem bắt đầu bay về chậm rồi tăng tốc, sau khoảng 0,44 s thì đạt `magnet_speed` |
| `magnet_speed` | 600 px/s (đề xuất) | Tốc độ bay về tối đa. Cao hơn `max_fall_speed` của player (480) để gem đuổi kịp player đang rơi. Gem đã bị hút thì bay tới khi được nhặt, không nhả ra nếu player rời khỏi bán kính |
| `toss_speed` / `toss_spread` | 140 px/s (đề xuất) / 100 px/s | Văng lên 140 px/s (cao khoảng 39 px, lên trong khoảng 0,56 s) và lệch ngẫu nhiên tối đa 100 px/s sang hai bên. `toss_spread` Lead chốt 24-12-2026 |
| `gravity` / `max_fall_speed` | 250 / 360 (đề xuất) px/s² và px/s | Gem rơi nhẹ, lơ lửng lâu hơn player. `gravity` Lead chốt 24-12-2026 |
| `ground_friction` | 400 px/s² (đề xuất) | Gem trượt chậm dần rồi dừng khi chạm đất |

Các dòng ghi "đề xuất" do Systems Programmer đặt trong PR FP-10, chờ Lead duyệt.

Số gem rơi ra mỗi lần chết là `count` của node `GemDropper` trong từng scene (TDD 5.1):

| Nguồn | `count` | Ghi chú |
| :-- | :-- | :-- |
| `patrol_enemy.tscn` | 3 | Lead chốt 06-12-2026 (FP-06). Nhiều hơn đồ vật phá được vì giết quái rủi ro hơn. Bắn chết hay stomp đều rơi như nhau |
| `spiked_enemy.tscn` | 3 | Lead chốt 06-12-2026 (FP-06). Chỉ bắn chết được (D-17) |
| `breakable_block.tscn` | 2 (đề xuất) | Systems Programmer đặt trong PR FP-12, chờ Lead duyệt |

### 1.7. Gem streak và Frenzy (VS-10, `StreakTuning` trong `resources/game/streak_tuning.tres`)

Số khởi điểm theo GDD 3.8 (D-09), chỉnh sau playtest.

| Thông số | Giá trị | Ý nghĩa |
| :-- | :-- | :-- |
| `frenzy_threshold` | 50 gem | Nhặt đủ chừng này gem liên tiếp thì Frenzy tự bật (D-35) |
| `streak_time` | 4 s | Mỗi gem nhặt reset đồng hồ về giá trị này (D-35). Đồng hồ dừng khi chuyển zone. Hết giờ thì streak về 0 và Frenzy tắt |
| `PlayerVisual.frenzy_flash_color` | `Color(1, 0.35, 0.25)` | Lửa đầu nòng nhuộm màu này khi Frenzy: vàng thành cam đỏ. Đạn Frenzy cũng to gấp 1,5 lần (D-35) |

Các dòng "đề xuất" do Systems Programmer đặt trong PR VS-10, chờ Lead duyệt. Tốc độ bắn và recoil không đổi trong Frenzy (D-03).

### 1.8. Phòng power-up và bốn upgrade đầu (VS-12, VS-13)

Số khởi điểm theo GDD 3.9 và 3.8. Các dòng "đề xuất" do Systems Programmer đặt trong PR, chờ Lead duyệt.

| Thông số | Giá trị | Ý nghĩa |
| :-- | :-- | :-- |
| `PlayerTuning.interact_max_speed` | 10 px/s (đề xuất) | Dưới tốc độ ngang này thì tính là "đứng yên", nút nhảy mới mở bảng chọn (D-26). Chạy qua phòng vẫn nhảy được |
| `PowerUpStation.choice_count` | 3 | Số upgrade trên bảng (GDD 3.9). Upgrade Extra choice cộng thêm `ExtraChoiceUpgrade.extra_slots` (1), nên thành 4 |
| `ChoicePanel.confirm_lock` | 0,25 s thời gian thật (đề xuất) | Nút chưa lấy được món trong khoảng này sau khi mở, để cú bấm mở bảng hoặc bấm đúp nhanh không lấy nhầm |
| Vùng nhận biết của `PowerUpStation` | 64×32 px (đề xuất) | Đứng trong vùng này thì nút nhảy thành nút mở bảng |
| `StompRules.blast_radius`, `blast_damage` | 24 px, 15 | Blast stomp: nổ quanh quái bị dẫm, 15 damage giết một quái thường (GDD 3.9, D-19) |
| `SpringLegsUpgrade.height_scale` | 1,15 | Spring legs: nhảy và nảy cao hơn 15%. Tốc độ bật nhân √1,15 ≈ 1,072, vì độ cao tỉ lệ với bình phương tốc độ. Nhảy giữ nút từ khoảng 58 px lên khoảng 67 px |
| `GemReloadUpgrade.ammo_per_gem` | 0,5 | Gem reload: 2 gem hoàn 1 phát. Phần lẻ được cộng dồn, nên 3 gem của một quái thường cho 1 hoặc 2 phát. Đạn đầy thì không tích |
| `PiercingRoundsUpgrade.pierce_count` | 1 (đề xuất) | Piercing rounds: đạn xuyên qua 1 quái rồi mới hết. Khối phá được và tường vẫn chặn đạn. Mỗi upgrade chỉ lấy một lần mỗi run nên không cộng dồn. Đạn xuyên vẫn gây đủ damage cho mỗi quái |
| `Breakable.chain_delay` | 0,08 s | Chain break: khối vỡ thì 4 khối kề (trên, dưới, trái, phải) vỡ sau 0,08 s, rồi lan tiếp (GDD 3.9). Không lan chéo. Mỗi khối vẫn rơi gem của nó |
| `GemShotUpgrade.shot_damage` | 10 | Gem shot: mỗi gem nhặt được bắn thêm 1 viên đạn thẳng xuống, 10 damage (GDD 3.9), không tốn đạn và không giật. Đạn bay với `projectile_speed` (600 px/s, nhanh hơn tốc độ rơi tối đa 480). Một quái thường rơi 3 gem nên cho 3 viên (đề xuất: chưa có giới hạn, cần playtest) |
| `SlowMomentUpgrade.duration`, `world_scale` | 1,0 s, 0,4 (đề xuất) | Slow moment: bị thương mà chưa chết thì thế giới chạy chậm còn 0,4 lần trong 1 s (GDD 3.9 chỉ nói "khoảng 1 s"). Quái đi chậm lại và hoạt ảnh chậm theo. Mèo, đạn của mèo, gem và camera giữ tốc độ thường. Thời gian đếm sau khi hết hitstop. Bị đánh tiếp thì tính lại từ đầu. Hiện chỉ quái tuần tra bị chậm vì chưa có đạn hay bẫy động của địch. Cần Lead duyệt 0,4 |
| `GemMagnetUpgrade.radius_scale` | 2,0 (đề xuất) | Gem magnet (upgrade thêm): tầm hút gem 48 px thành 96 px. Tốc độ bay giữ 600 px/s. Không tăng số gem nhận được nên không đụng tiền tệ lâu dài trong SaveData. Cần Lead duyệt |
| `DrillStompUpgrade.damage` | 100 (đề xuất) | Drill stomp (upgrade thêm): đáp xuống khối phá được thì khối vỡ, bất kể khối dày bao nhiêu (khối hiện có 10 máu). Mèo vẫn đáp bình thường rồi rơi qua lỗ, nạp lại đạn như mọi lần đáp. Cần Lead duyệt, nhất là việc đáp phá được khối ngay cả khi không muốn |
| `MemberCardUpgrade.price_scale` | 0,9 (GDD 3.9 dòng 12) | Member card: mọi giá shop nhân 0,9 rồi làm tròn tới bội số 10 (đề xuất cách làm tròn): 60 thành 50, 100 thành 90, 180 thành 160. Nhân thêm với `ShopStation.price_scale` của biome |
| `ShopStock.gems_per_unit` | 60 gem (đề xuất, GDD 3.8) | 1× giá shop. Small Fish 1× = 60, Cat Bowl 1,7× = 100, Extra Magazine 1× = 60, Onigiri 3× = 180 (tên trong game; GDD 3.8 gọi là Repair Kit, Large Repair Kit, Extra Magazine, Armour Plate) |
| `CharacterClass` `sturdy` | 5 máu, damage ×0,5 (đề xuất) | Damage 10 thành 5, Frenzy 15 thành 8. Quái thường (15 máu) cần 3 phát, khối phá được (10 máu) cần 2 phát |
| `CharacterClass` `lucky` | 2 máu, hồi 1 máu với xác suất 10% mỗi quái giết (đề xuất) | Chỉ tính quái, không tính khối |
| `CharacterClass` `prospector` | 3 máu, gem ×1,5, `room_chance_scale` 0,5 (đề xuất) | Quái 3 gem thành 5 (làm tròn), gem lớn 30 thành 45. Phòng upgrade và shop (kể cả phòng upgrade thứ hai) xuất hiện với xác suất bằng nửa. Phòng gem lớn không đổi |
| `ShopStock.round_to` | 10 (đề xuất) | Giá làm tròn tới bội số này |
| `ShopStation.choice_count` | 3 | Số món mỗi shop (không tính ô Leave) |
| `ShopStation.price_scale` | 1,0 | Hệ số giá theo biome ("biome sau giá cao hơn"). Chưa chốt giá trị cho biome sau |
| `ChunkStack.gem_block_chance` | 0,6 (đề xuất) | Khi dựng màn, mỗi khối có gem (`breakable_block.tscn`) giữ gem với xác suất này, còn lại thành khối không gem (GDD 3.5). Chunk có marker `BigGem` được giữ nguyên. Khối không gem do Level Designer đặt tay luôn không gem. Cần Lead duyệt con số |
| `ExtraChoiceUpgrade.extra_slots` | 1 | Extra choice: mỗi phòng power-up hiện thêm 1 món (4 thay vì 3). Không cộng dồn vì mỗi upgrade chỉ lấy một lần mỗi run (D-20). Bốn icon vẫn vừa dải của bảng chọn (`ChoicePanel.SLOT_SPACING` 48 px) |
| `PlayerTuning.jet_brake_decel` | 1500 px/s² (đề xuất) | Jet brake: hết đạn, giữ nút thì đẩy lên mỗi giây chừng này. Lớn hơn trọng lực (980) nên hãm được: từ tốc độ rơi tối đa 480 dừng lại sau khoảng 0,9 s |
| `PlayerTuning.jet_brake_max_rise` | 0 px/s (đề xuất) | Jet brake chỉ giúp lơ lửng, không bay lên. Cần playtest: nếu giữ nút lơ lửng mãi quá mạnh thì giảm `jet_brake_decel` xuống sát trọng lực |
| `PlayerTuning.jet_brake_decel` | 1500 px/s² (đề xuất) | Jet brake: hết đạn, giữ nút thì giảm tốc độ rơi chừng này mỗi giây. Lớn hơn trọng lực (980) nên thắng được trọng lực: từ tốc độ rơi tối đa 480 xuống tốc độ rơi chậm sau khoảng 0,25 s |
| `PlayerTuning.jet_brake_lift_speed` | 200 px/s (đề xuất) | Jet brake: lần giữ nút đầu tiên trong một pha rơi đẩy mèo lên với tốc độ này rồi trọng lực kéo xuống, bay lên khoảng 20 px. Mỗi pha rơi chỉ một lần, chạm đất hoặc nảy từ quái thì có lại, để bấm liên tục không bay lên mãi. Cần playtest: tăng nếu muốn bay cao hơn |
| `PlayerTuning.jet_brake_fall_speed` | 60 px/s (đề xuất) | Jet brake chỉ làm rơi chậm tới tốc độ này (bằng một phần tám tốc độ rơi tối đa), không làm mèo đứng yên hay bay lên. Mèo đang bay lên thì không bị ảnh hưởng. Cần playtest: tăng nếu rơi chậm quá mạnh, giảm nếu chưa đủ cứu được pha rơi dài |

---

## 2. Con số suy ra từ giá trị hiện tại

Đổi thông số ở mục 1 thì các con số này đổi theo. Các độ cao dưới đây được tính theo đúng thứ tự trong code, từng tick 60 Hz (trọng lực, rồi cắt nhảy, rồi di chuyển). Vì vậy chúng lệch vài px so với công thức liên tục h = v²/(2·g), với g = `gravity`.

### 2.1. Di chuyển, rơi và camera

| Con số | Giá trị |
| :-- | :-- |
| Độ cao nhảy khi giữ nút | khoảng 58 px (khoảng 3,6 tile); công thức cho 55,6 px |
| Nhảy cụt khi nhả nút ngay | khoảng 19 px. Tick đầu bay lên 5,5 px ở −330, tick sau cắt còn (−330 + 16,3) × 0,5 ≈ −157 |
| Nảy sau khi dẫm, giữ nút | khoảng 53 px (thấp hơn nhảy một chút vì bắt đầu giữa không trung, mất ngay một tick trọng lực) |
| Nảy sau khi dẫm, nhả nút | khoảng 14 px |
| Quãng rơi tự do để đạt `max_fall_speed` | khoảng 118 px |
| Một phát bắn khi đang rơi ở tốc độ tối đa | 480 → −35 px/s (hãm hết, nhấc nhẹ lên) |
| Hãm khi hết đạn ở tốc độ rơi tối đa | 480 → khoảng 256 (đã cộng trọng lực của tick đó; công thức thuần 480 − 240 = 240), khoảng 0,23 s sau mới về lại 480, hãm được khoảng 26 px mỗi lần |
| Hãm khi hết đạn gần đứng yên | nhấc lên 60 px/s |
| Tầm nhìn phía dưới chân khi rơi ở tốc độ tối đa | khoảng 144 px (9 tile), player nằm thấp hơn tâm màn hình khoảng 28 px (cách mép trên 208 px) vì camera trễ theo |

---

## 3. Kích thước màn prototype

Đã bỏ 07-12-2026: `prototype_level.tscn` và các section đã xóa (lịch sử Giai đoạn 1, `production_plan.md` mục 3). Lưới, giếng, quy chuẩn chunk và các luật dựng màn nằm ở `level_metrics.md`.

---

## 4. Nhật ký tuning

| Ngày | Thông số | Cũ → mới | Lý do / cảm nhận |
| :-- | :-- | :-- | :-- |
| 25-11-2026 | `recoil` | 160 → 1000 | Cảm giác điều khiển kiểu Downwell: recoil cắt rơi, một nút, không phạt tiếp đất |
| 25-11-2026 | `max_recoil_rise` | 60 → 40 | Cảm giác điều khiển kiểu Downwell: recoil cắt rơi, một nút, không phạt tiếp đất |
| 25-11-2026 | `bounce_force` | 165 → 330 | Cảm giác điều khiển kiểu Downwell: recoil cắt rơi, một nút, không phạt tiếp đất |
| 25-11-2026 | `jump_cut` | mới, 0,5 | Cảm giác điều khiển kiểu Downwell: recoil cắt rơi, một nút, không phạt tiếp đất |
| 25-11-2026 | — | không đổi giá trị nào (chơi thử) | Nhảy −330, cắt sớm ≈ −157, bắn khi rơi −40, rơi mọi độ cao đều an toàn và nạp lại đạn |
| 25-11-2026 | `dry_brake`, `dry_brake_max_rise`, `dry_brake_cooldown` | mới, 120, 20, 0,5 | Hết đạn thì nút cho một cú hãm nhỏ thay vì bắn, tối đa mỗi 0,5 s (D-16) |
| 25-11-2026 | `dry_brake`, `dry_brake_max_rise` | 120 → 240, 20 → 60 | Chơi thử: 120 chỉ hãm được khoảng 6 px, không thấy. Bỏ việc phát bắn thật khởi động cooldown, để lần bấm đầu sau khi hết đạn hãm ngay |
| 25-11-2026 | `dry_brake_cooldown` | 0,5 → 0,2 | Chơi thử: giữ nút thì hãm dày hơn, khoảng 5 lần mỗi giây |
| 26-11-2026 | `dry_brake_cooldown` | 0,2 → 0,35 | Chơi thử: 0,2 hãm dày quá |
| 29-11-2026 | Gem `amount`, `magnet_radius` | mới, 1, 48 px | Giá trị ban đầu cho FP-10, Lead chốt trước khi chơi thử |
| 06-12-2026 | `GemDropper.count` của quái tuần tra và quái gai | mới, 3 | Giá trị ban đầu cho FP-06, Lead chốt trước khi chơi thử |
| 08-12-2026 | Camera: `look_ahead_time`, `top_margin`, `floor_recenter_speed` | 0,25 s, 32 px, 240 px/s → bỏ | Lead chốt: camera đi theo player cả lên lẫn xuống như Downwell, lệch cố định 40 px. Trước đây camera không đi lên khi nhảy |
| 08-12-2026 | `max_recoil_rise` | 40 → 35 | Lead: giữ nút bắn giữa không trung thì chìm thêm một chút. Mỗi phát chìm thực 2,3 → 3,0 px, 8 phát 18 → 24 px |
| 09-12-2026 | `damage` của súng thường, `max_health` của quái và khối | 1 → 10, 1 → 15, 1 → 10 | Lead (FP-07b, D-19): súng thường không được giết quái bằng một phát. Frenzy tăng damage lên 15 nên quái thường chỉ còn 1 phát. Thang theo Downwell (súng 9 damage, quái phổ biến 15 máu) |
| 09-12-2026 | `hit_flash_time` | mới, 0,06 s | Quái giờ sống qua phát đầu, cần phản hồi khi trúng mà chưa chết (GDD 2.7, 3.4) |
| 15-12-2026 | `speed` của quái tuần tra (`patrol_enemy.tscn`) | 40 → 15 px/s | Lead: rùa đi nhanh quá. Theo rùa cạn của Downwell (`enmGroundTurtle`: 0,25 px mỗi khung, 60 khung/s). Quái gai và các quái đã tự đặt `speed` trong chunk không đổi |
| 15-12-2026 | `hit_flash_color`, `death_flash_color` của quái tuần tra | trắng → vàng `Color(1, 0.88, 0.3)` | Quái tuần tra giờ là rùa trắng (VS-31), nháy trắng sẽ không thấy |
| 14-12-2026 | Hitbox của player | 10×16 → 10×14 | Lead: mèo vẽ lại thấp hơn 1 tile như Downwell, hitbox không được cao hơn hình. Giữ nguyên đáy nên chân, súng và tiếp đất không đổi |
| 15-12-2026 | `frenzy_damage`, `frenzy_threshold`, `streak_time` | mới, 15, 30, 5 s | VS-10: số khởi điểm theo GDD 3.8 (D-09). `frenzy_scale` 1,6 và `frenzy_color` do Systems Programmer đề xuất |
| 15-12-2026 | `interact_max_speed`, `confirm_lock`, vùng 64×32, `jet_brake_decel`, `jet_brake_fall_speed`, `jet_brake_lift_speed` | mới, 10 px/s, 0,25 s, 64×32 px, 1500, 120, 200 | VS-12, VS-13: số khởi điểm do Systems Programmer đề xuất, chưa chơi thử |
| 17-12-2026 | `frenzy_scale`, `frenzy_color` → `frenzy_flash_color` | 1,6 và vàng nhạt → bỏ; mới `Color(1, 0.35, 0.25)` | D-30 (Lead): đạn Frenzy giữ hình và cỡ, lửa đầu nòng chuyển cam đỏ |
| 23-12-2026 | Nhấp nháy khi bất tử, `hurt_knockback`, `hurt_hop` | 10 → 20 lần/s; mới 120, 200 px/s | D-33 (Lead, VS-35): mèo lộn nhào khi trúng đòn, chạm thân quái thì bị đẩy ra và hất lên để lộn trên không |
| 24-12-2026 | `hold_time`, `fade_time` của mai rùa, `debris_count`, thông số của `DebrisPiece` | mới: 1,0 s, 1,0 s, 4, 60–140 px/s, 500 px/s², 0,6 s, 12 khung/s | D-34 (Lead, VS-35): số khởi điểm, chưa chơi thử. Hình hiệu ứng chưa vẽ |
| 24-12-2026 | Gem: `magnet_delay`, `magnet_start_speed`, `magnet_acceleration`, `gravity`, `toss_spread` | mới 0,25 s, 250 px/s, 800 px/s²; 600 → 250 px/s²; 50 → 100 px/s | Lead: gem bị hút quá nhanh. Trước đây gem rơi gần mèo bị hút ngay frame đầu với 600 px/s nên người chơi không thấy gem văng ra. Giờ gem văng nhẹ, bung rộng, chờ 0,25 s rồi mới bay về, chậm lúc đầu rồi tăng tốc |
| 25-12-2026 | `frenzy_threshold`, `streak_time`, `frenzy_bullet_scale`, `StreakMeter.blink_below` | 30 → 50 gem; 5 → 4 s; mới 1,5; 1,5 → 1,0 s | D-35 (Lead): Frenzy khó đạt hơn nhưng mạnh hơn, chưa chơi thử. HUD nhấp nháy ngắn lại theo đồng hồ mới |
| 25-12-2026 | `jet_brake_fall_speed` | 120 → 60 px/s | Người chơi: rơi với Jet brake vẫn nhanh quá. Đề xuất, cần playtest: tăng lại nếu lơ lửng quá lâu |

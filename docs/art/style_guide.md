# Style guide (FP-30, FP-31)

Cập nhật: 14-12-2026. Dành cho người vẽ art. Áp dụng cho các vật trong lúc chơi ở biome 1, The Upper Caverns. UI, icon upgrade và nền giếng chưa có ở đây.

**Đã chốt (Lead, 14-12-2026):** hướng hình ảnh, cỡ mèo, cách làm từng vật. **Đề xuất, chốt sau khi thử trong game:** mã màu, số frame, độ dày mép đất. Vùng va chạm, cỡ tile và độ phân giải theo D-15 và `level_metrics.md`.

---

## 1. Nguyên tắc

1. **Đơn giản như Downwell.** Đen và trắng là chính, thêm vài màu nhấn. Ít chi tiết, ít frame.
2. **Mỗi màu một vai trò.** Đỏ nghĩa là đừng chạm, không dùng cho vật khác.
3. **Dáng trước, màu sau** (GDD 7.3). Tô đen toàn bộ mà vẫn nhận ra vật gì thì mới đạt.
4. **Chi tiết nằm ở mép.** Đá dày ở mép, thưa dần vào trong, ruột đất đen trơn. Mặt đứng được sáng rõ nhất.
5. **Downwell là mẫu cho cỡ, tư thế, số frame và nhịp.** Hình thì vẽ mới trên canvas trống, theo nhân vật của mình.

## 2. Bảng màu

Nạp vào Aseprite bằng file `upper_caverns.gpl`. Không dùng màu ngoài bảng. Nền giếng hiện là màu đen trong bảng, đặt ở `default_clear_color` trong `project.godot` (Lead, 14-12-2026).

| Màu | Mã | Dùng cho |
| :-- | :-- | :-- |
| Đen | `#0D0B14` | Nền, ruột đất, viền |
| Trắng | `#FAF9FA` | Mèo, quái dẫm được, mặt đứng được, thân gai, điểm sáng |
| Xám | `#6E6A7C` | Đá ở vách, đáy và dưới mặt đứng, phần tối của vật màu trắng |
| Đỏ | `#FF3B4E` | Quái gai, đầu nhọn của gai |
| Xanh dương | `#3A8FF0` | Hiện chưa dùng. Không dùng cho vật khác ngoài mèo |
| Xanh ngọc | `#35E0C0` | Gem |
| Vàng | `#FFE14D` | Đạn, khối phá được |

Các cặp màu dễ nhầm, phải phân biệt bằng dáng:

| Cặp | Dễ nhầm khi | Phân biệt bằng |
| :-- | :-- | :-- |
| Trắng và xanh ngọc | mù màu đỏ hoặc lục | Gem là viên ngọc nhỏ có đáy nhọn, lăn tròn |
| Trắng và vàng | mù màu lam, bản xám | Đạn là vạch dọc nhỏ. Khối phá được vuông, có vết nứt |

Đổi màu nào thì xem lại ở bản xám và bản mù màu trước khi chốt.

## 3. Cách vẽ

- Viền đen 1 px quanh mèo, quái, gem, đạn và gai, **nằm ngoài** kích thước hình vẽ ở mục 4. Viền này tách chân mèo khỏi mặt đất trắng. Địa hình cũng có viền đen 1 px, nhưng **nằm trong** ô 16×16 và chỉ ở phía trống, để các ô đất vẫn liền nhau. Khối phá được không viền.
- Mỗi vật dùng tối đa 3 màu, chưa tính viền.
- Ánh sáng từ trên xuống: sáng ở trên, tối ở dưới.
- Không khử răng cưa, không gradient, không pixel bán trong suốt.
- **Mèo:** trắng hoàn toàn, đầu to, hai tai, đuôi, mắt và mũi đen. Không cầm súng. Khi bắn thì co rúm người rồi duỗi dần ra, dáng lệch một bên. Lửa dưới chân là sprite riêng, không vẽ dính vào mèo.
- **Quái tuần tra:** con rùa (GDD 6.3), theo rùa cạn của Downwell (Lead, 15-12-2026). Mai vòm trắng, giữa mai có một tấm vảy viền xám, đầu thò ra trên cổ, chân ngắn hơi xòe. Không dùng đỏ. Rùa chỉ dẫm được (GDD 6.3, D-29): mai cứng có vảy cho người chơi thấy đạn sẽ vỡ trên mai.
- **Quái gai:** Crawler của GDD 6.3 (D-29), chỉ bắn được. Theo `sprCrawler` của Downwell (Lead, 15-12-2026): cua mai vòm nhìn thẳng, càng ngắn hai bên, hai mắt trắng, hai răng nanh, 3 gai ngắn thay cho râu. Đỏ toàn thân. Càng và chân phải dính vào thân bằng một cạnh, không chỉ chạm góc, vì viền cùng màu nền nên chỗ chạm góc trông như hạt đỏ lơ lửng. Tô đen vẫn phải khác hẳn quái dẫm được.

## 4. Kích thước và số frame (FP-31)

Vẽ ở cỡ 1×. Tâm khung = tâm vùng va chạm, trừ mèo. Cột "Hình vẽ" chưa tính viền. Tọa độ y đếm từ 0 ở mép trên khung: "đáy chân ở y = 24" nghĩa là hàng cuối của chân là hàng 23, viền nằm ở hàng 24 và đè lên mặt đất 1 px.

| Vật | Vùng va chạm | Khung | Hình vẽ | Frame | Mẫu Downwell |
| :-- | :-- | :-- | :-- | :-- | :-- |
| Mèo | 10×14, tâm thấp hơn tâm khung 1 px | 32×32 | Khoảng 9×13 tính cả tai (cao 15 px nếu tính viền, **thấp hơn 1 tile** như Downwell), đáy chân ở y = 24. Đuôi được thò ra | idle 4, rơi 3, bắn 4 | `sprPlayerAir`, `sprPlayerIdle`, `sprPlayerShoot` |
| Quái tuần tra | nhận đạn 16×16 | 24×24 | Rùa rộng 21, cao 10–11, đáy chân ở y = 20 | đi 4 | `sprGroundedTurtleWalk` |
| Quái gai | nhận đạn 14×12 | 32×32 | Cỡ `sprCrawler` của Downwell: cua mai vòm rộng 14 kể cả càng, cao 13 kể cả 3 gai ngắn, đáy chân ở y = 24 (Lead, 15-12-2026) | đi 4 | `sprCrawler` |
| Gem | 8×8 | 16×16 | 6×6, kể cả viền là 8×8, vừa khít thân va chạm (Lead chốt 15-12-2026, cỡ `sprGemS`) | xoay 4 | `sprGemS` |
| Lửa khi bắn | không có | 16×16 | Khoảng 14×10, vàng lõi trắng, không viền | chớp 3 | `sprMuzzleflash1` |
| Đạn | 4×8 | 8×16 | Khoảng 4×8 | 1 | `sprBullet1` |
| Đạn Frenzy | 4×8 | 16×16 | Khoảng 8×12, vàng lõi trắng | 1 | `sprBullet1` |
| Khối phá được (2 loại) | 16×16 | 16×16 | Kín ô, có vết nứt. **Loại có gem** có hình thoi gem nhỏ ở giữa, **loại không gem** thì không có. Hai loại khác nhau bằng hình dạng chứ không chỉ bằng màu (người mù màu vẫn phân biệt được). Placeholder: `breakable_block.tscn` (cam) và `breakable_block_plain.tscn` (nâu xỉn) | 1 mỗi loại | |
| Gem lớn (placeholder) | 32×32 | 32×32 | Khối đá 32×32 có gem xanh lam lớn bên trong, kín ô, có vết nứt. Hiện là hình đa giác tạm | 1 | không có |
| Gai địa hình | 12×16 | 24×24 | 16×16, y từ 4 đến 20. Chân gai rộng kín ô, đầu nhọn chạm y = 4. Không viền cạnh đáy | 1 | `sprSpikeTrap` |
| Tile | 16×16 | 16×16 | Kín ô, viền nằm trong ô, chỉ vát góc và khuyết nhẹ ở đáy | 16 ô và 4 mảnh góc lõm | `sprTile2` |

Hình lớn hơn vùng va chạm một chút thì được. **Hình nhỏ hơn vùng gây sát thương thì không**, vì người chơi sẽ thấy trúng oan.

## 5. Cách làm và thứ tự

Làm **từng vật một**: vẽ 2–3 dáng 1 frame → Lead chọn → vẽ đủ frame → gắn vào game → rơi thử → sang vật tiếp theo.

| # | Vật | File |
| :-- | :-- | :-- |
| 1 | Mèo (**đã gắn vào game**) | `assets/sprites/player/player_idle.png`, `player_fall.png`, `player_shoot.png`, `assets/sprites/fx/muzzle_flash.png` |
| 2 | Tileset | `assets/tilesets/upper_caverns.png` |
| 3 | Quái tuần tra (**đã gắn vào game**) | `assets/sprites/enemies/patrol_walk.png` |
| 4 | Quái gai (**đã gắn vào game**) | `assets/sprites/enemies/spiked_walk.png` |
| 5 | Gem (**đã gắn vào game**) | `assets/sprites/pickups/gem.png` |
| 6 | Gai, khối phá được, đạn | `assets/sprites/hazards/terrain_spikes.png`, `assets/sprites/breakables/breakable_block.png`, `assets/sprites/projectiles/bullet.png`, `bullet_frenzy.png` |

Động tác chạy, nhảy, trúng đòn và chết của mèo làm sau (VS-31).

**Đạt khi:** rơi ở tốc độ tối đa mà vẫn nhận ra ngay chỗ đáp, quái nào dẫm được và gem ở đâu.

### Tileset (VS-30)

Level Designer vẫn chỉ đặt `rock`. Code tự chọn ô khi tạo màn (`scripts/levels/terrain_art.gd`, TDD 7), dựa vào tám ô xung quanh, kể cả ở chỗ nối hai chunk. Phía ngoài giếng tính là đất, khối phá được tính là trống. Vị trí ô đã chốt theo code, đổi là hình trong game sai:

| | Cột 0: trống bên trái | Cột 1: hai bên đều là đất | Cột 2: trống bên phải | Cột 3: trống cả hai bên |
| :-- | :-- | :-- | :-- | :-- |
| **Hàng 0: trống phía trên** | Góc trên trái | **Mặt trên** | Góc trên phải | Đỉnh cột |
| **Hàng 1: trên dưới đều là đất** | **Mép trái** | **Ruột đất** | Mép phải | Thân cột |
| **Hàng 2: trống phía dưới** | Góc dưới trái | **Mép dưới** | Góc dưới phải | Chân cột |
| **Hàng 3: trống cả trên và dưới** | Đầu trái platform mỏng | Giữa platform mỏng | Đầu phải platform mỏng | Ô đơn lẻ |

**Hàng 4: mảnh góc lõm**, nền trong suốt, vẽ đè lên ô đất khi hai ô kề đều là đất mà ô chéo trống. Cột 0: chéo trên trái. Cột 1: chéo trên phải. Cột 2: chéo dưới trái. Cột 3: chéo dưới phải. Một ô có thể cần nhiều mảnh cùng lúc.

- **Đường bao gọn:** cạnh gần như thẳng, chỉ vát góc 1–3 px và khuyết nhỏ 1 px ở đáy. Phần khuyết để trong suốt. Mặt trên luôn phẳng, sát mép ô, để thấy rõ chỗ đáp.
- **Phía trống:** 1 px viền đen chạy theo đường bao, rồi tới đá. Phía là đất: không vẽ gì.
- **Họa tiết:** viên đá nhỏ, nghiêng, to nhỏ khác nhau, xếp so le thành hàng cao 4 px (3 px đá, 1 px khe đen). Mọi ô dùng chung một lưới đá nên ghép vào nhau là khớp hàng.
- **Mặt trên:** hàng đá trên cùng màu trắng, dày 3 px, liền nhau ở cạnh trên. Từ hàng thứ hai trở xuống màu xám.
- **Vách và đáy:** đá xám, thưa dần vào trong khoảng 7–12 px. Không dùng trắng, để mèo và quái trắng nổi lên.
- Viền làm mặt đất nhìn thấp hơn vùng va chạm 1 px, như Downwell.

## 6. Xuất file và gắn vào game

- PNG nền trong suốt, cỡ 1×. Nhiều frame thì xếp một hàng ngang, khung bằng nhau, không chừa khoảng giữa.
- Tên file chữ thường: `<vật>_<động tác>.png`. File `.aseprite` để cạnh, cùng tên.
- Chạy `git lfs install` một lần trước khi commit ảnh. Commit kèm file `.import`.
- Không ghi đè `assets/tilesets/grey_box.png`: mọi chunk đang dùng nó.
- Mèo và quái vẽ quay sang **phải**. Code đã lật hình khi đi sang trái. Quái gai dùng chung `patrol_enemy.gd` với quái tuần tra, nên khi gắn chỉ cần thêm node `AnimatedSprite2D` tên `Sprite` có vòng `walk`.
- Quái tuần tra màu trắng nên nháy trắng sẽ không thấy: nó nháy vàng `#FFE14D` (`hit_flash_color`, `death_flash_color`). Quái gai màu đỏ, vẫn nháy trắng.
- **Nhịp của mèo** (ms mỗi frame): idle 320, 180, 320, 180 (lặp). Rơi 80, 100, 80 (lặp). Bắn 60, 65, 70, 90 (không lặp, giữ frame cuối). Lửa 40, 35, 35 (một lần rồi tắt).
- **Nhịp của quái tuần tra** (ms mỗi frame, đề xuất): đi 150, 120, 150, 120 (lặp), khớp với tốc độ 15 px/s. Frame 1 và 3 là bước dài, giữ lâu hơn frame thu chân. Quái đứng yên (`patrol_distance` = 0) dừng ở frame 2, dáng thu chân.
- **Nhịp của quái gai** (ms mỗi frame, đề xuất): đi 180, 150, 180, 150 (lặp). Frame 1 đứng, frame 2 và 4 nhún xuống 1 px gập chân như `sprCrawler`, frame 3 giơ càng.
- **Nhịp của gem** (ms mỗi frame, đề xuất): xoay 150, 100, 100, 100 (lặp). Frame 1 đứng thẳng, giữ lâu hơn. Frame 2 nghiêng phải, frame 3 nhìn từ mặt trên, frame 4 nghiêng trái: viên ngọc lăn như `sprGemS`, không xoay phẳng. Mặt trắng luôn ở nửa trên vì ánh sáng từ trên xuống.
- Mỗi phát bắn phải chạy lại dáng bắn và lửa từ frame 1, kể cả khi lần trước chưa xong.

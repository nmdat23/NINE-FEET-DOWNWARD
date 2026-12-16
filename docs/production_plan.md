# Kế hoạch sản xuất

Cập nhật: 13-12-2026. Tài liệu liên quan: `Nine_Feet_Downward_GDD_v1.0.md` (GDD v1.2), `technical_design.md`, `prototype_parameters.md`, `level_metrics.md`.

Dự án không có deadline cho từng mốc, nên mỗi giai đoạn chỉ kết thúc khi đạt **điều kiện qua**, không theo ngày. Mỗi giai đoạn vẫn nên tự đặt một timebox nội bộ, vì scope phình to là rủi ro lớn nhất (GDD 12.5). Hết timebox mà chưa qua thì cắt phần **nên có** trước, không kéo dài phần bắt buộc.

---

## 1. Vai trò

| Vai trò | Phụ trách |
| :-- | :-- |
| **Lead** | Lên kế hoạch, chốt quyết định thiết kế. Code gameplay: player, vũ khí, quái, boss. Ghép các phần lại với nhau, review PR |
| **Systems Programmer** | Code hệ thống: gem, đồ vật phá được, HUD, menu, shop, upgrade, Frenzy, xếp chunk (`ChunkStack`), save và unlock. Tổ chức playtest |
| **Artist** | Style guide, sprite, tileset, UI, VFX, **âm thanh** (chọn SFX và nhạc, FP-07a) |
| **Level Designer** | Thiết kế và dựng chunk, kiểm tra chunk theo GDD 3.10. Giữ bộ sinh map ngẫu nhiên (`ChunkLoader`, `BiomeData`) |

**Âm thanh (FP-07a, chốt 07-12-2026): Artist phụ trách, dùng asset miễn phí.** Lý do: Artist đã xong art cơ bản và giữ style guide, nên giữ được cảm giác thống nhất giữa hình và tiếng (GDD 9.1). Lead đang gánh FP-05, FP-07 và review, Level Designer đang ở đường dài nhất (FP-21 đến FP-23), Systems Programmer đã có nhiều việc code ở Giai đoạn 2.

- **Artist** chọn SFX và nhạc, đặt vào `assets/audio/sfx/` và `assets/audio/music/` theo quy ước đặt tên, và ghi nguồn, tác giả, license của từng file vào `assets/audio/CREDITS.md`. Chỉ nhận license **CC0** hoặc **CC-BY**, không nhận NC, ND hay "chỉ dùng cá nhân". CC-BY thì tên tác giả phải có trong credits của game.
- **Gắn vào game: người phụ trách tính năng tự gắn** âm thanh của tính năng đó, theo quy tắc sửa `.tscn` ở mục 3.7. Lead gắn tiếng cho player, vũ khí, quái. Systems Programmer gắn cho gem, đồ vật phá được, UI, shop, và làm `MusicPlayer` (TDD 6). Mọi `AudioStreamPlayer` dùng bus `Music` hoặc `SFX` (TDD 2.5).
- **Thứ tự ưu tiên:** trước hết là SFX cho các hành động ở GDD 2.7 (bắn, trúng quái, quái chết, nhặt gem, mất máu, tiếp đất), sau đó tới nhạc. Giai đoạn 2 bị trễ thì cắt nhạc theo từng biome trước, giữ SFX.
- Artist chọn file được ngay trong Giai đoạn 1. Gắn vào game là việc của Giai đoạn 2.

---

## 2. Tổng quan các giai đoạn

| Giai đoạn | Mục tiêu | Điều kiện qua |
| :-- | :-- | :-- |
| **0. Đóng prototype** | Chốt thông số và luật chơi | Đạt H-01, H-02 khi cho người lạ chơi. Ghi kết quả (ai chơi, ngày nào, đạt hay không) vào `prototype_parameters.md` trước khi bắt đầu kickoff |
| **1. First Playable** | Đủ bộ tính năng MVP ở GDD 12.2: thêm đồ vật phá được, gem và màn mở đầu grey-box | Xem mục 3.6 |
| **2. Vertical Slice** | Một biome hoàn chỉnh với art bản cuối (GDD 12.3) | Người lạ chơi thấy vui và đọc được tình huống (H-03, H-04, H-05) |
| **3. Sản xuất nội dung** | Các biome còn lại, đủ roster quái, boss | Game chơi được từ đầu tới cuối |
| **4. Alpha, Beta, RC** | Cân bằng, sửa lỗi, hoàn thiện | Đạt GDD 13.5 |

---

## 3. Giai đoạn 1: First Playable

### 3.1. Phạm vi

GDD 12.2 yêu cầu: một đoạn underground grey-box, placeholder cat/mech, di chuyển, nhảy, trọng lực, camera bám theo, một vũ khí bắn xuống, một loại quái, **một đồ vật phá được**, **nhặt gem**, máu, và đạt được kiểu thua duy nhất (hết máu).

Timebox: **___ tuần** (Lead điền khi kickoff).

Prototype đã có gần hết. Phần còn thiếu là **đồ vật phá được, gem, và màn mở đầu** thiết kế theo GDD 4.2, cộng với `game.tscn` để có chỗ đặt gem, đạn và HUD. Màn prototype hiện tại chỉ để thử cơ chế, chưa được thiết kế để dạy người chơi.

| Nhóm | Nội dung | Mục |
| :-- | :-- | :-- |
| **Bắt buộc** | Phần GDD 12.2 còn thiếu. Chưa xong thì chưa qua giai đoạn | 3.3 |
| **Nên có** | Không có trong GDD 12.2, nhưng làm bây giờ thì Giai đoạn 2 nhẹ hơn: HUD, màn Run Results, lưu gem, ghép chunk, phản hồi, build Windows, art bản đầu | 3.4 |
| **Chưa làm** (để Giai đoạn 2) | Shop, upgrade, Gem High và Frenzy, ghép chunk **ngẫu nhiên**, main menu, pause, settings, quái mới, hazard, art bản cuối, âm thanh, unlock. Riêng ghép chunk ngẫu nhiên đã có **bản nháp** trên main (`ChunkLoader`, `BiomeData`, `resources/biomes/upper_caverns.tres`, PR #17, 07-12-2026): `game.tscn` chưa dùng, các luật sinh map (số phòng power-up, shop, gem lớn) đã được FP-07 xác nhận (GDD 3.8, D-20); khoảng cách giữa các phòng vẫn là số tạm, tune khi playtest | |

Phần nên có làm song song khi còn người rảnh. Không được để phần nên có làm chậm phần bắt buộc. Ở giai đoạn này gem **chỉ dùng để đếm**.

Art **không bắt buộc**, vì GDD 12.2 ghi rõ là placeholder và grey-box. Dù vậy Artist không nên ngồi chờ: Vertical Slice cần art bản cuối, và art là khâu mất nhiều thời gian nhất.

### 3.2. Kickoff (bắt buộc, Lead làm trước vì các vai trò khác phải chờ)

**Xong 27-11-2026.** FP-01 và FP-02: `level_metrics.md`, kèm `chunk_template.tscn`, tileset `grey_box` và `test_chunk_standard.gd`. FP-03: mục 3.7 và bảng signal ở TDD 2.4. Đã chốt: dựng chunk bằng `TileMapLayer`, quái và đồ vật đặt thẳng vào chunk, Giai đoạn 1 không có gem nằm sẵn. Playtest H-01/H-02 với người lạ vẫn chưa làm (Giai đoạn 0), nên số liệu có thể còn đổi.

| ID | Việc | Ai cần |
| :-- | :-- | :-- |
| **FP-01** | **Metrics sheet:** độ cao nhảy, tốc độ rơi tối đa, lực hãm của một phát bắn và của cú hãm khi hết đạn, khoảng cách ngang nhảy tới được, tầm nhìn camera, kích thước tile và hitbox của player. Lấy từ `prototype_parameters.md` sau khi đã tuning, ghi rõ là đã chốt | Level Designer, Artist |
| **FP-02** | **Quy chuẩn chunk** (Lead, Level Designer và Systems Programmer cùng chốt): kích thước, vị trí lối vào và lối ra, cách đặt quái và đồ vật phá được, chunk có chứa gem không. Đã chốt dựng địa hình bằng `TileMapLayer` với tileset `grey_box` (xem 3.2) | Level Designer, Systems Programmer |
| **FP-03** | Bảng sở hữu file (mục 3.7, bỏ 09-12-2026) và danh sách signal trong `Events`. Hiện đã có `run_started`, `run_ended`, `gem_collected`, `player_health_changed`. Chốt **một** nơi duy nhất phát `run_ended` (xem FP-04a) | Cả nhóm |

FP-02 đã chọn: quái và đồ vật **đặt thẳng trong chunk**, như các section của prototype. Đặt qua `Marker2D` rồi spawn ngẫu nhiên thì để sang Giai đoạn 2.

### 3.3. Bắt buộc

| ID | Vai trò | Việc | Chi tiết |
| :-- | :-- | :-- | :-- |
| **FP-10** | Systems Programmer | Gem (`scenes/pickups/gem.tscn`) | **Xong 05-12-2026.** Layer `pickup`, mask `player` và `world` (TDD 5.3): rơi xuống thì đậu lại trên đất, không rơi xuyên. Khi rơi ra thì văng nhẹ rồi rơi xuống, tự hút về player khi tới gần. Thông số đặt trong Resource riêng ở `resources/pickups/`, giá trị ở `prototype_parameters.md` mục 1.6 (`amount` 1, `magnet_radius` 48 px; các giá trị còn lại đề xuất trong PR). Gem **không** tự biến mất theo thời gian (D-07). Khi nhặt thì phát `Events.gem_collected(amount)` đúng một lần rồi biến mất |
| **FP-11** | Systems Programmer | `GemDropper` (`scripts/components/`) | **Xong 05-12-2026.** Nghe `HealthComponent.died` rồi sinh N gem vào container trong group `Groups.PICKUPS`, tìm bằng `get_tree().get_first_node_in_group()`, không sinh vào chính quái. Không tìm thấy container thì `push_error()` và không sinh gì (TDD 4.1). Có test: quái chết thì gem nằm dưới node trong group `pickups` |
| **FP-12** | Systems Programmer | Đồ vật phá được | **Xong 05-12-2026.** Layer `breakable`. Player đứng được lên trên (mask của player đã có `breakable`), đạn bắn vỡ được (mask của đạn cũng đã có). Dùng `HealthComponent` và `GemDropper`. Nhìn phải khác tường thường dù chỉ là placeholder (GDD 3.5, 7.2) |
| **FP-13** | Systems Programmer | Đếm gem | **Xong 05-12-2026.** `RunState` giữ số gem của run hiện tại, `reset()` khi bắt đầu run. Số gem hiện trên debug overlay, như vậy là đủ cho QA-GEM-01. `RunState` là nơi duy nhất ghi số gem và phát `RunState.gems_changed(total)`. HUD và debug overlay nghe signal này (TDD 2.4). `reset()` cũng phát `gems_changed(0)`, và không node nào trong `game.tscn` đọc `RunState` trong `_ready()`, vì `run_started` phát sau `_ready()` của các node con (TDD 2.4, thứ tự đầu run) |
| **FP-04a** | Lead | Chuẩn bị kiến trúc cho `game.tscn` | **Xong 28-11-2026.** (1) ~~Quái chết vì stomp phải đi qua `HealthComponent`, để `died` luôn được phát và `GemDropper` chạy được~~ (đã xong: `HealthComponent.kill()`). (2) Đạn đang gắn vào `get_tree().current_scene` (`weapon_mount.gd`): đổi sang container trong group `Groups.PROJECTILES` (TDD 4.1). Tạo `scripts/game/groups.gd`, thêm node `Projectiles` và `Pickups` có group vào `test_level.tscn`. (3) `Player.die()` đang tự phát `Events.run_ended`: chuyển sang `game.gd` để signal chỉ phát một lần, tránh cộng gem hai lần ở FP-17 |
| **FP-04** | Lead | `game.tscn` **bản tối thiểu** | **Xong 28-11-2026** (`scenes/game/game.tscn`; từ 07-12-2026 `LevelChunks` là `ChunkStack` xếp các chunk trong `upper_caverns/`, mục 3.5). Dựng theo cây scene ở TDD mục 4 (World / LevelChunks / Player / Enemies / Projectiles / Pickups / Camera / HUD), chưa cần HUD thật. `game.gd` là nơi duy nhất phát `Events.run_ended` khi nhận `player.died`. Đặt làm main scene. `World/Projectiles` và `World/Pickups` có group theo TDD 4.1, kèm test kiểm mỗi group có đúng một node. FP-11 cần node `Pickups`, FP-14 và FP-16 cần `game.gd` và `LevelChunks` |
| **FP-06** | Lead | Quái rơi gem | Gắn `GemDropper` vào `patrol_enemy.tscn`. **Xong 06-12-2026.** Đã chốt: 3 gem mỗi con, bắn chết hay stomp đều rơi. Quái gai (`spiked_enemy.tscn`) cũng rơi 3 gem (`prototype_parameters.md` 1.6) |
| **FP-20** | Level Designer | Làm quen công cụ | **Xong 07-12-2026.** Nhân bản `chunk_template.tscn`, vẽ bằng `TileMapLayer` với tileset `grey_box`, chạy `test_chunk_standard` (`level_metrics.md` mục 6.1) |
| **FP-21** | Level Designer | **Màn mở đầu** theo GDD 4.2 | Chunk cố định `intro.tscn` theo quy chuẩn ở `level_metrics.md` mục 6. Dạy theo thứ tự: di chuyển và nhảy, bắn một quái đơn giản, gem và đồ vật phá được, cuối cùng là một đoạn rơi dài có quái gai bên dưới, dạy bắn để hãm và chọn chỗ đáp. Bỏ qua phần upgrade và mua đồ, vì shop để sang Giai đoạn 2. **Đặc tả chi tiết (chốt 07-12-2026): `level_metrics.md` mục 7**: không có chữ hướng dẫn, chiều cao do Level Designer quyết, 4 đoạn, đoạn 2 không bắt buộc giết quái, đoạn 3 bắt buộc phá khối |
| **FP-23** | Level Designer | Checklist cho màn (GDD 3.10) | Chỉ những thứ phải chơi thử mới biết (`level_metrics.md` mục 6.5): không có sát thương bắt buộc, không có cú rơi bất khả thi. Luật hình học đã có `test_chunk_standard` kiểm |
| **FP-08** | Lead | Review PR | Mỗi PR có test trong `tests/unit/` và chạy qua hết test |

Lead làm **FP-04a → FP-04 ngay sau kickoff**, trước các việc thiết kế như FP-07, vì Systems Programmer cần `game.tscn` từ FP-11. FP-10 không phụ thuộc FP-04 nên Systems Programmer bắt đầu được ngay.

Làm theo thứ tự **FP-10 → FP-11 → FP-12**, vì Level Designer cần đồ vật phá được để đặt vào màn. FP-12 đã xong, nên Level Designer đặt thẳng `breakable_block.tscn`, không dùng ô `breakable_marker` nữa (`level_metrics.md` 6.4).

### 3.4. Nên có

Thứ tự trong bảng là thứ tự ưu tiên.

| ID | Vai trò | Việc | Chi tiết | Vì sao nên làm bây giờ |
| :-- | :-- | :-- | :-- | :-- |
| **FP-07** | Lead | **Thiết kế economy** | **Xong 09-12-2026** (GDD v1.4, D-09, D-19 đến D-21): không có điểm. Frenzy tự bật khi streak gem đạt 30, tắt khi hết timer 5 s, tăng damage súng 10 → 15, giữ nguyên tốc bắn và recoil. Shop chỉ bán đồ tiêu hao, upgrade chỉ lấy ở phòng power-up (chọn 1 trong 3, miễn phí). Mỗi biome có 1 shop ở nửa sau, 1–2 phòng power-up, 0–3 gem lớn. Unlock là bảng màu và hard mode. Còn chờ playtest: số gem của một đơn vị giá và các mốc unlock (GDD 3.8) | **Phải xong trước Giai đoạn 2**, vì Systems Programmer cần nó để làm shop. GDD 12.5 yêu cầu chốt economy trước khi sản xuất nội dung |
| **FP-07b** | Lead | Đổi thang damage theo D-19 | **Xong 09-12-2026.** Súng thường 10 damage, quái thường 15 máu, khối phá được 10 máu (`basic_blaster.tres`, `patrol_enemy.tscn`, `spiked_enemy.tscn`, `breakable_block.tscn`). Quái nháy hoặc khựng ngắn mỗi lần trúng đạn mà chưa chết (nghe `HealthComponent.damaged`). Sửa test nào giả định một viên là chết, cập nhật `prototype_parameters.md`. Nhánh `fix/...` riêng | Súng thường không được giết quái bằng một phát (Lead, 09-12-2026). Frenzy (D-09) cần quái nhiều máu mới có tác dụng |
| **FP-07c** | Lead | Danh sách upgrade cho phòng power-up | **Xong 10-12-2026** (GDD v1.5, D-22): 13 upgrade, đa số chuyển thể từ Downwell, chia 5 nhóm (thêm nhóm tiện ích). Vertical slice làm 9 món. Hai món cần xác quái nằm lại (Xác bom, Ăn xác) để sau vertical slice. Không có upgrade cộng thẳng damage, đạn tối đa hay máu tối đa. Danh sách và số khởi điểm ở GDD 3.9 | **Phải xong trước Giai đoạn 2**, vì Systems Programmer cần nó để làm upgrade |
| **FP-07a** | Lead | Quyết định âm thanh | **Xong 07-12-2026:** Artist phụ trách, dùng asset miễn phí CC0/CC-BY, người phụ trách tính năng tự gắn (mục 1) | **Phải xong trước Giai đoạn 2** (GDD 2.7) |
| **FP-30** | Artist | Style guide | Palette biome 1 và màu của các vật quan trọng với gameplay (player, quái, đạn, gem, hazard). Quy tắc viền. Quy tắc dễ đọc theo GDD 7.3: phân biệt bằng hình dạng, không chỉ bằng màu | Art là khâu dài nhất của Giai đoạn 2. Làm được ngay, không phụ thuộc gì |
| **FP-31** | Artist | Bảng kích thước | Sprite so với hitbox của player, quái, gem, đạn, tile 16 px. Dựa trên D-15 (640×360, giếng 224 px) và TDD 11.2 | Tránh vẽ sai kích thước rồi phải vẽ lại |
| **FP-32** | Artist | Thử độ dễ đọc | Không làm mockup (Lead, 13-12-2026). Vẽ và thử trong game từng vật một, theo thứ tự ở `docs/art/style_guide.md` mục 5 (Lead, 14-12-2026) | Phát hiện sớm nếu sprite khó đọc khi rơi nhanh |
| **FP-14** | Systems Programmer | HUD (`scenes/ui/hud.tscn`, cần FP-04) | **Xong 05-12-2026.** Máu (nghe `Events.player_health_changed`), ammo (`game.gd` nối `player.ammo_changed` vào HUD), gem. Không che mất phía dưới màn hình. Debug overlay vẫn giữ, bật tắt bằng một phím | Người chơi thử không phải đọc debug overlay |
| **FP-15** | Systems Programmer | Màn Run Results | **Xong 05-12-2026.** Lý do chết viết dễ hiểu ("Hết máu"), gem của run này, tổng gem, nút chơi lại | Giúp người chơi hiểu vì sao mình chết (rủi ro ở GDD 12.5) |
| **FP-05** | Lead | Phản hồi theo GDD 2.7 | **Xong 08-12-2026.** Quái nháy và khựng khi trúng đạn, player phản ứng khi mất máu, hiệu ứng khi đáp lên gai. Screen shake có nút tắt (GDD 8.6). Lúc làm FP-05 quái chỉ 1 máu nên "trúng đạn" là lúc chết: nháy trắng 0,08 s rồi mới biến mất. Từ FP-07b quái 15 máu, trúng mà chưa chết thì nháy 0,06 s và đứng yên. Mất máu thì cả game dừng 0,1 s và rung mạnh, giết quái rung nhẹ, không rung khi bắn. F4 bật/tắt rung, giữ qua R; màn settings Giai đoạn 2 thay F4 và lưu qua `SaveData`. Camera đi theo player cả lên lẫn xuống như Downwell, lệch cố định 40 px, không nhìn trước theo tốc độ rơi (TDD 10, Lead chốt 08-12-2026). Thêm `Events.enemy_killed` (TDD 2.4). | Playtest đánh giá cảm giác chính xác hơn |
| **FP-17** | Systems Programmer | `SaveData` | **Xong 05-12-2026.** Đọc và ghi `user://save.cfg` có trường `version`. Cộng tổng gem **trước khi** hiện màn kết quả (TDD mục 9). Bấm R giữa run là bỏ run: không có `run_ended`, không cộng gem (TDD 2.4) | Làm được ngay phần gem của QA-RESET-01 |
| **FP-16** | Systems Programmer | Ghép chunk theo thứ tự cố định | **Xong 05-12-2026.** `LevelChunks` nhận một danh sách chunk rồi xếp chồng theo chiều dọc bằng `LevelChunk.height_px()`, đúng quy chuẩn FP-02. Tự chỉnh `limit_bottom` của camera | Sang Giai đoạn 2 chỉ cần đổi sang chọn ngẫu nhiên |
| **FP-22** | Level Designer | 3–5 chunk thường | **Xong, đã chơi thử** (ghi nhận 13-12-2026, PR #25): 7 chunk (`chunk_1_1` đến `chunk_1_4`, `chunk_2_1` đến `chunk_2_3`), đều có quái, 6 chunk có đồ vật phá được (trừ `chunk_2_2`) | Thử quy chuẩn chunk, có sẵn vật liệu để ghép ngẫu nhiên |
| **FP-33** | Artist | Danh sách asset (GDD 7.4) | Mỗi asset có ID và tên file | Dùng để lên kế hoạch art cho Giai đoạn 2 |
| **FP-09** | Systems Programmer | Build Windows | **Xong 05-12-2026.** Tạo export preset (TDD mục 10). Chuyển từ Lead sang để giảm tải cho Lead, Lead chỉ duyệt phần sửa `project.godot` / `export_presets.cfg` | Cho người ngoài nhóm chơi thử dễ hơn |

Artist xuất file vào `assets/` theo quy ước đặt tên. Artist hoặc người phụ trách tính năng thay placeholder bằng sprite, theo quy tắc sửa `.tscn` ở mục 3.7.

### 3.5. Ghép lại

Lead ghép màn mở đầu, gem và đồ vật phá được vào `game.tscn` (FP-04). **Phần 1 xong 06-12-2026** (PR #15): HUD và màn Run Results đã gắn vào `game.tscn`. **Phần 2 xong 07-12-2026:** `World/LevelChunks` là `ChunkStack` với danh sách cố định `intro` → `chunk_1_1` → `chunk_1_3` → `chunk_2_3` → `chunk_2_2` → `end` (TDD 7, đổi 11-12-2026 ở PR #25), thay cho các section của prototype. Level Designer sửa chunk nào thì `game.tscn` tự dùng bản mới. Chunk shop, power-up và gem lớn chưa có trong danh sách vì các vật đó chưa có. **Đáy màn (chốt 07-12-2026):** chunk `end` vẫn giữ lỗ thoát theo quy chuẩn, nên `game.gd` đặt sàn `World/LevelFloor` ngay dưới chunk cuối (TDD 7). Player đáp xuống đó và đứng lại, bấm R để chơi lại. Tới đáy **không** kết thúc run trong First Playable; từ VS-02 (13-12-2026) thì đáp xuống đáy là thắng (D-24).

**Đã chốt 07-12-2026:** không dựng lại các section của prototype thành chunk, vì Level Designer đã dựng bộ chunk mới trong `upper_caverns/`. Sau phần 2, Lead xóa `scenes/levels/sections/` và `prototype_level.tscn` (**xong 07-12-2026**). `test_level.tscn` giữ lại làm phòng thử nhanh.

### 3.6. Điều kiện qua

**Bắt buộc:**

- [ ] Màn mở đầu dạy đủ theo `level_metrics.md` mục 7 (bản cụ thể của GDD 4.2, không có bước mua đồ). Systems Programmer cho 3–5 người mới chơi thử theo GDD 13.2 (các task 1, 2, 3, 6, 7): **họ làm được hết mà không cần ai giải thích**.
- [ ] Diệt quái và phá đồ vật đều rơi ra gem, nhặt được, số gem tăng đúng (QA-GEM-01, trừ phần Gem High).
- [ ] Hết máu thì thua (QA-DEATH-01). Tiếp đất ở tốc độ tối đa không mất máu (QA-LAND-01).
- [ ] Camera cho thấy đủ phía dưới trong màn mở đầu (QA-CAM-01). R chơi lại được.
- [ ] Test tự động chạy qua hết:
  ```bash
  godot --headless --path . --import
  godot --headless --path . res://tests/run_tests.tscn
  ```

**Nên có** (không chặn việc qua giai đoạn, phần nào chưa xong thì chuyển sang Giai đoạn 2):

- [x] FP-07 (economy) đã ghi vào GDD (09-12-2026). Phần này **chặn việc bắt đầu shop** ở Giai đoạn 2.
- [ ] HUD thay được debug overlay, màn kết quả hiện đúng thua hay thắng.
- [ ] Phần gem của QA-RESET-01: tắt game ngay ở màn kết quả, mở lại thì tổng gem vẫn còn.
- [ ] Sprite bản đầu đọc rõ khi đang rơi ở tốc độ tối đa.
- [ ] Build Windows chạy được trên máy khác.

### 3.7. Sửa file

**Chốt 09-12-2026: không còn bảng sở hữu file.** Ai cũng sửa được mọi file. Một thay đổi được đánh giá bằng việc tính năng có hợp lý và đầy đủ không, không phải bằng việc ai viết file đó. Vai trò ở mục 1 chỉ cho biết ai phụ trách mảng nào (để giao task và biết hỏi ai), không giới hạn ai được sửa file nào.

Những gì vẫn giữ:

- **Nhánh và PR** theo ba mức ở `code_workflow.md` 1.2. Cả bộ test phải pass trước khi mở PR.
- **`.tscn`: mỗi lúc chỉ một người sửa một scene.** Trước khi sửa một scene, báo nhóm, để không có hai người cùng sửa. Merge conflict trong `.tscn` rất khó gỡ.
- **Hợp đồng giữa các hệ thống cần Lead duyệt:** thêm signal vào `Events` (FP-03), thêm input action, physics layer hay autoload (`project.godot`), đổi quy chuẩn chunk (`level_chunk.gd`, `chunk_template.tscn`, `test_chunk_standard.gd`).
- **Test hợp đồng:** không sửa test hợp đồng để code của mình pass. Test fail nghĩa là code đang phá hợp đồng: sửa code, hoặc hỏi Lead.
- **`tests/unit/`:** ai viết code thì viết test cho code đó. Mỗi file test đặt theo tên script được test (`test_<script>.gd`).
- **Tileset:** Giai đoạn 2, Artist giao atlas 16 ô `assets/tilesets/upper_caverns.png` (`docs/art/style_guide.md` mục 5). Code tự chọn ô khi tạo màn (Lead, 13-12-2026), chunk vẫn chỉ dùng `rock`.

### 3.8. Thứ tự phụ thuộc

```
Bắt buộc:
FP-01, 02, 03 (kickoff) ──┬─► Level Designer: FP-20 ─► FP-21 ─► FP-23 ───────┐
                          ├─► Systems: FP-10 ─┬─► FP-11 ─► FP-12 ─────────────┼─► Ghép lại ─► Playtest
                          │                   └─► FP-13 ──────────────────────┤
                          └─► Lead: FP-04a ─► FP-04 ─┬─► (FP-11 cần Pickups)  │
                                                     └─► FP-06 (sau FP-11) ───┘

Nên có (song song, khi còn người rảnh):
Lead:      FP-07, FP-07a (phải xong trước Giai đoạn 2) ─► FP-05 ─► FP-07b, FP-07c
Systems:   (sau FP-13 và FP-04) FP-14 ─► FP-15 ─► FP-17 ─► FP-16 ─► FP-09
Level:     (sau FP-21) FP-22
Artist:    FP-30 (làm ngay) ─► FP-31 (theo D-15) ─► FP-32 ─► FP-33
```

Trình tự code của từng người. Cột "Mở khóa" cho biết ai đang chờ bước đó, nên **không đổi thứ tự những bước có ghi người chờ**:

**Lead**

| # | Task | Cần trước | Mở khóa |
| :-- | :-- | :-- | :-- |
| 1 | FP-01, 02, 03 (kickoff) | | Cả nhóm |
| 2 | FP-04a sửa kiến trúc | Kickoff | FP-04 |
| 3 | FP-04 `game.tscn` tối thiểu | FP-04a | Systems: FP-11 (`Pickups`), FP-14, FP-16 |
| 4 | FP-06 gắn `GemDropper` vào quái | FP-11 | Ghép lại |
| 5 | Ghép lại (mục 3.5) | Các việc bắt buộc | Playtest |
| — | FP-07, FP-07a, FP-05, FP-07b, FP-07c | | Không chặn ai, làm xen vào lúc chờ. FP-07, FP-07a và FP-07c phải xong trước Giai đoạn 2 |

**Systems Programmer**

| # | Task | Cần trước | Mở khóa |
| :-- | :-- | :-- | :-- |
| 1 | FP-10 gem | Kickoff | FP-11, FP-13 |
| 2 | FP-13 đếm gem | FP-10 | QA-GEM-01, FP-14 |
| 3 | FP-11 `GemDropper` | FP-10, FP-04 | Lead: FP-06. FP-12 |
| 4 | FP-12 đồ vật phá được | FP-11 | Level Designer đặt vào màn mở đầu |
| 5 | FP-14 HUD | FP-13, FP-04 | |
| 6 | FP-15 Run Results | FP-14 | |
| 7 | FP-17 `SaveData` | FP-15 | QA-RESET-01 |
| 8 | FP-16 ghép chunk thứ tự cố định | FP-04, FP-02 | Level Designer thử chunk FP-22 |
| 9 | FP-09 build Windows | | Playtest trên máy khác |

Nếu FP-04 chưa xong khi làm tới bước 3, Systems Programmer làm FP-12 trước bằng cách tạm sinh gem dưới node cha của đồ vật, rồi đổi sang `Pickups` khi có FP-04.

Đường dài nhất lúc kickoff là: kickoff → FP-04a → FP-04 → gem rơi vào `Pickups` (FP-11) → đồ vật phá được (FP-12) → Level Designer đặt vào màn mở đầu → playtest. Các bước tới FP-12 đã xong (05-12-2026). **Đường dài nhất hiện tại (07-12-2026): FP-21 màn mở đầu → FP-23 → playtest (mục 3.6).** Ghép lại phần 2 đã xong. FP-22 (đặt đồ vật phá được và quái vào chunk thường) làm song song, không được làm chậm FP-21.

---

## 4. Giai đoạn 2: Vertical Slice

Mục tiêu (GDD 12.3, 12.4): chứng minh **một biome** vui, đọc được tình huống và trông đúng art bản cuối. Mọi việc xoay quanh ba giả thuyết H-03 (gem và Frenzy có phản hồi dễ hiểu), H-04 (upgrade làm các run khác nhau), H-05 (camera cho thấy đủ phía dưới).

Mã task `VS-xx`, dải số theo vai trò như Giai đoạn 1: Lead 0x, Systems Programmer 1x, Level Designer 2x, Artist 3x.

### 4.1. Phạm vi

**Biome 1 (Tầng hang trên) trong vertical slice** (Lead, 10-12-2026). Một biome có 3 zone, độ khó tăng dần, zone sau thêm thứ mới so với zone trước:

```
 intro          chunk cố định, dạy chơi (FP-21)
 ── Zone 1 ──   kho chunk zone 1, dùng chung cho zone 1 của mọi biome
   power-up     ★ chắc chắn có, ở ranh giới zone 1 và zone 2
 ── Zone 2 ──   kho zone 2 của biome 1
   shop         ★ ở ranh giới zone 2 và zone 3 (nửa sau biome, D-20)
 ── Zone 3 ──   kho zone 3 của biome 1
 end            qua biome: run kết thúc với kết quả thắng (D-24)
```

Gem lớn (0–3) và phòng power-up thứ hai (tùy run) cũng đặt ở ranh giới zone, không chèn vào giữa zone. Độ dài zone và chỗ đặt từng phòng: `level_metrics.md` mục 6.7. Phần còn lại của cách chia zone là việc của Level Designer (VS-20).

| Mức | Nội dung |
| :-- | :-- |
| **Bắt buộc** | Gem streak và Frenzy (D-09), phòng power-up với 9 upgrade đánh dấu VS ở GDD 3.9 (D-22), shop (D-20), ghép chunk ngẫu nhiên theo zone, khoảng 12 chunk thường cho biome 1, gai địa hình (D-23), qua biome thì thắng (D-24), main menu, pause, settings, art bản cuối biome 1, SFX, chữ trong game bằng tiếng Anh (D-25) |
| **Nên có** | Streak dai và Thẻ hội viên (làm khi Frenzy và shop đã xong), icon các upgrade đã lấy trên HUD, nhãn zone ("1-2") trên HUD, `MusicPlayer` và nhạc biome 1 |
| **Chưa làm** (Giai đoạn 3 trở đi) | Biome 2–4, boss, unlock và hard mode (D-21), weapon module, Xác bom và Ăn xác (cần cơ chế xác quái), drone, đổi phím, chọn ngôn ngữ. Dơi, sứa, ốc gai khổng lồ và Crawler bò vách (D-29) |

### 4.2. Kickoff: quyết định của Lead

**Đã chốt 10-12-2026:**

- **Hazard biome 1 (D-23):** gai cố định trên địa hình. Chạm từ hướng nào cũng mất 1 máu và bị hất lên, không nạp đạn (Lead mở rộng 13-12-2026, trước đó chỉ tính lúc đáp lên). Dùng lại `SpikeTop` của quái gai (D-17).
- **Qua biome (D-24):** đáp xuống đáy biome (`World/LevelFloor`, dưới chunk `end`) thì `game.gd` phát `Events.run_ended(&"biome_cleared")`. Run Results hiện kết quả thắng, gem vẫn cộng vào tổng. Giai đoạn 3 đổi chỗ này thành chunk chuyển sang biome sau.
- **Ngôn ngữ trong game (D-25):** tiếng Anh. Docs của team vẫn viết tiếng Việt.
- **Signal (TDD 2.4):** `Events` thêm `frenzy_started()` và `frenzy_ended()`. `RunState` giữ streak: `streak_changed(streak)`, `streak_time_left` (HUD đọc mỗi frame), `add_upgrade(data)`, `has_upgrade(id)`, `upgrades_changed()`. `run_ended` thêm giá trị `&"biome_cleared"`.
- **Kiến trúc upgrade (TDD 8):** `RunState` tạo bản sao `WeaponData` và `PlayerTuning` mỗi run. Upgrade đổi số sửa bản sao trong `apply()`, upgrade thêm hành vi được hỏi bằng `RunState.has_upgrade(id)` tại đúng chỗ dùng. Có contract test: `.tres` gốc không đổi sau một run có upgrade.
- **Menu tối thiểu:** main menu (Play, Settings, Quit). Pause (Resume, Restart, Quit to menu): R giữa run chuyển vào đây. Settings: bật/tắt screen shake (thay F4), âm lượng SFX, toàn màn hình (thay F11), lưu qua `SaveData`.

**Đã chốt 13-12-2026:**

- **Chọn upgrade và mua đồ bằng một nút (D-26):** đứng yên trên đất cạnh phòng power-up hoặc shop thì nút nhảy thành nút mở bảng chọn. Trái/phải để chọn, bấm nút để lấy hoặc mua. Shop có ô thoát, power-up thì không. Hai phòng dùng chung một bảng chọn.
- **Cả game dừng** khi bảng chọn đang mở (D-26, Lead 14-12-2026): quái, đạn và timer gem streak đứng yên tới khi đóng bảng, nên người chơi không bị đánh và không mất Frenzy lúc đang chọn.
- **Gem đã tiêu vẫn tính vào tổng tích lũy (D-27):** `RunState` giữ hai số, gem đang có (để mua) và gem đã nhặt trong run. `SaveData` và Run Results dùng số đã nhặt (TDD 2.4, 9).
- **Gem lớn (D-28):** 30 máu, vỡ ra 30 gem, đủ để bật Frenzy nếu nhặt hết kịp giờ. Làm ở VS-16.
- **Giá tạm của shop:** 1× = 60 gem, tức 60 / 100 / 60 / 180 cho bốn món ở GDD 3.8. Ước tính từ khoảng 500 gem có trong một màn (chưa tính intro), giả định người chơi nhặt được một nửa. VS-06 chốt lại sau playtest.
- **VS-15 do Level Designer làm hết.** Luật lối ra của chunk đã bỏ, Level Designer tự quyết (`level_metrics.md` 6.3).
- **Zone và phòng đặc biệt:** mỗi zone cao khoảng 5 đơn vị, phòng đặc biệt có chỗ cố định ở ranh giới zone (`level_metrics.md` 6.7).
- **Số khởi điểm:** docs thiếu một thông số thì Systems Programmer và Level Designer tự chọn số khởi điểm, ghi "đề xuất" trong docs và trong mô tả PR. Lead duyệt khi review (`code_workflow.md` 1.1).
- **Tileset theo biome** (Lead, 14-12-2026): mỗi `BiomeData` chỉ định một atlas tileset, code dùng atlas đó khi tạo màn. Chunk vẫn vẽ bằng các ô của `grey_box`, nên chunk zone 1 dùng chung cho mọi biome mà không phải dựng lại. Vertical slice chỉ có một biome nên chỉ cần một atlas, VS-15 không phải làm phần này.
- **`game.gd` đưa bản sao chỉ số xuống** cho player và súng khi run bắt đầu (Lead, 14-12-2026, TDD 8).
- **Lộ trình 2 chặng** ở mục 4.5.

**Đã chốt 15-12-2026 (D-29):**

- **Rùa chỉ dẫm được** (GDD 6.3). Quái tuần tra là rùa: đạn chạm vào thì vỡ trên mai, có tia lửa và tiếng "keng", rùa không mất máu. Frenzy không có tác dụng với rùa. Code làm ở VS-08. Tới lúc đó game vẫn cho bắn chết rùa.
- **Quái gai (D-17) là Crawler** của GDD 6.3. Vertical slice chỉ làm bản đi ngang trên platform, bò vách để sau.
- **Vertical slice chỉ có hai quái:** rùa và quái gai. Dơi, sứa và ốc gai khổng lồ để sang Giai đoạn 3 (mục 4.1).
- **Màn mở đầu:** đoạn 2 dạy dẫm bằng rùa, đoạn 3 dạy bắn bằng đồ vật phá được, đoạn 4 dạy bắn và hãm trên quái gai (`level_metrics.md` mục 7.3). Level Designer sửa ở VS-25.

**Còn mở:**

| Việc | Ai chốt | Chặn |
| :-- | :-- | :-- |
| Số gem của một đơn vị giá (GDD 3.8) | Lead, sau playtest có chunk đủ quái | Giá shop bản cuối. Trong lúc chờ, VS-14 dùng số tạm 1× = 60 gem |

### 4.3. Task

**Lead**

| ID | Việc | Chi tiết |
| :-- | :-- | :-- |
| **VS-01** | Ghép chunk ngẫu nhiên vào `game.tscn` | **Xong 13-12-2026.** `game.gd` gọi `ChunkLoader` với `upper_caverns.tres` mỗi run, thay danh sách cố định ở mục 3.5 (TDD 7). Đang dùng một kho chung, sang zone khi có VS-15. Phòng shop và power-up đã xuất hiện trong màn nhưng còn trống cho tới VS-12, VS-14 |
| **VS-02** | Qua biome và chữ tiếng Anh | **Xong 13-12-2026.** D-24: đáp xuống đáy biome thì `run_ended(&"biome_cleared")`, Run Results hiện "Biome cleared!". Chết thì chỉ hiện "Game over", không nêu lý do. Run Results đã sang tiếng Anh (D-25), HUD vốn đã là tiếng Anh. Nút Retry khóa 0,5 s đầu (đề xuất) để bấm bắn liên tục không bỏ qua màn kết quả (TDD 4.3) |
| **VS-03** | Gai địa hình | **Xong 13-12-2026.** D-23. `scenes/hazards/terrain_spikes.tscn`, đặt dưới node `Hazards` của chunk (TDD 5.6). Cách đặt: `level_metrics.md` mục 5, 6.1, 6.3. Test chuẩn chunk kiểm chỗ đặt |
| **VS-04** | Main menu, pause, settings | Theo mục 4.2. Đổi main scene trong `project.godot`. Settings lưu qua `SaveData` |
| **VS-05** | HUD streak và Frenzy | Streak và thời gian còn lại (GDD 3.8, 8.1). Nghe `RunState.streak_changed`, `Events.frenzy_started` và `frenzy_ended`. Cần VS-10 |
| **VS-06** | Chốt đơn vị giá | Sau playtest có chunk đủ quái. Ghi vào GDD 3.8 |
| **VS-07** | Review PR | Như FP-08 |
| **VS-08** | Rùa chỉ dẫm được (D-29) | Đạn chạm rùa thì vỡ, có tia lửa và tiếng "keng", rùa không mất máu. Quái gai vẫn bắn được như cũ. Đây là hợp đồng giữa các vai trò, phải có test. Cách làm (cờ trên `Hurtbox` hay vùng chặn đạn riêng) chốt khi làm, ghi vào TDD 5.1–5.3. Sửa `test_patrol_enemy.gd` (bỏ giả định bắn 2 phát là chết), `prototype_parameters.md`, `level_metrics.md` mục 5. Tia lửa và tiếng dùng placeholder, bản cuối thuộc VS-31 và VS-33. Nhánh `feature/` riêng |

**Systems Programmer**

| ID | Việc | Chi tiết |
| :-- | :-- | :-- |
| **VS-10** | Gem streak và Frenzy | D-09: streak 30 gem, timer 5 s, mỗi gem reset timer. `WeaponData` thêm damage khi Frenzy (súng thường 15). Đạn to và sáng hơn khi Frenzy, hitbox không đổi. Phát `Events.frenzy_started` và `frenzy_ended`. Timer streak phải tạm dừng được, cho VS-12 và VS-14 (D-26). **Code xong 15-12-2026, chờ review:** `StreakTuning` (30 gem, 5 s), streak nằm trong `RunState`, `Events.frenzy_started/ended`, `WeaponData.frenzy_damage`, đạn Frenzy to và sáng hơn (TDD 2.4, 6.2) |
| **VS-11** | Kiến trúc upgrade | Theo mục 4.2 và TDD 8: bản sao tuning (`game.gd` đưa xuống cho player và súng), `UpgradeData`, `RunState.add_upgrade()` và `has_upgrade()`, contract test. **Code xong 15-12-2026, chờ review:** `game.gd` gọi `RunState.set_bases()` rồi đưa bản sao xuống `Player.use_run_data()` (TDD 8) |
| **VS-12** | Phòng power-up | Chọn 1 trong 3, miễn phí, mỗi món một lần mỗi run (D-20). Làm bảng chọn dùng chung với shop (D-26). Cần VS-11. **Code xong 15-12-2026, chờ review:** `ChoicePanel` (đã thêm vào `game.tscn`), `PowerUpStation`, `Player.interact_requested` (TDD 4.4, 5.7). **Chưa đặt vào chunk:** VS-23 đặt `power_up_station.tscn` vào chỗ marker `PowerUp` của `power_1.tscn`, `power_2.tscn` |
| **VS-13** | 9 upgrade cho vertical slice | Các món đánh dấu VS ở GDD 3.9, mỗi món một `.tres` trong `resources/upgrades/`, mỗi món có test. Chặng 1 làm 4 món: Blast stomp, Spring legs, Gem reload, Jet brake. Chặng 2 làm 5 món còn lại, từng món một (Extra choice, Piercing rounds, Chain break, Gem shot, Slow moment). Cần VS-11. **4 món chặng 1 xong và đã merge. Extra choice, Piercing rounds, Chain break, Gem shot, Slow moment xong 16-12-2026 (đủ 9 món). Đề xuất thêm ngoài GDD, chờ Lead duyệt: Big magazine, Heavy rounds, Gem magnet, Drill stomp, chờ review** (`resources/upgrades/`, TDD 8). Tới khi có đủ 9 món, phòng power-up thứ hai chỉ còn ít món để chọn |
| **VS-14** | Shop | GDD 3.8: 4 món tiêu hao, hiện 3 món ngẫu nhiên, ô 1 là món rẻ (là +1 máu khi còn ≤ 1 máu). Giá tạm 1× = 60 gem cho tới VS-06, để trong `.tres`. Dùng lại bảng chọn của VS-12. Tách gem đang có và gem đã nhặt trong `RunState`, `SaveData` (D-27). Cần VS-12 |
| **VS-16** | Gem lớn | D-28: scene đồ vật phá được, 30 máu, vỡ ra 30 gem, dùng `HealthComponent` và `GemDropper`. Ghi kích thước vào `level_metrics.md` mục 5. Không phụ thuộc task nào |

**Level Designer**

| ID | Việc | Chi tiết |
| :-- | :-- | :-- |
| **VS-20** | Chốt cách chia zone | Cách đặt tên chunk theo zone (số đầu trong `chunk_2_1` hiện là chiều cao, dễ nhầm với zone 2). Ghi vào `level_metrics.md` |
| **VS-15** | `ChunkLoader` theo zone | **Level Designer làm cả code lẫn dữ liệu** (Lead, 13-12-2026). `BiomeData` có kho chunk riêng cho từng zone, `ChunkLoader` bốc theo zone, đặt phòng đặc biệt ở ranh giới zone (mục 4.1) và không để hai chunk giống nhau liền nhau. Độ dài zone và chỗ đặt phòng theo `level_metrics.md` 6.7. Chia chunk vào các kho trong `upper_caverns.tres`; khi chưa có chunk của VS-22 thì chia tạm 7 chunk hiện có vào 3 zone. Cập nhật TDD 7 và test. Cần VS-20 |
| **VS-21** | Hoàn thiện kho zone 1 | **Xong, đã chơi thử** (ghi nhận 13-12-2026): quái và `breakable_block.tscn` đã đặt vào 7 chunk (FP-22, PR #25). Thang D-19: 2 phát mỗi quái, một băng đạn khoảng 4 quái. Từ D-29 rùa chỉ dẫm được, nên các chunk soát lại ở VS-25 |
| **VS-22** | Kho zone 2 và zone 3 của biome 1 | Khoảng 4 chunk mỗi zone, trộn chunk cao 1 và cao 2. Zone 2 thêm quái gai và gai địa hình, zone 3 trộn tất cả và dày hơn |
| **VS-23** | Chunk đặc biệt | Shop, power-up, gem lớn (đã có file trong `upper_caverns/`) chứa đúng vật cần có khi VS-12, VS-14, VS-16 xong. |
| **VS-24** | Checklist | Như FP-23 cho mọi chunk mới |
| **VS-25** | Soát màn theo D-29 | Rùa chỉ dẫm được. Sửa đoạn 2 của `intro.tscn` theo `level_metrics.md` mục 7.3 (dạy dẫm rùa). Soát mọi chunk: rùa nào cũng dẫm được, tức có chỗ để rơi hoặc nhảy xuống đầu nó, và không chặn đường đi duy nhất mà chỉ bắn mới qua được. Chơi thử lại nhịp đạn. Cần VS-08 |

**Artist**

| ID | Việc | Chi tiết |
| :-- | :-- | :-- |
| **VS-30** | Tileset bản cuối biome 1 | Atlas 16 ô và 4 mảnh góc lõm `assets/tilesets/upper_caverns.png` (`docs/art/style_guide.md` mục 5). Code tự chọn ô theo các ô xung quanh, kể cả ở chỗ nối hai chunk: `TerrainArt` (TDD 7), test `test_terrain_art.gd`. Không có ô gai: gai là scene riêng (VS-03), hình làm ở VS-31 |
| **VS-31** | Sprite bản cuối | Mèo, quái thường, quái gai, gem, khối phá được, đạn (kèm bản Frenzy), gai. Đọc rõ khi rơi ở tốc độ tối đa. **Quái tuần tra xong 15-12-2026:** rùa theo GDD 6.3, `patrol_walk.png`, đi 4 frame, nháy vàng. Rùa chỉ dẫm được (D-29), code đổi ở VS-08. **Quái gai xong 15-12-2026:** cua cỡ `sprCrawler`, `spiked_walk.png`, đi 4 frame. Ba vùng va chạm thu nhỏ theo hình (`level_metrics.md` mục 5). **Gem xong 15-12-2026:** cỡ `sprGemS`, 6×6 cộng viền, `gem.png`, xoay 4 frame. Vùng va chạm giữ nguyên |
| **VS-32** | Art UI | HUD (máu, đạn, gem, streak), menu, icon 9 upgrade, shop |
| **VS-33** | SFX | Chọn file theo FP-07a. Người làm tính năng nào thì gắn SFX cho tính năng đó |

FP-30 đến FP-33 (style guide, bảng kích thước, thử độ dễ đọc, danh sách asset) là đầu vào của VS-30 đến VS-32. Chưa xong thì làm trước.

### 4.4. Điều kiện qua

**Bắt buộc:**

- [ ] 3–5 người chưa từng chơi chơi trọn biome 1 trên build Windows. Quan sát được: họ tự hiểu streak và Frenzy (H-03), hai run với upgrade khác nhau cho cảm giác khác nhau (H-04), họ thấy kịp nguy hiểm phía dưới (H-05).
- [ ] Từ main menu chơi được tới lúc chết hoặc qua biome, rồi chơi lại (GDD 12.3).
- [ ] Art bản cuối của biome 1 đọc rõ khi rơi ở tốc độ tối đa.
- [ ] Đơn vị giá đã chốt (VS-06).
- [ ] Test tự động chạy qua hết.

**Nên có:** nhạc biome 1, các việc "Nên có" ở mục 4.1.

### 4.5. Lộ trình 2 chặng

Lead chốt 13-12-2026. Chặng 1 chứng minh game vui, chặng 2 hoàn thiện rồi cho người lạ chơi. VS-01 và VS-21 đã xong.

| | Chặng 1: Lõi gameplay | Chặng 2: Hoàn thiện |
| :-- | :-- | :-- |
| **Lead** | VS-03 → VS-02 → VS-08 → VS-05 (sau VS-10) | VS-06 → VS-04 |
| **Systems Programmer** | VS-10 → VS-11 → VS-12 → VS-13 (4 món đầu) | VS-16 → VS-14 → VS-13 (5 món còn lại) → build Windows |
| **Level Designer** | VS-20 → VS-15 → VS-22 (zone 2 cần VS-03), VS-25 (sau VS-08) | VS-23 (sau VS-12, VS-14, VS-16) → VS-24 |
| **Artist** | FP-30 đến FP-33 → VS-30 | VS-31, VS-32, VS-33 |
| **Cuối chặng** | Cả nhóm chơi: Frenzy có vui không, hai run có khác nhau không, zone có khó dần không | Playtest với người lạ theo mục 4.4 |

- **Chơi thử Frenzy ngay khi VS-10 merge**, không đợi hết chặng 1. Chưa vui thì chỉnh trước khi làm tiếp upgrade.
- **Đo số gem nhặt được mỗi run** ở buổi chơi cuối chặng 1, để VS-06 chốt giá ngay đầu chặng 2 và shop dùng số thật.
- **Chặng 2 bắt đầu khi chặng 1 đã merge hết và chơi ổn.** Riêng Artist làm liên tục, không dừng giữa hai chặng.
- **Lead review PR đều**, vì trong mỗi chặng task sau thường cần task trước đã merge.

Đường dài nhất dự kiến: **Level Designer** (VS-20 → VS-15 → VS-22 → VS-23 → VS-24) và **art bản cuối** (VS-30 → VS-31). Playtest mục 4.4 cần cả hai xong.

Điều kiện qua Giai đoạn 1 (mục 3.6) vẫn phải đạt. Các task VS bắt đầu song song được, nhưng playtest màn mở đầu và các ca QA ở 3.6 không được bỏ.

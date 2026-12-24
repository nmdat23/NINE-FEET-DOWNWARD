# Kế hoạch sản xuất

Cập nhật: 19-12-2026. Tài liệu liên quan: `Nine_Feet_Downward_GDD_v1.0.md` (GDD v1.12), `technical_design.md`, `prototype_parameters.md`, `level_metrics.md`.

Mỗi giai đoạn kết thúc khi đạt **điều kiện qua**, không theo ngày. Scope phình to là rủi ro lớn nhất (GDD 12.5): thiếu thời gian thì cắt phần **nên có** trước, không kéo dài phần phải có.

---

## 1. Vai trò

| Vai trò | Phụ trách |
| :-- | :-- |
| **Lead (kiêm Artist)** | Lên kế hoạch, duyệt hợp đồng kỹ thuật. Code player, vũ khí, camera, boss. Ghép các phần lại với nhau, review PR, tổ chức buổi chơi thử cuối. **Art và UI:** sprite, tileset, animation, VFX, UI cả hình lẫn code (HUD, menu, pause, settings, bảng chọn, Run Results) |
| **Systems Programmer** | Thiết kế và code hệ thống: gem, đồ vật phá được, shop, upgrade, Frenzy, xếp chunk (`ChunkStack`), save và unlock. **Âm thanh** (từ 16-12-2026) |
| **Level Designer** | Thiết kế và dựng chunk, kiểm tra chunk theo GDD 3.10. Thiết kế và code quái. Giữ bộ sinh map ngẫu nhiên (`ChunkLoader`, `BiomeData`) |

Nhóm có 3 người. Từ 16-12-2026 Lead kiêm luôn vai trò Artist, nên trong các docs khác, "Artist" là Lead.

**Âm thanh: Systems Programmer phụ trách** (từ 16-12-2026, trước đó là Artist theo FP-07a). Lý do: Lead đã nhận art và UI, còn Systems Programmer đã gắn tiếng cho gem, đồ vật phá được và shop.

- Chọn file miễn phí, đặt vào `assets/audio/sfx/` và `assets/audio/music/`, ghi nguồn, tác giả, license của từng file vào `assets/audio/CREDITS.md`. Chỉ nhận license **CC0** hoặc **CC-BY**, không nhận NC, ND hay "chỉ dùng cá nhân". CC-BY thì tên tác giả phải có trong credits của game.
- Systems Programmer gắn mọi tiếng vào game, kể cả tiếng của player, vũ khí và quái, và làm `MusicPlayer` (TDD 6). Mọi `AudioStreamPlayer` dùng bus `Music` hoặc `SFX` (TDD 2.5). Sửa `.tscn` của mảng khác thì báo trước (mục 5).
- **Thứ tự ưu tiên:** SFX cho các hành động ở GDD 2.7 (bắn, trúng quái, quái chết, nhặt gem, mất máu, tiếp đất) trước, nhạc sau. Thiếu thời gian thì cắt nhạc, giữ SFX.

---

## 2. Tổng quan các giai đoạn

| Giai đoạn | Mục tiêu | Điều kiện qua |
| :-- | :-- | :-- |
| **0. Đóng prototype** | Chốt thông số và luật chơi | Đạt H-01, H-02 khi cho người lạ chơi. Ghi kết quả (ai chơi, ngày nào, đạt hay không) vào `prototype_parameters.md` trước khi bắt đầu kickoff |
| **1. First Playable** | Đủ bộ tính năng MVP ở GDD 12.2: thêm đồ vật phá được, gem và màn mở đầu grey-box | Xem mục 3.6 |
| **2. Hoàn thiện biome 1** | Một biome hoàn chỉnh với art bản cuối (GDD 12.3). Từ 16-12-2026 mỗi người tự quyết trong mảng của mình (mục 4) | Xem mục 4.4 |
| **3. Sản xuất nội dung** | Các biome còn lại, đủ roster quái, boss | Game chơi được từ đầu tới cuối |
| **4. Alpha, Beta, RC** | Cân bằng, sửa lỗi, hoàn thiện | Đạt GDD 13.5 |

---

## 3. Giai đoạn 1: First Playable (đã xong, tóm tắt)

**Mục tiêu** (GDD 12.2): một đoạn grey-box chơi được với đủ bộ MVP: di chuyển, nhảy, bắn xuống để hãm, một loại quái, đồ vật phá được, nhặt gem, máu, và thua khi hết máu. Làm từ 27-11-2026 tới 13-12-2026. Chi tiết từng task FP-xx xem trong lịch sử git của file này và các PR #10 đến #25.

**Đã làm được:**

| Mảng | Kết quả |
| :-- | :-- |
| Kickoff (FP-01 đến FP-03) | `level_metrics.md`, quy chuẩn chunk (`chunk_template.tscn`, tileset `grey_box`, `test_chunk_standard.gd`), bảng signal của `Events` (TDD 2.4) |
| Kiến trúc (FP-04a, FP-04) | `game.tscn` theo cây scene ở TDD 4. Đạn và gem sinh vào container tìm bằng group (TDD 4.1). Chỉ `game.gd` phát `Events.run_ended` |
| Gem và đồ vật phá được (FP-10 đến FP-13, FP-06) | Gem rơi từ quái (3 gem mỗi con) và từ khối phá được, hút về player, `RunState` đếm gem |
| Màn chơi (FP-20 đến FP-23, FP-16) | Màn mở đầu `intro.tscn` 4 đoạn, không có chữ (`level_metrics.md` mục 7). 7 chunk thường có quái và khối phá được. `ChunkStack` xếp chunk theo chiều dọc |
| Hệ thống (FP-14, FP-15, FP-17, FP-09) | HUD (máu, đạn, gem), màn Run Results, `SaveData` lưu tổng gem, export preset Windows |
| Thiết kế (FP-05, FP-07, FP-07a đến FP-07c) | Phản hồi khi trúng đòn và screen shake, camera bám theo như Downwell (D-18). Economy: không có điểm, gem streak và Frenzy (D-09), thang damage 10/15 (D-19), shop và phòng power-up (D-20), danh sách upgrade (D-22) |
| Art (FP-30 đến FP-32) | Bảng màu, quy tắc vẽ, bảng kích thước, quy trình thử từng vật trong game. File `docs/art/style_guide.md` đã bỏ (Lead, 17-12-2026). Vị trí ô tileset nay ở TDD 7 |

**Chưa làm, chuyển sang Giai đoạn 2:**

- **Cho người mới chơi thử màn mở đầu** (GDD 13.2) chưa làm, và playtest H-01, H-02 của Giai đoạn 0 cũng chưa làm. Cả hai gộp vào buổi chơi thử cuối (mục 4.4).
- **Các ca QA** (QA-GEM-01, QA-DEATH-01, QA-LAND-01, QA-CAM-01, QA-RESET-01) chưa được đánh dấu kiểm. Kiểm lại ở mục 4.4.
- **FP-33 danh sách asset** bỏ, thay bằng backlog art của Lead ở mục 4.3.

## 4. Giai đoạn 2: Hoàn thiện biome 1

**Viết lại 16-12-2026 (Lead).** Thời gian còn ít, nên giai đoạn này chỉ nhắm một việc: **biome 1 (Tầng hang trên) hoàn chỉnh**, chơi được từ màn hình đầu tới lúc chết hoặc qua biome. Cách làm cũng đổi: không còn Lead giao từng task. **Mỗi người sở hữu một mảng và tự quyết định trong mảng đó** (mục 4.2), tự sắp thứ tự việc trong backlog của mình (mục 4.3). Lý do: trước đây mọi quyết định thiết kế đều qua Lead nên các thành viên phải chờ, và người làm trực tiếp một mảng là người hiểu rõ nhất mảng đó cần gì. Ví dụ, Level Designer dựng màn nên biết màn cần quái có đặc điểm gì.

Giai đoạn 3 trở đi (biome 2–4, boss, unlock) **để sau khi biome 1 xong**, không lên kế hoạch lúc này.

### 4.1. Mục tiêu và phạm vi

Một biome có 3 zone, độ khó tăng dần, zone sau thêm thứ mới so với zone trước (Lead, 10-12-2026):

```
 intro          chunk cố định, dạy chơi (FP-21)
 ── Zone 1 ──   kho chunk zone 1, dùng chung cho zone 1 của mọi biome
   power-up     ★ chắc chắn có, ở ranh giới zone 1 và zone 2
 ── Zone 2 ──   kho zone 2 của biome 1
   shop         ★ ở ranh giới zone 2 và zone 3 (nửa sau biome, D-20)
 ── Zone 3 ──   kho zone 3 của biome 1
 end            qua biome: run kết thúc với kết quả thắng (D-24)
```

Gem lớn (0–3) và phòng power-up thứ hai (tùy run) cũng đặt ở ranh giới zone, không chèn vào giữa zone. Độ dài zone và chỗ đặt từng phòng: `level_metrics.md` mục 6.7.

| Mức | Nội dung |
| :-- | :-- |
| **Phải có** | Màn hình đầu, pause, settings. Màn mở đầu dạy đủ. Chunk ngẫu nhiên theo zone. Quái của biome 1 (Level Designer chốt số loại). Gai địa hình. Gem streak và Frenzy, HUD streak. Phòng power-up và shop dùng được trong run thật. Gem lớn. Qua biome thì thắng. Art bản cuối cho mọi thứ trên màn hình. SFX cho các hành động ở GDD 2.7. Chữ trong game bằng tiếng Anh (D-25). Build Windows |
| **Nên có** | Nhạc biome 1 (`MusicPlayer`), icon các upgrade đã lấy trên HUD, nhãn zone ("1-2") trên HUD |
| **Không làm** | Biome 2–4, boss, unlock và hard mode (D-21), weapon module, drone, đổi phím, chọn ngôn ngữ, quái của các biome sau |

### 4.2. Mảng và quyền quyết định

| Mảng | Chủ mảng | Tự quyết định | Giao cho mảng khác |
| :-- | :-- | :-- | :-- |
| **Level và quái** | Level Designer | Chunk, zone, màn mở đầu, chỗ đặt gai, quái, đồ vật phá được, phòng đặc biệt. **Bộ quái của biome 1:** có những loại nào, hành vi, máu (theo thang D-19), tốc độ, cách diệt (bắn, dẫm hay cả hai). Code quái mới và sửa quái cũ. Giữ `ChunkLoader`, `BiomeData` | Mô tả quái mới (kích thước, hành vi cần đọc được) cho Lead làm sprite. Dùng placeholder tới khi có sprite |
| **Hệ thống run** | Systems Programmer | **Bộ upgrade:** có những món nào, bao nhiêu món, số của từng món. **Shop:** món bán, giá, đơn vị giá (thay VS-06). Gem streak, Frenzy, gem lớn, `SaveData`, build Windows. **Âm thanh:** chọn SFX và nhạc, gắn vào game | Tên và mô tả upgrade cho Lead làm icon. Scene trạm power-up, shop, gem lớn cho Level Designer đặt vào chunk. Dữ liệu cho UI qua signal của `RunState` và `Events` |
| **Art, UI và ghép game** | Lead (kiêm Artist) | Hình, tileset, animation, VFX. **UI cả hình lẫn code:** font, theme, HUD, màn hình đầu, pause, settings, bảng chọn, Run Results. UI chỉ đọc dữ liệu (nghe signal), không chứa luật chơi. Player, súng, camera. `game.tscn`, `project.godot`. Review PR, tổ chức buổi chơi thử cuối | Sprite và icon (mảng khác chưa có hình thì dùng placeholder, không chờ). Hợp đồng kỹ thuật (bên dưới) |

**Cách tự quyết:**

- **Chủ mảng chốt, không cần Lead duyệt trước.** Ghi quyết định vào GDD trong cùng PR: sửa mục liên quan (quái ở 6.3, upgrade ở 3.9, shop ở 3.8) và thêm một dòng D-xx vào decision log, ghi tên vai trò chốt và ngày. Thông số cũng vậy: chủ mảng chốt luôn, không còn ghi "đề xuất" chờ Lead.
- **Tham khảo Downwell ở mức cơ chế** (GDD 15.2). Ý tưởng lấy từ Downwell hay game khác phải đổi cho hợp luật của game này (hãm bằng đạn D-03, nạp đạn khi đáp D-04, thang damage D-19, bảng chọn D-26). Dùng tên, hình và con số của riêng game mình, không chép nguyên một quái hay một món của Downwell. Không cần ghi nguồn cảm hứng trong PR (Lead, 18-12-2026).
- **Được đổi quyết định cũ trong mảng của mình.** Các D-01 đến D-29 vẫn giữ, nhưng chủ mảng được thay một quyết định thuộc mảng mình bằng một D-xx mới. Ví dụ, Level Designer có thể mở rộng bộ quái của D-29, Systems Programmer có thể đổi danh sách 9 upgrade của D-22.
- **Việc chạm tới mảng khác thì hai chủ mảng tự thỏa thuận** rồi ghi lại. Không thống nhất được thì Lead chốt. Ví dụ: một upgrade làm dẫm gây sát thương lên quái gai thì cần cả Systems Programmer và Level Designer đồng ý.
- **Hợp đồng kỹ thuật vẫn cần Lead duyệt** (mục 5): signal mới trong `Events`, input action, physics layer, autoload, `project.godot`, quy chuẩn chunk. Đây là chỗ nhiều mảng cùng dựa vào, sửa sai thì vỡ của người khác.
- **Lead review PR để kiểm kỹ thuật**: chạy được, cả bộ test pass, đúng kiến trúc (`code_workflow.md` mục 4 và 6), không phá hợp đồng. Lead không duyệt lại lựa chọn thiết kế trong mảng của người khác, trừ khi nó đi ngược trụ cột thiết kế (GDD 1.3). Góp ý thiết kế để dành cho buổi chơi thử.

### 4.3. Việc của từng mảng

Đây là backlog, không phải lịch. Chủ mảng tự sắp thứ tự, miễn là việc mảng khác đang chờ (cột "Ai chờ") được làm trước. Mã cũ `VS-xx` giữ nguyên để tra lịch sử PR. Việc mới đánh số tiếp trong dải của vai trò.

**Đã xong** (tới 16-12-2026): VS-01 chunk ngẫu nhiên, VS-02 qua biome và chữ tiếng Anh, VS-03 gai địa hình, VS-05 HUD streak và Frenzy (bản placeholder, 17-12-2026), VS-10 streak và Frenzy, VS-11 kiến trúc upgrade, VS-12 phòng power-up (chưa đặt vào chunk), VS-13 đủ 9 upgrade của GDD 3.9 cộng 2 món thêm (Gem magnet, Drill stomp; Heavy rounds và Big magazine đã bỏ ngày 17-12-2026 vì GDD 3.9 cấm upgrade cộng damage hoặc đạn tối đa), khối phá được loại không rơi gem, VS-15 `ChunkLoader` theo zone, VS-20 đặt tên chunk theo zone, VS-21 kho zone 1, VS-22 kho zone 2 và 3 (cả biome có 20 chunk: zone 1 có 8, zone 2 có 6, zone 3 có 6), VS-24 soát 20 chunk đó theo checklist `level_metrics.md` 6.5 (PR #43), VS-30 tileset. VS-31 xong mèo, rùa, quái gai, gem.

**Level Designer: level và quái**

| ID | Việc | Ai chờ |
| :-- | :-- | :-- |
| **VS-08** | **Xong 24-12-2026** (Lead làm cùng VS-35, TDD 5.1, 5.2, 5.9). Rùa chỉ dẫm được (D-29). Đạn chạm rùa thì vỡ, có tia lửa (`shell_spark`, hình chờ Lead vẽ), rùa không mất máu | VS-25 |
| **VS-26** | Chốt bộ quái biome 1: giữ rùa và quái gai, thêm loại nào (GDD 6.3 có dơi, sứa, ốc gai khổng lồ cho biome 1, hoặc quái tự nghĩ). Ghi vào GDD 6.3 và decision log. Code quái mới, đặt vào chunk | Lead (sprite quái mới) |
| **VS-25** | Soát màn: màn mở đầu dạy đủ (`level_metrics.md` mục 7), rùa nào cũng dẫm được, nhịp đạn hợp lý | |
| **VS-23** | Đặt trạm power-up, shop, gem lớn vào chunk đặc biệt (`power_*`, `shop_1`, `big_gem_*`) | Cần scene từ Systems Programmer. Trạm power-up đã có, làm được ngay |
| **VS-24** | Checklist `level_metrics.md` 6.5 (như FP-23) cho mỗi chunk thêm mới. 20 chunk hiện có đã soát ở PR #43 | |

**Systems Programmer: hệ thống run**

| ID | Việc | Ai chờ |
| :-- | :-- | :-- |
| **VS-16** | Gem lớn (D-28): 30 máu, vỡ ra 30 gem. **Code xong 17-12-2026, chờ review:** `scenes/breakables/big_gem.tscn` (thân hình gò rộng 32 px, cao 24 px từ VS-31b; chưa gắn vào chunk), test `test_big_gem.gd` | Level Designer: VS-23 |
| **VS-14** | Shop (GDD 3.8, D-20, D-26, D-27). Tự chốt món bán, giá và đơn vị giá (gộp VS-06). **Code xong 17-12-2026**: `ShopStation`, 4 món, gem giữ và gem đã nhặt (TDD 5.8). Chưa đặt vào màn, chờ VS-23 | Level Designer: VS-23 |
| **Class nhân vật** (24-12-2026, ngoài GDD, chờ Lead duyệt) | 4 class: dữ liệu và luật đã code (TDD 5.9). Chưa có màn chọn class và chưa lưu lựa chọn | Lead: chỗ đặt màn chọn |
| **VS-13** | Đã code 11 món (9 của GDD 3.9 và 2 món thêm). Còn lại: chốt bộ cuối cùng cho biome 1 sau khi chơi thử, ghi 4 món thêm và các số "đề xuất" vào GDD 3.9 và decision log (`prototype_parameters.md` mục 1.8 đang ghi chúng là "cần Lead duyệt", từ 16-12-2026 Systems Programmer tự chốt) | Lead (icon) |
| **VS-33** | Âm thanh (chuyển từ Lead sang): SFX cho các hành động ở GDD 2.7 trước, rồi nhạc biome 1 và `MusicPlayer` nếu còn thời gian. Theo quy tắc license và credits ở mục 1 | Buổi chơi thử cuối |
| **VS-17** | Build Windows, chạy thử trên máy khác | Buổi chơi thử cuối |

**Lead: art, UI và ghép game**

**Review PR đều (VS-07) luôn đi trước**, vì cả nhóm chờ PR được merge mới làm tiếp được. Thời gian còn lại dành cho art và UI theo 4 đợt, ưu tiên những gì giúp người chơi đọc được tình huống khi rơi. Lead tự chọn dáng của từng vật. Chỉnh cảm giác player, súng, camera (VS-09) làm xen vào sau mỗi lần chơi thử trên `main`.

| Đợt | ID | Việc | Ai chờ |
| :-- | :-- | :-- | :-- |
| **Thường xuyên** | **VS-07** | Review PR | Cả nhóm |
| | **VS-09** | Chơi thử định kỳ trên `main`, chỉnh cảm giác player, súng, camera. Tổ chức buổi chơi thử cuối (mục 4.4) | |
| **1. Đọc được khi rơi** | **VS-31a** | Sprite gai, hai loại khối phá được (có gem và không gem, khác nhau bằng hình dạng), đạn. Không vẽ riêng đạn Frenzy: Frenzy hiện ở lửa đầu nòng (D-30). | Buổi chơi thử |
| | **VS-05** | **Xong 17-12-2026** (bản placeholder, bản cuối: VS-32). HUD streak và Frenzy: streak, thời gian còn lại, trạng thái Frenzy (GDD 8.1). Nghe `RunState.streak_changed`, `Events.frenzy_started` và `frenzy_ended` | Buổi chơi thử (để thấy được Frenzy) |
| **2. Nền tảng UI và luồng game** | **VS-34** | **Xong 19-12-2026** (TDD 4.5). Font pixel (license OFL hoặc CC0, ghi vào credits) và một theme dùng chung cho mọi màn UI. Ghi lại font, màu, bố cục HUD, cỡ icon vào docs | Mọi màn UI sau |
| | **VS-32** | **Xong 19-12-2026** (GDD D-32, TDD 4.2–4.4). HUD bản cuối bằng sprite: máu, đạn, gem ở hai dải hai bên giếng, streak trên đỉnh giếng. Đổi giao diện Run Results và bảng chọn | |
| | **VS-04** | **Xong 19-12-2026** (GDD D-31, TDD 4.6). Màn hình đầu là miệng giếng, pause, settings. Main scene vẫn là `game.tscn` | |
| **3. Vật của hệ thống run** | **VS-31b** | Sprite trạm power-up, shop, gem lớn (**gem lớn xong 17-12-2026, trạm power-up và người bán của shop xong 18-12-2026; shop không có biển**). Icon 24×24 cho 12 upgrade và 4 món của shop: **xong 18-12-2026**. Sprite quái mới theo VS-26 | Systems Programmer và Level Designer, nhưng họ dùng placeholder trong lúc chờ |
| **4. Animation hoàn thiện** | **VS-35** | Mèo: chạy, nhảy, tiếp đất, trúng đòn, chết (GDD 6.6), kèm sửa `player_visual.gd` để chọn đúng animation (**chạy, nhảy, bắn, tiếp đất xong 20-12-2026; trúng đòn kèm lóe và mảnh vỡ xong 23-12-2026, GDD D-33; còn chết**). VFX (**code xong 24-12-2026, GDD D-34, TDD 5.9; hình chờ Lead vẽ**): lóe và khói khi quái chết và khối vỡ, mảnh đá, đạn chạm nền, tia lửa khi đạn vỡ trên mai rùa, nhặt gem (`gem_get`), mai rùa mờ dần | |
| | **VS-36** | Nên có: hoa văn vách giếng ở hai dải hai bên, độ tương phản thấp (GDD 7.1) | |

**Phối hợp:**

- **Báo khi chốt và khi cần.** Mỗi khi chốt một quyết định hoặc cần gì từ mảng khác, nhắn vào kênh của nhóm một dòng: đã chốt gì, đang làm gì, đang cần gì và từ ai. Không cần chờ ai giao việc.
- **Một scene mỗi lúc chỉ một người sửa** (mục 5). Hay đụng nhau nhất là `game.tscn`, `hud.tscn` và các chunk đặc biệt.
- **Nhánh và PR vẫn theo `code_workflow.md` 1.2**. Cả bộ test phải pass trước khi mở PR.

### 4.4. Điều kiện xong

- [ ] Từ màn hình đầu (miệng giếng) chơi được tới lúc chết hoặc qua biome, rồi chơi lại.
- [ ] Phòng power-up, shop và gem lớn xuất hiện và dùng được trong run thật.
- [ ] Mọi thứ trên màn hình có art bản cuối, đọc rõ khi rơi ở tốc độ tối đa. Các hành động ở GDD 2.7 có SFX.
- [ ] Build Windows chạy được trên máy khác.
- [ ] Test tự động chạy qua hết.
- [ ] Các ca QA của Giai đoạn 1 vẫn đạt: QA-GEM-01, QA-DEATH-01, QA-LAND-01, QA-CAM-01, QA-RESET-01 (GDD 13.4).
- [ ] Buổi chơi thử cuối: 3–5 người chưa từng chơi chơi trên build Windows. Họ qua được màn mở đầu mà không cần ai giải thích (GDD 13.2, task 1, 2, 3, 6, 7), tự hiểu streak và Frenzy (H-03), thấy hai run với upgrade khác nhau cho cảm giác khác nhau (H-04), và thấy kịp nguy hiểm phía dưới (H-05). Ghi kết quả vào `prototype_parameters.md`.

Kết quả buổi chơi thử không đạt thì chủ mảng liên quan tự sửa trong mảng của mình, rồi chơi thử lại.

### 4.5. Quyết định đã chốt trước 16-12-2026

Các quyết định này vẫn giữ. Phần thuộc mảng của ai thì chủ mảng đó được thay bằng quyết định mới (mục 4.2).

**10-12-2026:**

- **Hazard biome 1 (D-23):** gai cố định trên địa hình. Chạm từ hướng nào cũng mất 1 máu và bị hất lên, không nạp đạn (Lead mở rộng 13-12-2026). Dùng lại `SpikeTop` của quái gai (D-17).
- **Qua biome (D-24):** đáp xuống đáy biome (`World/LevelFloor`, dưới chunk `end`) thì `game.gd` phát `Events.run_ended(&"biome_cleared")`. Run Results hiện kết quả thắng, gem vẫn cộng vào tổng.
- **Ngôn ngữ trong game (D-25):** tiếng Anh. Docs của team vẫn viết tiếng Việt.
- **Signal (TDD 2.4):** `Events` thêm `frenzy_started()` và `frenzy_ended()`. `RunState` giữ streak: `streak_changed(streak)`, `streak_time_left` (HUD đọc mỗi frame), `add_upgrade(data)`, `has_upgrade(id)`, `upgrades_changed()`. `run_ended` thêm giá trị `&"biome_cleared"`.
- **Kiến trúc upgrade (TDD 8):** `RunState` tạo bản sao `WeaponData` và `PlayerTuning` mỗi run. Upgrade đổi số sửa bản sao trong `apply()`, upgrade thêm hành vi được hỏi bằng `RunState.has_upgrade(id)` tại đúng chỗ dùng. Có contract test: `.tres` gốc không đổi sau một run có upgrade.
- **Menu tối thiểu (sửa 19-12-2026, D-31):** không có main menu riêng, miệng giếng là màn hình đầu. Pause (Resume, Restart, Settings, Quit): R giữa run chuyển vào đây. Settings: bật/tắt screen shake (thay F4), âm lượng SFX, toàn màn hình (thay F11), lưu qua `SaveData`.

**13-12-2026 đến 15-12-2026:**

- **Chọn upgrade và mua đồ bằng một nút (D-26):** đứng yên trên đất cạnh phòng power-up hoặc shop thì nút nhảy thành nút mở bảng chọn. Trái/phải để chọn, bấm nút để lấy hoặc mua. Shop có ô thoát, power-up thì không. Hai phòng dùng chung một bảng chọn. **Cả game dừng** khi bảng chọn đang mở.
- **Gem đã tiêu vẫn tính vào tổng tích lũy (D-27):** `RunState` giữ hai số, gem đang có (để mua) và gem đã nhặt trong run. `SaveData` và Run Results dùng số đã nhặt (TDD 2.4, 9).
- **Gem lớn (D-28):** 30 máu, vỡ ra 30 gem, đủ để bật Frenzy nếu nhặt hết kịp giờ.
- **Giá tạm của shop:** 1× = 60 gem, tức 60 / 100 / 60 / 180 cho bốn món ở GDD 3.8. Từ 16-12-2026 Systems Programmer tự chốt giá bản cuối (VS-14).
- **Luật lối ra của chunk đã bỏ**, Level Designer tự quyết (`level_metrics.md` 6.3).
- **Zone và phòng đặc biệt:** mỗi zone cao khoảng 5 đơn vị, phòng đặc biệt có chỗ cố định ở ranh giới zone (`level_metrics.md` 6.7).
- **Tileset theo biome** (14-12-2026): mỗi `BiomeData` chỉ định một atlas tileset, code dùng atlas đó khi tạo màn. Chunk vẫn vẽ bằng các ô của `grey_box`.
- **`game.gd` đưa bản sao chỉ số xuống** cho player và súng khi run bắt đầu (14-12-2026, TDD 8).
- **Rùa chỉ dẫm được, quái gai là Crawler (D-29, 15-12-2026):** đạn chạm rùa thì vỡ, Frenzy không có tác dụng với rùa. Quái gai chỉ đi ngang trên platform. Màn mở đầu: đoạn 2 dạy dẫm bằng rùa, đoạn 3 dạy bắn bằng đồ vật phá được, đoạn 4 dạy bắn và hãm trên quái gai (`level_metrics.md` mục 7.3). Từ 16-12-2026 bộ quái biome 1 do Level Designer chốt (VS-26).

---

## 5. Quy tắc làm việc chung

**Không có bảng sở hữu file** (chốt 09-12-2026). Ai cũng sửa được mọi file. Một thay đổi được đánh giá bằng việc tính năng có hợp lý và đầy đủ không, không phải bằng việc ai viết file đó. Mảng ở mục 4.2 cho biết ai quyết định thiết kế, không giới hạn ai được sửa file nào.

- **Nhánh và PR** theo ba mức ở `code_workflow.md` 1.2. Cả bộ test phải pass trước khi mở PR.
- **`.tscn`: mỗi lúc chỉ một người sửa một scene.** Trước khi sửa một scene, báo nhóm, để không có hai người cùng sửa. Merge conflict trong `.tscn` rất khó gỡ.
- **Hợp đồng giữa các hệ thống cần Lead duyệt:** thêm signal vào `Events`, thêm input action, physics layer hay autoload (`project.godot`), đổi quy chuẩn chunk (`level_chunk.gd`, `chunk_template.tscn`, `test_chunk_standard.gd`).
- **Test hợp đồng:** không sửa test hợp đồng để code của mình pass. Test fail nghĩa là code đang phá hợp đồng: sửa code, hoặc hỏi Lead.
- **`tests/unit/`:** ai viết code thì viết test cho code đó. Mỗi file test đặt theo tên script được test (`test_<script>.gd`).
- **Tileset:** chunk chỉ vẽ ô `rock` của `grey_box`. Code tự chọn ô của atlas biome khi tạo màn (TDD 7, mục Terrain art).


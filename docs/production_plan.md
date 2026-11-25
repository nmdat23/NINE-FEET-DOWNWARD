# Kế hoạch sản xuất

Cập nhật: 25-11-2026. Tài liệu liên quan: `Nine_Feet_Downward_GDD_v1.0.md` (GDD v1.1), `technical_design.md`, `prototype_parameters.md`.

Dự án không có deadline cho từng mốc, nên mỗi giai đoạn chỉ kết thúc khi đạt **điều kiện qua**, không theo ngày. Mỗi giai đoạn vẫn nên tự đặt một timebox nội bộ, vì scope phình to là rủi ro lớn nhất (GDD 12.5).

---

## 1. Vai trò

| Vai trò | Phụ trách |
| :-- | :-- |
| **Lead** | Lên kế hoạch, chốt quyết định thiết kế. Code gameplay: player, vũ khí, quái, boss. Ghép các phần lại với nhau, review PR |
| **Systems Programmer** | Code hệ thống: gem, đồ vật phá được, HUD, menu, shop, upgrade, Frenzy, chunk loader, save và unlock. Tổ chức playtest |
| **Artist** | Style guide, sprite, tileset, UI, VFX |
| **Level Designer** | Thiết kế và dựng chunk, kiểm tra chunk theo GDD 3.10 |

**Chưa có ai phụ trách âm thanh.** Phải quyết trước Giai đoạn 2, vì GDD 2.7 yêu cầu phản hồi bằng âm thanh. Có 3 hướng: dùng asset miễn phí, Systems Programmer kiêm thêm, hoặc tìm người ngoài.

---

## 2. Tổng quan các giai đoạn

| Giai đoạn | Mục tiêu | Điều kiện qua |
| :-- | :-- | :-- |
| **0. Đóng prototype** | Chốt thông số và luật chơi | Đạt H-01, H-02 khi cho người lạ chơi |
| **1. First Playable** | Đủ bộ tính năng MVP ở GDD 12.2: thêm đồ vật phá được, gem và màn mở đầu grey-box | Xem mục 3.6 |
| **2. Vertical Slice** | Một biome hoàn chỉnh với art bản cuối (GDD 12.3) | Người lạ chơi thấy vui và đọc được tình huống (H-03, H-04, H-05) |
| **3. Sản xuất nội dung** | Các biome còn lại, đủ roster quái, boss | Game chơi được từ đầu tới cuối |
| **4. Alpha, Beta, RC** | Cân bằng, sửa lỗi, hoàn thiện | Đạt GDD 13.5 |

---

## 3. Giai đoạn 1: First Playable

### 3.1. Phạm vi

GDD 12.2 yêu cầu: một đoạn underground grey-box, placeholder cat/mech, di chuyển, nhảy, trọng lực, camera bám theo, một vũ khí bắn xuống, một loại quái, **một đồ vật phá được**, **nhặt gem**, máu, phán định tốc độ tiếp đất, và đạt được cả hai kiểu thua.

Prototype đã có gần hết. Phần còn thiếu là **đồ vật phá được, gem, và màn mở đầu** thiết kế theo GDD 4.2. Màn prototype hiện tại chỉ để thử cơ chế, chưa được thiết kế để dạy người chơi.

| Nhóm | Nội dung | Mục |
| :-- | :-- | :-- |
| **Bắt buộc** | Phần GDD 12.2 còn thiếu. Chưa xong thì chưa qua giai đoạn | 3.3 |
| **Nên có** | Không có trong GDD 12.2, nhưng làm bây giờ thì Giai đoạn 2 nhẹ hơn: HUD, màn Run Results, lưu gem, ghép chunk, phản hồi, build Windows, art bản đầu | 3.4 |
| **Chưa làm** (để Giai đoạn 2) | Shop, upgrade, Gem High và Frenzy, ghép chunk **ngẫu nhiên**, main menu, pause, settings, quái mới, hazard, art bản cuối, âm thanh, unlock | |

Phần nên có làm song song khi còn người rảnh. Không được để phần nên có làm chậm phần bắt buộc. Ở giai đoạn này gem **chỉ dùng để đếm**.

Art **không bắt buộc**, vì GDD 12.2 ghi rõ là placeholder và grey-box. Dù vậy Artist không nên ngồi chờ: Vertical Slice cần art bản cuối, và art là khâu mất nhiều thời gian nhất.

### 3.2. Kickoff (bắt buộc, Lead làm trước vì các vai trò khác phải chờ)

| ID | Việc | Ai cần |
| :-- | :-- | :-- |
| **FP-01** | **Metrics sheet:** độ cao nhảy, khoảng rơi an toàn / mất máu / chết, khoảng cách ngang nhảy tới được, tầm nhìn camera, kích thước tile và hitbox của player. Lấy từ `prototype_parameters.md` sau khi đã tuning, ghi rõ là đã chốt | Level Designer, Artist |
| **FP-02** | **Quy chuẩn chunk** (Lead, Level Designer và Systems Programmer cùng chốt): kích thước, vị trí lối vào và lối ra, cách đặt quái và đồ vật phá được, chunk có chứa gem không | Level Designer, Systems Programmer |
| **FP-03** | Bảng sở hữu file (mục 3.7) và danh sách signal trong `Events`. Hiện đã có `gem_collected` và `run_ended` | Cả nhóm |

Đề xuất cho FP-02: quái và đồ vật **đặt thẳng trong chunk** như các section của prototype, để Level Designer nhìn thấy ngay trong editor. Đặt qua `Marker2D` rồi spawn ngẫu nhiên thì để sang Giai đoạn 2.

### 3.3. Bắt buộc

| ID | Vai trò | Việc | Chi tiết |
| :-- | :-- | :-- | :-- |
| **FP-10** | Systems Programmer | Gem (`scenes/pickups/gem.tscn`) | Layer `pickup`, mask `player`. Khi rơi ra thì văng nhẹ rồi rơi xuống, tự hút về player khi tới gần. Thông số đặt trong Resource riêng. Khi nhặt thì phát `Events.gem_collected` |
| **FP-11** | Systems Programmer | `GemDropper` (`scripts/components/`) | Nghe `HealthComponent.died` rồi sinh N gem vào node `Pickups`, không sinh vào chính quái |
| **FP-12** | Systems Programmer | Đồ vật phá được | Layer `breakable`. Player đứng được lên trên (mask của player đã có `breakable`), đạn bắn vỡ được (mask của đạn cũng đã có). Dùng `HealthComponent` và `GemDropper`. Nhìn phải khác tường thường dù chỉ là placeholder (GDD 3.5, 7.2) |
| **FP-13** | Systems Programmer | Đếm gem | `RunState` giữ số gem của run hiện tại, `reset()` khi bắt đầu run. Số gem hiện trên debug overlay, như vậy là đủ cho QA-GEM-01 |
| **FP-06** | Lead | Quái rơi gem | Gắn `GemDropper` vào `patrol_enemy.tscn` |
| **FP-20** | Level Designer | Làm quen công cụ | Node `Block`, kích thước section ở `prototype_parameters.md` mục 3. Dựng bằng `Block`, chưa cần tileset |
| **FP-21** | Level Designer | **Màn mở đầu** theo GDD 4.2 | Dạy theo thứ tự: di chuyển và nhảy, bắn một quái đơn giản, gem và đồ vật phá được, cuối cùng là một đoạn rơi có kiểm soát để dạy rằng rơi quá nhanh thì nguy hiểm. Bỏ qua phần upgrade và mua đồ, vì shop để sang Giai đoạn 2 |
| **FP-23** | Level Designer | Checklist cho màn (GDD 3.10) | Không có sát thương bắt buộc, không có cú rơi bất khả thi |
| **FP-08** | Lead | Review PR | Mỗi PR có test trong `tests/unit/` và chạy qua hết test |

Làm theo thứ tự **FP-10 → FP-11 → FP-12**, vì Level Designer cần đồ vật phá được để đặt vào màn. Trong lúc chờ FP-12, Level Designer dùng `Block` khác màu để đánh dấu chỗ sẽ đặt đồ vật phá được.

### 3.4. Nên có

Thứ tự trong bảng là thứ tự ưu tiên.

| ID | Vai trò | Việc | Chi tiết | Vì sao nên làm bây giờ |
| :-- | :-- | :-- | :-- | :-- |
| **FP-07** | Lead | **Thiết kế economy** | Q-02 (điểm), Q-03 (mở khóa gì), Q-07 (Frenzy), shop bán gì, giá và tần suất xuất hiện. Ghi vào GDD 3.8 và 15.1 | **Phải xong trước Giai đoạn 2**, vì Systems Programmer cần nó để làm shop. GDD 12.5 yêu cầu chốt economy trước khi sản xuất nội dung |
| **FP-30** | Artist | Style guide | Palette biome 1 và màu của các vật quan trọng với gameplay (player, quái, đạn, gem, hazard). Quy tắc viền. Quy tắc dễ đọc theo GDD 7.3: phân biệt bằng hình dạng, không chỉ bằng màu | Art là khâu dài nhất của Giai đoạn 2. Làm được ngay, không phụ thuộc gì |
| **FP-31** | Artist | Bảng kích thước | Sprite so với hitbox của player, quái, gem, đạn, tile 16 px. Phụ thuộc Q-04 và TDD 11.2 | Tránh vẽ sai kích thước rồi phải vẽ lại |
| **FP-32** | Artist | Thử độ dễ đọc | Vẽ mockup 640×360 cảnh đang rơi nhanh, sau đó làm sprite bản đầu cho player (idle, fall, shoot), quái tuần tra, gem, đồ vật phá được, vài tile | Phát hiện sớm nếu sprite khó đọc khi rơi nhanh |
| **FP-04** | Lead | `game.tscn` | Dựng theo cây scene ở TDD mục 4 (World / LevelChunks / Player / Enemies / Projectiles / Pickups / Camera / HUD). `game.gd` nối `player.died` sang `Events.run_ended` | Là nơi gắn HUD, màn kết quả và chunk loader vào. Nếu chưa làm thì ghép màn vào một scene giống `prototype_level.tscn` |
| **FP-14** | Systems Programmer | HUD (`scenes/ui/hud.tscn`) | Máu (nghe `Events.player_health_changed`), ammo (`game.gd` nối `player.ammo_changed` vào HUD), gem. Không che mất phía dưới màn hình. Debug overlay vẫn giữ, bật tắt bằng một phím | Người chơi thử không phải đọc debug overlay |
| **FP-15** | Systems Programmer | Màn Run Results | Lý do chết viết dễ hiểu ("Hết máu" / "Rơi quá nhanh"), gem của run này, tổng gem, nút chơi lại | Giúp người chơi hiểu vì sao mình chết (rủi ro ở GDD 12.5) |
| **FP-05** | Lead | Phản hồi theo GDD 2.7 | Quái nháy và khựng khi trúng đạn, player phản ứng khi mất máu, hiệu ứng tiếp đất mạnh, hiệu ứng chết khi tiếp đất ở tốc độ chết. Screen shake có nút tắt (GDD 8.6) | Playtest đánh giá cảm giác chính xác hơn |
| **FP-17** | Systems Programmer | `SaveData` | Đọc và ghi `user://save.cfg` có trường `version`. Cộng tổng gem **trước khi** hiện màn kết quả (TDD mục 9) | Làm được ngay phần gem của QA-RESET-01 |
| **FP-16** | Systems Programmer | Ghép chunk theo thứ tự cố định | `LevelChunks` nhận một danh sách chunk rồi xếp chồng theo chiều dọc, đúng quy chuẩn FP-02. Tự chỉnh `limit_bottom` của camera | Sang Giai đoạn 2 chỉ cần đổi sang chọn ngẫu nhiên |
| **FP-22** | Level Designer | 3–5 chunk thường | Theo quy chuẩn FP-02, qua checklist FP-23 | Thử quy chuẩn chunk, có sẵn vật liệu để ghép ngẫu nhiên |
| **FP-33** | Artist | Danh sách asset (GDD 7.4) | Mỗi asset có ID và tên file | Dùng để lên kế hoạch art cho Giai đoạn 2 |
| **FP-09** | Lead | Build Windows | Tạo export preset (TDD mục 10) | Cho người ngoài nhóm chơi thử dễ hơn |

Artist xuất file vào `assets/` theo quy ước đặt tên. Người sở hữu scene sẽ thay placeholder bằng sprite. Artist không sửa scene của người khác.

### 3.5. Ghép lại

Lead ghép màn mở đầu, gem và đồ vật phá được vào một scene chơi được. Đã có FP-04 thì ghép vào `game.tscn` và đặt nó làm main scene. Chưa có thì dùng một scene giống `prototype_level.tscn`. `test_level.tscn` giữ lại làm phòng thử nhanh.

### 3.6. Điều kiện qua

**Bắt buộc:**

- [ ] Màn mở đầu dạy đủ theo thứ tự ở GDD 4.2. Systems Programmer cho 3–5 người mới chơi thử theo GDD 13.2 (các task 1, 2, 3, 6, 7): **họ làm được hết mà không cần ai giải thích**.
- [ ] Diệt quái và phá đồ vật đều rơi ra gem, nhặt được, số gem tăng đúng (QA-GEM-01, trừ phần Gem High).
- [ ] Đạt cả hai kiểu thua (QA-DEATH-01, QA-LAND-02). Tiếp đất ở tốc độ an toàn thì không mất máu (QA-LAND-01).
- [ ] Camera cho thấy đủ phía dưới trong màn mở đầu (QA-CAM-01). R chơi lại được.
- [ ] Test tự động chạy qua hết.

**Nên có** (không chặn việc qua giai đoạn, phần nào chưa xong thì chuyển sang Giai đoạn 2):

- [ ] FP-07 (economy) đã ghi vào GDD. Phần này **chặn việc bắt đầu shop** ở Giai đoạn 2.
- [ ] HUD thay được debug overlay, màn kết quả ghi đúng lý do chết.
- [ ] Phần gem của QA-RESET-01: tắt game ngay ở màn kết quả, mở lại thì tổng gem vẫn còn.
- [ ] Sprite bản đầu đọc rõ khi đang rơi ở tốc độ tối đa.
- [ ] Build Windows chạy được trên máy khác.

### 3.7. Sở hữu file

| Vai trò | File |
| :-- | :-- |
| **Lead** | `scripts/player/`, `scenes/player/`, `scenes/enemies/`, `scripts/enemies/`, `scripts/weapons/`, `game.tscn`, `project.godot` |
| **Systems Programmer** | `scripts/autoloads/`, `scenes/pickups/`, `scenes/ui/`, các component mới trong `scripts/components/`, chunk loader |
| **Level Designer** | `scenes/levels/upper_caverns/` (mỗi chunk một file) |
| **Artist** | `assets/` |

Mỗi file `.tscn` chỉ có một người sở hữu, vì merge conflict trong `.tscn` rất khó gỡ. Muốn sửa file của người khác thì nhắn trước, hoặc nhờ chính người đó sửa.

### 3.8. Thứ tự phụ thuộc

```
Bắt buộc:
FP-01, 02, 03 (kickoff) ──┬─► Level Designer: FP-20 ─► FP-21 ─► FP-23 ──┐
                          └─► Systems: FP-10 ─► FP-11 ─► FP-12 ──────────┼─► Ghép lại ─► Playtest
                                       FP-13 ────────────────────────────┤
Lead: FP-06 (sau FP-11) ─────────────────────────────────────────────────┘

Nên có (song song, khi còn người rảnh):
Lead:      FP-07 (phải xong trước Giai đoạn 2) ─► FP-04 ─► FP-05, FP-09
Systems:   (sau FP-13) FP-14 ─► FP-15 ─► FP-17 ─► FP-16
Level:     (sau FP-21) FP-22
Artist:    FP-30 (làm ngay) ─► FP-31 (sau Q-04) ─► FP-32 ─► FP-33
```

Đường dài nhất là: kickoff → đồ vật phá được (FP-12) → Level Designer đặt vào màn mở đầu → playtest.

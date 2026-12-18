# Metrics sheet (dựng màn và vẽ)

Cập nhật: 15-12-2026. Dành cho Level Designer và Artist. Tài liệu liên quan: `production_plan.md` (FP-01, FP-02), `prototype_parameters.md`.

**Trạng thái:** đã chốt cho Giai đoạn 1. Còn chờ playtest H-01/H-02 với người lạ (GDD 13), kết quả có thể làm đổi số liệu.

**Nguồn:** mọi con số ở đây suy ra từ thông số trong `prototype_parameters.md`. Số nhảy xa và tầm nhìn khi đứng yên được tính trong file này từ thông số ở `prototype_parameters.md`; đổi `run_speed`, `jump_velocity`, `gravity` hoặc camera thì tính lại. Ai đổi thông số làm lệch một số ở đây thì sửa file này trong cùng PR (`code_workflow.md` mục 7). Các số được tính theo từng tick 60 Hz, giống trong game, nên có thể lệch vài px so với công thức.

---

## 1. Lưới và khung hình

| Con số | Giá trị |
| :-- | :-- |
| Tile | 16×16 px |
| Màn hình | 640×360 px, cao khoảng 22,5 hàng tile |
| Giếng | 14 cột (cột 0..13, x 0..224). Cột 0 và 13 là tường |
| Lòng giếng | cột 1..12 (x 16..208, 192 px) |
| Dải tối mỗi bên giếng | 208 px (màn hình x 0..208 và 432..640), dùng cho HUD |

## 2. Player

| Số liệu | Giá trị | Luật dựng màn |
| :-- | :-- | :-- |
| Hitbox | 10×14 px, đáy ở 8 px dưới gốc của player (tâm lệch xuống 1 px) | Khe dọc rộng **≥ 1 tile**, khuyên 2 tile. Khe ngang cao **≥ 2 tile** |
| Nhảy cao (giữ nút) | khoảng 58 px (3,6 tile) | Bậc cao **tối đa 3 tile**. Ở màn mở đầu khuyên ≤ 2 tile |
| Nhảy cụt (nhả nút ngay) | khoảng 19 px (1 tile) | |
| Nhảy xa, cùng độ cao, chạy hết tốc | khoảng 105 px (6,5 tile) | Khoảng trống phải nhảy qua **tối đa 5 tile** |
| Nhảy xa khi bậc cao hơn 2 tile | khoảng 87 px | Khoảng trống tối đa 4 tile |
| Nhảy xa khi bậc cao hơn 3 tile | khoảng 75 px | Khoảng trống tối đa 3 tile |
| Nảy sau khi dẫm quái (giữ nút) | khoảng 53 px (3,3 tile) | |
| Chạy | 150 px/s (khoảng 9 tile/s) | |

## 3. Rơi và bắn

| Số liệu | Giá trị |
| :-- | :-- |
| Tốc độ rơi tối đa | 480 px/s (30 tile/s). Rơi khoảng 118 px (7,4 tile) thì đạt |
| Rơi qua một đơn vị chunk (22 hàng) ở tốc độ tối đa | khoảng 0,73 s |
| Một phát bắn khi đang rơi | cắt hết tốc độ rơi, nhấc nhẹ lên |
| Số đạn | 8, nạp lại khi tiếp đất hoặc dẫm quái |
| Bắn chết quái thường (15 máu) | 2 phát súng thường, 1 phát khi Frenzy (D-19). Một băng đạn giết được khoảng 4 quái nếu không trượt phát nào. Dẫm thì chết ngay. **Rùa (quái tuần tra) chỉ dẫm được** (D-29): đạn vỡ trên mai, không mất máu. Dẫm thì nạp lại đạn, nên rùa không tốn đạn |
| Phá khối (10 máu) | 1 phát |
| Hết đạn, mỗi lần bấm | hãm được khoảng 26 px |
| Tiếp đất | luôn an toàn ở mọi độ cao (D-13) |
| Đáp lên quái gai | mất 1 máu, bị hất lên, không nạp đạn (D-17) |
| Chạm gai địa hình, từ bất kỳ hướng nào | mất 1 máu, bị hất lên (khoảng 1 tile), không nạp đạn (D-23). Đạn bắn xuyên qua, gai không vỡ |

Vì tiếp đất luôn an toàn nên **không có cú rơi nào nguy hiểm tự thân**. Nguy hiểm chỉ đến từ chỗ đáp, ví dụ quái gai hoặc gai địa hình ở bên dưới.

## 4. Camera

| Số liệu | Giá trị |
| :-- | :-- |
| Tầm nhìn dưới chân khi rơi ở tốc độ tối đa | khoảng 144 px (9 tile), tức khoảng 0,3 s để phản ứng |
| Tầm nhìn dưới chân khi đứng yên | khoảng 212 px (13 tile) |

Luật: camera nhìn xuống được khoảng 9 tile dưới chân khi rơi hết tốc độ (13 tile khi đứng yên). Vì vậy thứ gì player phải tránh sau một cú rơi dài thì phải để lại cho player một lối tránh mà họ **nhìn thấy trong tầm đó**: trong 9 tile phía dưới phải có chỗ để di chuyển sang bên hoặc hãm lại. Không bao giờ đặt quái gai hay gai địa hình ngay dưới một cú rơi mà player không có lối nào để lách sang (GDD 3.10).

## 5. Quái và vật thể

| Vật | Kích thước va chạm | Ghi chú |
| :-- | :-- | :-- |
| Quái tuần tra | hurtbox (vùng nhận đạn) 16×16 px | Tâm quái cao hơn mặt platform 8 px |
| Quái tuần tra | hitbox gây sát thương 14×10 px | Tâm thấp hơn tâm quái 3 px |
| Quái tuần tra | vùng dẫm 18×8 px | Tâm cao hơn tâm quái 6 px |
| Quái gai | hurtbox 14×12 px | Tâm quái cao hơn mặt platform 8 px. Tâm hurtbox thấp hơn tâm quái 2 px |
| Quái gai | hitbox gây sát thương 10×6 px | Tâm thấp hơn tâm quái 5 px |
| Quái gai | vùng gai 12×6 px | Tâm cao hơn tâm quái 2 px. Quái gai nhỏ cỡ `sprCrawler` của Downwell, nên ba vùng thu nhỏ theo hình (Lead, 15-12-2026, VS-31). Số cụ thể là đề xuất. Thân vẫn tính rộng 16 px khi kiểm chỗ đặt (mục 6.3) |
| Gai địa hình | hình 16×16 px (một ô), vùng gây sát thương 12×16 px | `scenes/hazards/terrain_spikes.tscn` (VS-03): đặt thẳng dưới `Hazards`, tâm nằm giữa ô. Hở 2 px mỗi bên nên đứng ở ô bên cạnh không bị trúng, nhưng giữa hai gai liền nhau không có chỗ lọt |
| Đạn của player | 4×8 px | |
| Gem | thân va chạm 8×8 px. Hình vẽ 6×6 px, kể cả viền là 8×8, vừa khít thân va chạm. Vùng nhặt là hình tròn bán kính 8 px, vùng hút bán kính 48 px (`GemTuning.magnet_radius`) | |
| Trạm power-up | hình 32×32 px (hai ô). Đáy cách tâm 8 px như thân 16×16 cũ, nên đỉnh cao hơn tâm 24 px (Lead, 18-12-2026, VS-31b). Vùng nhận biết 64×32 px quanh tâm | `scenes/rooms/power_up_station.tscn` (VS-12): đặt vào chỗ của marker `PowerUp` (mục 6.6). Hình (VS-31b): viên gem xanh ngọc lơ lửng trong bong bóng, đứng trên gò đá; lấy upgrade thì bong bóng nháy ba lần rồi vỡ, còn lại gò đá. Không có chữ gợi ý. Phía trên tâm chừa trống 2 ô cho hình. Player đứng yên trong vùng thì nút nhảy thành nút mở bảng chọn, nên cạnh trạm phải có sàn rộng ít nhất 2 ô mỗi bên. Thân không chặn đường (không va chạm với player) |
| Shop | hình người bán 24×30 px. Đáy cách tâm 8 px như thân 16×16 cũ, nên đỉnh cao hơn tâm 22 px (Lead, 18-12-2026, VS-31b). Vùng nhận biết 64×32 px quanh tâm | `scenes/rooms/shop_station.tscn` (VS-14): đặt vào chỗ của marker `Shop` (mục 6.6). Hình (VS-31b): bà lão mèo trùm áo choàng tím, đeo kính, chống gậy; một khung, không có biển shop. Không có chữ gợi ý. Phía trên tâm chừa trống 2 ô cho hình. Player đứng yên trong vùng thì nút nhảy thành nút mở bảng mua, nên cạnh shop phải có sàn rộng ít nhất 2 ô mỗi bên. Thân không chặn đường |
| Gem lớn | gò rộng 32 px (hai ô), cao 24 px. Đáy cách tâm 16 px như ô 32×32 cũ, đỉnh cao hơn tâm 8 px (Lead, 17-12-2026, VS-31b) | `scenes/breakables/big_gem.tscn` (VS-16): 30 máu, rơi 30 gem (GDD D-28). Hình (VS-31b): một gò gem xanh ngọc viền đen, mép lồi lõm, thỉnh thoảng lấp lánh, nháy trắng khi trúng đạn. Thân va chạm theo đúng dáng gò, nên hai bên sườn dốc, mèo đứng được trên đỉnh. Đặt thẳng dưới `Breakables` tại chỗ marker `BigGem` rồi bỏ marker (mục 6.6). Tâm nằm ở góc ô nên đặt theo toạ độ marker, chừa sàn bên dưới và 1 ô trống mỗi bên cho gem văng ra |
| Đồ vật phá được | 16×16 px (một ô), tâm nằm giữa ô | Hai loại, cùng kích thước và cùng va chạm, đặt thẳng dưới `Breakables`, thay cho ô `breakable_marker`: **có gem** `scenes/breakables/breakable_block.tscn` (đá vụn xám cùng màu tileset, viền đen 1 px, có viên gem xanh ngọc nhỏ và mảnh gem, rơi 2 gem) và **không gem** `scenes/breakables/breakable_block_plain.tscn` (chỉ có đá vụn xám, vỡ không rơi gì). Mỗi loại có 2 kiểu hình, khối tự chọn ngẫu nhiên. Dùng loại không gem để che lối đi hoặc chặn đường mà không thưởng gem. Player đứng lên được, một phát súng thường là vỡ (10 máu, D-19). Khi dựng màn, mỗi khối có gem bị tung xúc xắc: khoảng 60% giữ gem, phần còn lại thành khối không gem và đổi sang hình khối không gem (`ChunkStack.gem_block_chance`, đề xuất). Muốn chỗ nào luôn không gem thì đặt khối không gem. Chunk có marker `BigGem` được giữ nguyên toàn bộ khối. |

## 6. Quy chuẩn chunk

Mỗi biome ghép từ nhiều chunk dựng tay (GDD 3.10, D-10). Theo đúng quy chuẩn thì chunk nào ghép với chunk nào cũng được. Test `tests/unit/test_chunk_standard.gd` tự kiểm các luật 6.2 và 6.3 (gồm cả chỗ đặt quái và gai), nên chạy test là biết chunk có đúng chuẩn không.

### 6.1. Tạo chunk mới

1. Trong FileSystem, nhân bản `scenes/levels/chunk_template.tscn` (chuột phải, Duplicate) vào `scenes/levels/upper_caverns/`.
2. Đặt tên theo quy chuẩn từng loại chunk (VS-20):
   * **Chunk thường theo zone:** `chunk_z<zone>_<height>_<mô_tả>.tscn` (ví dụ: `chunk_z2_1_spike_ledge.tscn` cho chunk Zone 2 cao 1 đơn vị; `chunk_z3_2_gauntlet.tscn` cho chunk Zone 3 cao 2 đơn vị). Thêm tiền tố `z` trước số zone để không nhầm với chiều cao và không trùng tên các chunk cũ (`chunk_1_1`..`chunk_2_3`).
   * **Chunk cố định & đặc biệt:** `intro.tscn`, `end.tscn`, `shop_<N>.tscn`, `power_<N>.tscn`, `big_gem_<N>.tscn`.
3. Đổi tên node gốc sang PascalCase cho khớp với tên file (ví dụ `ChunkZ21SpikeLedge`). Chunk cao 2 đơn vị thì đặt `height_units = 2` ở node gốc, rồi vẽ thêm tường và dời hàng đáy xuống hàng 43.
4. Vẽ địa hình trên node `Terrain` bằng tileset `grey_box`. Chunk chỉ có đúng một `TileMapLayer` tên `Terrain`, giữ ở (0, 0), không dời hay co giãn. Quái đặt thẳng dưới `Enemies`, đồ vật phá được đặt thẳng dưới `Breakables`, gai địa hình đặt thẳng dưới `Hazards`, không tạo node gom nhóm. Chunk mẫu đã có `Hazards`; chunk cũ muốn đặt gai thì thêm một `Node2D` tên `Hazards` dưới node gốc, không có gai thì không cần. Chunk có shop, power-up hay gem lớn thì đánh dấu chỗ đặt theo mục 6.6 (test chỉ xét con trực tiếp, và chỉ xét file nằm ngay trong `upper_caverns/`, không xét thư mục con).
5. Chạy test (README, "Running Tests"). Nếu test báo lỗi, thông báo sẽ ghi tên chunk và tọa độ tile cần sửa.

### 6.2. Kích thước

- Đơn vị chiều cao là **22 hàng (352 px)**. Chunk thường cao 1 hoặc 2 đơn vị. Chunk cố định (màn mở đầu, chuyển biome, boss) được cao hơn, nhưng vẫn phải là số nguyên đơn vị.
- Gốc của chunk là góc trên trái. Hàng 0 ở trên cùng, hàng cuối là 22 × `height_units` − 1.
- Không có tile nào nằm ngoài cột 0..13 hay ngoài các hàng của chunk.

### 6.3. Nối chunk

```
                           1 1 1 1   ← cột 10..13: hàng trên là chục, hàng dưới là đơn vị
       0 1 2 3 4 5 6 7 8 9 0 1 2 3
hàng 0 █ . . . . . . . . . . . . █  ┐
hàng 1 █ . . . . . . . . . . . . █  │ lối vào: 4 hàng trống,
hàng 2 █ . . . . . . . . . . . . █  │ không quái, không đồ vật
hàng 3 █ . . . . . . . . . . . . █  ┘
       █        (tự do)        █
    21 █        (tự do)        █  ← lối ra: Level Designer tự quyết
```

- **Tường:** cột 0 và 13 kín từ hàng 0 tới hàng cuối.
- **Tường chỉ dùng `rock` hoặc `ledge`**, không dùng `breakable_marker`.
- **Lối vào:** hàng 0..3, cột 1..12 trống. Không có quái, đồ vật hay gai nào có tâm ở y < 64 px.
- **Quái tuần tra và quái gai** không va chạm với địa hình (mục 5), nên test kiểm chỗ đặt (chốt 07-12-2026):
  - Tâm quái cao hơn mặt ô 8 px, tức y = 16 × hàng − 8.
  - Muốn quái đứng canh một chỗ thì đặt `patrol_distance` = 0: quái đứng yên, quay mặt sang phải.
  - Suốt quãng tuần tra (x ± `patrol_distance`, thân rộng 16 px), mọi ô bên dưới phải là `rock` hoặc `ledge`. Không đứng trên `breakable_marker` hay đồ vật phá được, vì khi khối vỡ thì quái lơ lửng.
  - Hàng ngay trên mặt đứng phải trống suốt quãng tuần tra: thân quái không chồng lên tile hay đồ vật phá được.
  - Đặt sai thì test báo tên chunk, tên quái và ô bị lỗi, ví dụ `chunk_2_1.tscn: Enemies/PatrolEnemy2 walks off rock or ledge at row 30 col 6`.
- **Gai địa hình** (VS-03, 13-12-2026), test kiểm chỗ đặt:
  - Tâm gai ở giữa ô: x = 16 × cột + 8, y = 16 × hàng + 8. Không xoay, không co giãn.
  - Ô ngay bên dưới phải là `rock` hoặc `ledge`. Không đặt trên `breakable_marker` hay đồ vật phá được, vì khi khối vỡ thì gai lơ lửng.
  - Ô của gai không có tile, đồ vật phá được hay gai khác.
  - Quái không được tuần tra qua ô có gai.
  - Đặt sai thì test báo tên chunk, tên gai và ô bị lỗi, ví dụ `chunk_2_1.tscn: Hazards/TerrainSpikes2 is not on rock or ledge at row 31 col 6`.
  - Test không kiểm độ dài: khuyên **tối đa 4 gai liền nhau** (đề xuất), và bắt đầu zone 2 bằng cụm 1–2 gai.
- **Lối ra không có luật** (Lead bỏ 13-12-2026): vị trí, độ rộng, số lỗ và việc chắn lỗ bằng đồ vật phá được do Level Designer tự quyết theo cảm giác chơi. Test không kiểm hàng cuối, nên phải chơi thử (mục 6.5).
- Vì vậy player có thể rơi vào chunk tiếp theo ở bất kỳ cột nào từ 1 đến 12. Chỗ đáp đầu tiên của chunk phải ổn với mọi vị trí rơi vào.

### 6.4. Tileset `grey_box`

| Ô | Dùng cho |
| :-- | :-- |
| `rock` (xám) | Tường, đất |
| `ledge` (sáng) | Platform |
| `breakable_marker` (cam) | Ô tạm, **không dùng cho chunk mới**. FP-12 đã xong (05-12-2026): đặt thẳng `breakable_block.tscn` dưới `Breakables` (mục 5). Chunk nào còn ô cam thì thay bằng khối thật, mỗi ô một khối, tâm khối ở giữa ô |

Cả 3 ô đều đặc, nhưng `breakable_marker` không được dùng ở tường (mục 6.3). Giai đoạn 1 chưa có gem đặt sẵn trong chunk: gem chỉ rơi ra từ quái và đồ vật phá được.

### 6.5. Những gì máy không kiểm

Phần này kiểm bằng cách chơi thử, theo checklist FP-23: không có sát thương bắt buộc, không có chỗ đáp bất khả thi, luôn xuống được chunk tiếp theo (lối ra, mục 6.3), nguy hiểm nhìn thấy được từ trước (mục 4), và các bậc nhảy hay khoảng trống nằm trong giới hạn ở mục 2.

### 6.6. Đánh dấu shop, power-up và gem lớn

Chốt 07-12-2026. Shop, power-up và gem lớn chưa có trong game (Giai đoạn 2). Trong lúc chờ, chunk đánh dấu chỗ đặt bằng `Marker2D`, **không dùng ô Terrain**: `ledge` là bục thật (player đứng lên được, bị chặn đường), còn `breakable_marker` chỉ dùng cho đồ vật phá được.

```
Shop1 (LevelChunk)
├── Terrain      (TileMapLayer)
├── Enemies
├── Breakables
└── Markers      (Node2D)
    └── Shop     (Marker2D)
```

- `Markers` là `Node2D`, con trực tiếp của node gốc. Chỉ chunk nào cần mới thêm node này.
- Mỗi chỗ đặt là một `Marker2D` nằm thẳng dưới `Markers`, tên theo loại: `Shop`, `PowerUp`, `BigGem`. Nhiều chỗ cùng loại thì thêm số: `BigGem2`.
- Vị trí của marker là tâm của vật sẽ đặt vào. Chừa trống quanh chỗ đó, không vẽ tile để đánh dấu.
- Giống quái và đồ vật, marker không có tâm ở y < 64 px (vùng lối vào, mục 6.3).
- Khi có vật thật ở Giai đoạn 2, hệ thống đặt vật đọc các marker này. Gem lớn là đồ vật phá được: khi có scene thì đặt thẳng dưới `Breakables` và bỏ marker. Gem lớn làm ở VS-16 (30 máu, 30 gem, GDD D-28). Shop và power-up mở bảng chọn khi player đứng yên trên đất cạnh vật (GDD D-26), nên quanh marker phải có sàn để đứng. Kích thước từng vật ghi vào mục 5 khi chốt.

### 6.7. Zone và chỗ đặt phòng đặc biệt

Lead chốt 13-12-2026, làm ở VS-15. Biome có 3 zone (`production_plan.md` 4.1).

- **Độ dài zone đo bằng tổng chiều cao**, khoảng 5 đơn vị mỗi zone, tức 3–4 chunk thường. Phòng đặc biệt không tính vào độ dài này. Số khởi điểm, chỉnh sau khi chơi thử.
- **Phòng đặc biệt chỉ nằm ở ranh giới zone**, theo thứ tự từ trên xuống:

| Vị trí | Phòng, từ trên xuống |
| :-- | :-- |
| Sau intro | Gem lớn (50%) |
| Sau zone 1 | Gem lớn (50%) → power-up (luôn có) |
| Sau zone 2 | Gem lớn (50%) → shop (luôn có) → power-up thứ hai (50%) |
| Sau zone 3 | Không có, tới thẳng `end` |

- Gem lớn đứng trước shop để người chơi có gem mà mua.
- Cách đặt này thay các luật khoảng cách cũ trong `BiomeData` (`min_power_up_gap`, `min_big_gem_gap`). VS-15 bỏ các luật đó và sửa test theo.

## 7. Màn mở đầu (FP-21)

Chốt 07-12-2026, nới lỏng 13-12-2026: chỉ giữ mục tiêu và thứ tự dạy, không quy định chiều cao, số khối hay số hàng. Đặc tả cho `intro.tscn` (GDD 4.2). Màn này là chunk cố định đầu tiên của Upper Caverns, nên vẫn theo đủ quy chuẩn mục 6.

### 7.1. Mục tiêu

Người mới chơi làm được các task 1, 2, 3 và 6 ở GDD 13.2 **mà không cần ai giải thích** (`production_plan.md` 4.4): đi và nhảy, diệt quái (dẫm rùa ở đoạn 2, bắn quái gai ở đoạn 4), nhặt gem từ quái hoặc đồ vật phá được, rơi từ nhiều độ cao và bắn để hãm.

### 7.2. Đã chốt

- **Không có chữ hướng dẫn ở Giai đoạn 1.** Màn dạy hoàn toàn bằng cách bố trí. Nếu playtest cho thấy người chơi bị kẹt thì thêm chữ ở Giai đoạn 2 (GDD 8.4).
- **Không có bước upgrade hay mua đồ** như GDD 4.2 ghi, vì shop để sang Giai đoạn 2.
- **Chiều cao và số đồ vật phá được do Level Designer quyết**, miễn chiều cao là số nguyên đơn vị (mục 6.2). Playtest cho biết màn có quá dài khi phải chơi lại ở mỗi run không.
- **Mỗi đoạn dạy đúng một kỹ năng mới.** Kỹ năng cũ được dùng lại nhưng không kèm nguy hiểm mới.
- Bậc cao **tối đa 2 ô**, khoảng trống phải nhảy qua **tối đa 4 ô** (mục 2).
- Ít quái, để người mới học từng loại một: 1 rùa (quái tuần tra, chỉ dẫm được) và 1 quái gai (chỉ bắn được), theo D-29 (Lead, 15-12-2026).
- **Không có sát thương bắt buộc** (GDD 3.10): đoạn nào cũng có cách qua mà không mất máu.

Lưu ý điều khiển: chỉ có một nút hành động. Đứng trên đất thì bấm là nhảy, đang trên không thì bấm thêm lần nữa là bắn xuống. Người chơi chỉ bắn được sau khi đã nhảy hoặc rơi, nên màn dạy nhảy trước bắn.

### 7.3. Các đoạn, từ trên xuống

Bố trí chỉ là gợi ý. Level Designer tự thiết kế hình dạng và độ dài từng đoạn, miễn giữ thứ tự dạy và mỗi đoạn đạt mục tiêu.

| # | Dạy | Bố trí | Đạt khi |
| :-- | :-- | :-- | :-- |
| 0 | Chỗ xuất phát | Hàng 0–3 trống (mục 6.3). Một sàn đặc để player đứng lúc bắt đầu. `game.tscn` hiện đặt player ở (56, 104), tức sàn ở hàng 7 khoảng cột 1–4. Dựng sàn chỗ khác thì báo Lead dời điểm xuất phát | |
| 1 | Đi, nhảy | Lối xuống nằm phía xa chỗ xuất phát, giữa hai bên có một bức tường thấp 2 ô phải nhảy qua. Không quái, không đồ vật phá được | Qua được bức tường |
| 2 | Dẫm quái | Rơi xuống một sàn an toàn. Phía trước là 1 rùa đứng cạnh lối xuống, đi tiếp thì phải qua chỗ nó. Quãng tuần tra cách chỗ đáp ít nhất 3 ô. **Không bắt buộc giết quái**, nhưng bố trí sao cho nhảy lên rồi đáp xuống đầu rùa là cách tự nhiên nhất để qua. Rùa chỉ dẫm được (D-29): bắn thì đạn vỡ trên mai, người chơi thấy ngay bắn không ăn thua | Rùa chết, rơi 3 gem: lần đầu thấy gem và lực hút. Cú dẫm hất mèo lên |
| 3 | Bắn xuống, đồ vật phá được | Một sàn chắn ngang giếng. Lối xuống **duy nhất** là qua đồ vật phá được: phải nhảy rồi bắn xuống. Có thể thêm 1–2 đồ vật phá được trên một mỏm phụ làm phần thưởng | Phá được khối, nhặt gem, rơi qua lỗ |
| 4 | Bắn để hãm, chọn chỗ đáp | Một giếng thẳng đủ cao (cần ≥ 8 ô để đạt tốc độ rơi tối đa, mục 3). Đáy là một sàn, có 1 quái gai tuần tra ở giữa, ngay dưới chỗ rơi. Hai bên quái có chỗ đáp an toàn nhìn thấy được trong tầm camera (mục 4). Quái gai chết khi bị bắn: dạy "quái gai thì bắn, không dẫm", ngược với rùa ở đoạn 2 | Đáp xuống không mất máu: hãm rồi lách sang bên, hoặc bắn chết quái gai |

### 7.4. Kiểm tra

- `test_chunk_standard` pass (mục 6).
- Checklist FP-23 (mục 6.5), thêm: mỗi đoạn qua được mà không mất máu, và đoạn 3 không qua được nếu không phá khối.
- Buổi chơi thử cuối (`production_plan.md` 4.4): 3–5 người mới chơi làm được hết mà không cần giải thích.

## 8. Cho Artist

- Tile 16×16 px. Độ phân giải 640×360, giếng rộng 224 px ở giữa (D-15).
- Kích thước va chạm ở mục 2 và 5. Tỷ lệ sprite so với hitbox thuộc FP-31.
- **Art cho tileset (VS-30):** atlas 16 ô và 4 mảnh góc lõm `assets/tilesets/upper_caverns.png`, vị trí ô theo TDD 7, mục Terrain art. Code tự chọn ô khi tạo màn (Lead, 13-12-2026), nên mở chunk trong editor vẫn thấy ô xám, chạy `game.tscn` mới thấy hình. Chunk vẫn dựng bằng `rock` của `grey_box` và không phải dựng lại. Không ghi đè `assets/tilesets/grey_box.png`.

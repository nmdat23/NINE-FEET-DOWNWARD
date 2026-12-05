# Metrics sheet (dựng màn và vẽ)

Cập nhật: 27-11-2026. Dành cho Level Designer và Artist. Tài liệu liên quan: `production_plan.md` (FP-01, FP-02), `prototype_parameters.md`.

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
| Hitbox | 10×16 px | Khe dọc rộng **≥ 1 tile**, khuyên 2 tile. Khe ngang cao **≥ 2 tile** |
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
| Hết đạn, mỗi lần bấm | hãm được khoảng 26 px |
| Tiếp đất | luôn an toàn ở mọi độ cao (D-13) |
| Đáp lên quái gai | mất 1 máu, bị hất lên, không nạp đạn (D-17) |

Vì tiếp đất luôn an toàn nên **không có cú rơi nào nguy hiểm tự thân**. Nguy hiểm chỉ đến từ chỗ đáp, ví dụ quái gai ở bên dưới.

## 4. Camera

| Số liệu | Giá trị |
| :-- | :-- |
| Tầm nhìn dưới chân khi rơi ở tốc độ tối đa | khoảng 272 px (17 tile), tức khoảng 0,57 s để phản ứng |
| Tầm nhìn dưới chân khi đứng yên | khoảng 212 px (13 tile) |

Luật: camera nhìn xuống được khoảng 17 tile dưới chân khi rơi hết tốc độ (13 tile khi đứng yên). Vì vậy thứ gì player phải tránh sau một cú rơi dài thì phải để lại cho player một lối tránh mà họ **nhìn thấy trong tầm đó**: trong 17 tile phía dưới phải có chỗ để di chuyển sang bên hoặc hãm lại. Không bao giờ đặt quái gai ngay dưới một cú rơi mà player không có lối nào để lách sang (GDD 3.10).

## 5. Quái và vật thể

| Vật | Kích thước va chạm | Ghi chú |
| :-- | :-- | :-- |
| Quái tuần tra, quái gai | hurtbox (vùng nhận đạn) 16×16 px | Tâm quái cao hơn mặt platform 8 px |
| Quái tuần tra, quái gai | hitbox gây sát thương 14×10 px | Tâm thấp hơn tâm quái 3 px |
| Quái tuần tra, quái gai | vùng dẫm / vùng gai 18×8 px | Tâm cao hơn tâm quái 6 px |
| Đạn của player | 4×8 px | |
| Gem | thân va chạm 8×8 px, hình thoi 8×10 px màu cyan (placeholder). Vùng nhặt là hình tròn bán kính 8 px, vùng hút bán kính 48 px (`GemTuning.magnet_radius`) | |
| Đồ vật phá được | 16×16 px (một ô), tâm nằm giữa ô | `scenes/breakables/breakable_block.tscn`: đặt thẳng dưới `Breakables`, thay cho ô `breakable_marker`. Màu cam có vết nứt, khác tường xám. Player đứng lên được, một viên đạn là vỡ, rơi 2 gem |

## 6. Quy chuẩn chunk

Mỗi biome ghép từ nhiều chunk dựng tay (GDD 3.10, D-10). Theo đúng quy chuẩn thì chunk nào ghép với chunk nào cũng được. Test `tests/unit/test_chunk_standard.gd` tự kiểm các luật 6.2 và 6.3, nên chạy test là biết chunk có đúng chuẩn không.

### 6.1. Tạo chunk mới

1. Trong FileSystem, nhân bản `scenes/levels/chunk_template.tscn` (chuột phải, Duplicate) vào `scenes/levels/upper_caverns/`.
2. Đặt tên `chunk_<NN>_<mô_tả>.tscn`, ví dụ `chunk_01_zigzag.tscn`. Màn mở đầu là `intro.tscn`.
3. Đổi tên node gốc cho khớp. Chunk cao 2 đơn vị thì đặt `height_units` = 2 ở node gốc, rồi vẽ thêm tường và dời hàng đáy xuống hàng 43.
4. Vẽ địa hình trên node `Terrain` bằng tileset `grey_box`. Chunk chỉ có đúng một `TileMapLayer` tên `Terrain`, giữ ở (0, 0), không dời hay co giãn. Quái đặt thẳng dưới `Enemies`, đồ vật phá được đặt thẳng dưới `Breakables`, không tạo node gom nhóm (test chỉ xét con trực tiếp, và chỉ xét file nằm ngay trong `upper_caverns/`, không xét thư mục con).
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
    21 █ . . . █ █ █ █ █ █ █ █ █ █  ← lối ra: lỗ ở cột 1..3
```

- **Tường:** cột 0 và 13 kín từ hàng 0 tới hàng cuối.
- **Tường và sàn lối ra chỉ dùng `rock` hoặc `ledge`**, không dùng `breakable_marker`. Nếu không, đồ vật phá được có thể mở toang sàn và player rơi ra ngoài x 16..64.
- **Lối vào:** hàng 0..3, cột 1..12 trống. Không có quái hay đồ vật nào có tâm ở y < 64 px.
- **Lối ra:** hàng cuối đặc ở cột 4..12 và trống ở cột 1..3 (x 16..64).
- Nhờ vậy player luôn rơi vào chunk tiếp theo ở khoảng x 16..64. Chỗ đáp đầu tiên của chunk nên đặt dựa trên điều này.

### 6.4. Tileset `grey_box`

| Ô | Dùng cho |
| :-- | :-- |
| `rock` (xám) | Tường, đất |
| `ledge` (sáng) | Platform |
| `breakable_marker` (cam) | Chỗ sẽ đặt đồ vật phá được. FP-12 xong thì thay ô này bằng đồ vật thật |

Cả 3 ô đều đặc, nhưng `breakable_marker` không được dùng ở tường và sàn lối ra (mục 6.3). Giai đoạn 1 chưa có gem đặt sẵn trong chunk: gem chỉ rơi ra từ quái và đồ vật phá được.

### 6.5. Những gì máy không kiểm

Phần này kiểm bằng cách chơi thử, theo checklist FP-23: không có sát thương bắt buộc, không có chỗ đáp bất khả thi, nguy hiểm nhìn thấy được từ trước (mục 4), và các bậc nhảy hay khoảng trống nằm trong giới hạn ở mục 2.

## 7. Cho Artist

- Tile 16×16 px. Độ phân giải 640×360, giếng rộng 224 px ở giữa (D-15).
- Kích thước va chạm ở mục 2 và 5. Tỷ lệ sprite so với hitbox thuộc FP-31.
- **Thay art cho tileset:** vẽ atlas mới theo đúng lưới 16 px và đúng vị trí ô như `assets/tilesets/grey_box.png` (`rock`, `ledge`, `breakable_marker` từ trái sang phải), xuất vào `assets/tilesets/`, rồi báo Lead để đổi texture trong `resources/tilesets/grey_box.tres`. Giữ đúng vị trí ô thì các chunk không phải dựng lại.

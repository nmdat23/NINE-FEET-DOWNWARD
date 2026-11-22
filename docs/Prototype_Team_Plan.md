# NINE FEET DOWNWARD — Kế hoạch làm việc nhóm: Mechanics Prototype

Tài liệu tham chiếu: `Nine_Feet_Downward_GDD_v1.0.md`, `Design_Decisions_v1.1.md` (mục 4: Phạm vi Mechanics Prototype).

---

## 0. Mục tiêu

**Câu hỏi cần trả lời:** vòng lặp "rơi → bắn xuống để diệt quái và hãm tốc → canh để không đáp đất quá nhanh" có vui không? (giả thuyết H-01, H-02)

**Nhân sự:**

| Vai | Phụ trách |
| :-- | :-- |
| **A — Core owner** | Dựng khung sườn, sở hữu feel chuyển động (rơi, recoil, ammo), review code lõi của player |
| **B — Cú rơi an toàn** | Máu, luật tiếp đất, camera, báo hiệu tốc độ, các đoạn rơi trong màn (H-02, H-05) |
| **C — Gặp quái** | Quái, va chạm, stomp, nảy, các đoạn có quái trong màn (H-01) |
| **Artist** | Style, silhouette, placeholder, pipeline, quan sát playtest |

**Nguyên tắc chia việc:** mỗi người sở hữu trọn vẹn một trải nghiệm, từ code tới màn chơi. Khi playtest phát hiện vấn đề, nhóm biết ngay ai xử lý.

---

## 1. Giai đoạn 1 — A dựng khung sườn (1–2 ngày)

| ID | Nhiệm vụ | Hoàn thành khi |
| :-- | :-- | :-- |
| A-00 | Input map, collision layers, file tuning, cấu trúc thư mục | Ai mở project cũng dùng chung được |
| A-01 | Chạy trái phải, nhảy | Nhảy qua platform được |
| A-02 | Trọng lực, tốc độ rơi tối đa | Rơi có đà, chạm trần tốc độ thì không tăng nữa |
| A-03 | Bắn J, projectile chỉ đi xuống | Không bắn được hướng khác |
| A-04 | Recoil, trần vận tốc đi lên | Hãm được, lơ lửng được, không leo ngược màn được |
| A-05 | Ammo 8 phát, nạp khi đáp đất | Hết đạn thì không bắn được, đáp đất thì nạp đầy |
| A-06 | Phát hiện tiếp đất | Phát signal `landed(impact_speed)` với vận tốc đọc **trước** va chạm |
| A-07 | Phòng test, camera đơn giản, restart R, overlay tối thiểu (vận tốc dọc, ammo) | Xem tiêu chí bên dưới |

**Input map:** A/D và mũi tên để di chuyển, Space để nhảy, J để bắn, R để chơi lại, Esc để tạm dừng.

**Collision layers:** dùng các layer đã có trong project: `world`, `player`, `enemy`, `player_projectile`, `enemy_projectile`, `hazard`, `pickup`, `breakable`.

**Điểm nối phải có sẵn trong khung:**

- Signal: `landed(impact_speed)`, `shot_fired`, `ammo_changed`, `died`.
- Hàm công khai: `apply_recoil(force, max_rise)`, `bounce(force)`, `refill_ammo()`, `die(cause)`. Vận tốc đọc trực tiếp qua property `velocity` có sẵn của engine.
- Hợp đồng cho quái và vật phá được: có hàm `take_hit(damage: int)` thì bị đạn bắn trúng.
- Node con để trống: `Health`, `LandingCheck`.
- Chỗ để `evaluate_impact(speed)`: hàm luật tiếp đất dùng chung. B viết, C gọi khi xử lý stomp.

**Hoàn thành giai đoạn 1 khi:** người khác mở project, nhấn Play, chạy nhảy được, rơi xuống, bắn hãm tốc được, thấy vận tốc lúc tiếp đất hiện trên màn hình, và nhấn R để chơi lại.

Trong giai đoạn này chỉ chỉnh feel ở mức "không sai", chưa cần "hay".

---

## 2. Giai đoạn 2 — Bàn giao

- **Ghi chú khung** (khoảng 1 trang): cấu trúc scene player, danh sách điểm nối, ý nghĩa từng thông số trong file tuning, phần nào đã ổn định, phần nào còn chưa chắc.
- **Walkthrough** 30–60 phút cho B và C: chạy thử, đi qua code, trả lời câu hỏi.
- **Chốt tại buổi bàn giao:**
  - Chữ ký hàm `evaluate_impact(speed)`: nhận vào gì, trả về gì.
  - Màn chơi chia thành các đoạn hoặc scene riêng: đoạn rơi của B, đoạn quái của C.
  - Người nhận overlay (B-06) và playtest (C-06). Mặc định: B làm overlay, C tổ chức playtest, artist hỗ trợ quan sát.

---

## 3. Giai đoạn 3 — Làm song song

### A — Chuyển động

| ID | Nhiệm vụ |
| :-- | :-- |
| A-08 | Toggle giữ J bắn liên tục hoặc nhấn từng phát (Q-05) |
| A-09 | Chỉnh số ammo, lực hãm, trần vận tốc đi lên (Q-06) |
| A-10 | Review mọi PR chạm vào code lõi của player |
| A-11 | Cùng B chỉnh ngưỡng tiếp đất. Cùng C chỉnh lực nảy |

### B — Cú rơi an toàn

| ID | Nhiệm vụ | Hoàn thành khi |
| :-- | :-- | :-- |
| B-01 | Máu, máu về 0 thì chết | Chết xong nhấn R chơi lại được |
| B-02 | `evaluate_impact(speed)`, toggle mất máu hoặc chết ngay (Q-01) | Dưới ngưỡng an toàn, vượt ngưỡng bị phạt theo toggle |
| B-03 | Camera bám theo xuống dưới, có look-ahead | Rơi nhanh vẫn nhìn thấy mặt đất kịp để hãm |
| B-04 | Báo hiệu tốc độ nguy hiểm (nhân vật đổi màu hoặc hiện số) | Người chơi biết mình sắp vượt ngưỡng trước khi chạm đất |
| B-05 | Màn: các đoạn rơi ngắn và rơi dài | Có đủ tình huống để thử ngưỡng |
| B-06 | Overlay: ammo, máu, ngưỡng, trạng thái các toggle *(mặc định)* | Cả nhóm nói chuyện bằng số liệu được |

### C — Gặp quái

| ID | Nhiệm vụ | Hoàn thành khi |
| :-- | :-- | :-- |
| C-01 | Quái đi qua lại, bắn trúng thì chết | Quái tuần tra trên platform, trúng đạn thì biến mất |
| C-02 | Quái chạm vào player gây sát thương | Máu giảm, có khoảng bất tử ngắn sau khi trúng đòn |
| C-03 | Stomp: dẫm thì quái chết, gọi `evaluate_impact`, nạp ammo (D-06) | Dẫm chậm thì an toàn, dẫm nhanh thì vẫn bị phạt |
| C-04 | Nảy sau khi dẫm, có toggle và lực nảy chỉnh được (Q-08) | Chơi được combo dẫm → nảy → bắn → dẫm |
| C-05 | Màn: các đoạn có quái | Có đủ tình huống để thử bắn và dẫm |
| C-06 | Playtest: kịch bản, phiếu quan sát, giữ tuning log *(mặc định)* | Xem giai đoạn 4 |

*C-02 không có trong tài liệu thiết kế, nhưng prototype cần có thì máu mới có ý nghĩa ngoài sát thương tiếp đất.*

**Thứ tự:** B làm **B-02 trước tiên**, vì C cần `evaluate_impact` để làm stomp (C-03). Trong lúc chờ, C làm C-01 (quái đi qua lại), phần này không phụ thuộc vào B.

### Artist (song song suốt các giai đoạn)

- Moodboard cho 4 biome.
- Phác silhouette mèo + mech ở 16 / 24 / 32 px, dùng để chốt Q-04.
- Bảng màu và hình dạng placeholder cho player, quái, đạn, nền, hazard. Không chỉ dựa vào màu (GDD 7.3).
- Đề xuất hình ảnh báo hiệu tốc độ nguy hiểm, phối hợp với B.
- Thử pipeline: đưa một sprite vào Godot ở **nhánh riêng**, không merge vào main.
- Quan sát playtest, ghi lại những chỗ người chơi nhìn không ra.

---

## 4. Giai đoạn 4 — Playtest và chốt

Cho 3–5 người chưa từng chơi thử, **không giải thích gì**, rồi quan sát xem họ có:

- tự hiểu rằng chỉ bắn xuống được;
- hiểu vì sao mình chết khi đáp đất;
- chủ động bắn để hãm tốc;
- muốn chơi lại.

Ghi thêm: thời gian tới phát bắn trúng đầu tiên, số lần chết do tiếp đất và người chơi có hiểu vì sao không, sát thương đã nhận (GDD 13.3).

**Đầu ra:**

- Câu trả lời cho Q-01, Q-05, Q-06, Q-08.
- Bộ thông số tuning đã chốt.
- Kết luận: vòng lặp có vui hay không.
- Cập nhật GDD lên v1.1, rồi chuyển sang First Playable.

---

## 5. Mốc quyết định

| Khi nào | Chốt gì | Ai |
| :-- | :-- | :-- |
| Hết giai đoạn 1 | Kích thước nhân vật, hướng resolution (Q-04) | A + Artist |
| Buổi bàn giao | `evaluate_impact`, cách chia màn, người nhận overlay và playtest | Cả nhóm |
| Trước playtest | Cả nhóm đã thử đủ các toggle (Q-01, Q-05, Q-08) | Cả nhóm |
| Sau playtest | Vòng lặp có vui không, bộ thông số chốt (Q-06) | Cả nhóm |

---

## 6. Quy tắc chung

- **Main luôn chạy được.** Mỗi tính năng làm trên một nhánh, PR nhỏ, có người khác chơi thử rồi mới merge.
- **Mỗi scene chỉ có một người sửa.** Muốn sửa scene của người khác thì nhờ chủ scene. Code lõi của player thay đổi qua PR do A review.
- **File tuning:** mỗi người chỉ sửa nhóm thông số của mình. Commit ghi rõ đổi gì và vì sao, ví dụ `tuning: recoil 120→150, hãm chưa đủ khi rơi dài`.
- **Tuning log:** mỗi lần đổi thông số quan trọng đều ghi lại tên thông số, giá trị cũ → mới, và cảm nhận.
- **Mỗi lần chỉ đổi một biến** rồi chơi thử.
- **Feel session** khi xong mỗi giai đoạn: cả nhóm cùng chơi bản trên main, mỗi người nói một điều thấy "sai" và một điều thấy "đã".
- **Kết luận dựa vào playtest**, không dựa vào cảm nhận của người làm ra phần đó.
- **Ngoài phạm vi:** gem, đồ phá được, shop, Frenzy, điểm, unlock, nhiều vũ khí, nhiều loại quái, ghép chunk, art thật, âm thanh, menu.

---

## 7. Giá trị tạm (từ Design Decisions mục 4)

| Thông số | Giá trị tạm |
| :-- | :-- |
| Ammo | 8 phát |
| Lực đẩy mỗi phát | khoảng 1/3 tốc độ rơi tối đa |
| Trần vận tốc đi lên khi bắn | thấp, đủ để lơ lửng hoặc nhích lên nhẹ |
| Lực nảy sau khi dẫm | khoảng 1/2 lực nhảy |
| Resolution tạm | 640×360, tile 16×16 |

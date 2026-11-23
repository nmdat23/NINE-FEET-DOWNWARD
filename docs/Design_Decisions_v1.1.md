# NINE FEET DOWNWARD — Tổng hợp quyết định thiết kế (chuẩn bị cho GDD v1.1)

---

## 1. Tóm tắt thay đổi

| # | Chủ đề | Quyết định | Trạng thái | Mục GDD bị ảnh hưởng |
| :-- | :-- | :-- | :-- | :-- |
| D-01 | Tốc độ rơi | Có tốc độ rơi tối đa. Ngưỡng tiếp đất nguy hiểm **thấp hơn** tốc độ rơi tối đa. | Đã chốt | 3.7 |
| D-02 | Tiếp đất vượt ngưỡng | Làm công tắc trong code để thử cả "mất máu" và "chết ngay". | Thử trong prototype | Core decisions, 2.1, 3.7 |
| D-03 | Hãm rơi | Bắn xuống tạo lực đẩy ngược lên (recoil), có thể bay lên một chút. Lực đẩy khác nhau tùy vũ khí. | Đã chốt | 3.3, 3.7, 3.9, 15.1 |
| D-04 | Giới hạn bắn | Vũ khí dùng ammo. Ammo nạp đầy khi đáp đất hoặc khi dẫm quái. | Đã chốt | 3.3 (mục mới), 8.1 |
| D-05 | Phím bắn | **J** | Đã chốt | 8.3, 15.1 |
| D-06 | Stomp | Dẫm lên quái thì quái chết. Không mất máu nếu tốc độ dưới ngưỡng an toàn. Nếu đang rơi quá nhanh thì vẫn tính sát thương tiếp đất như bình thường. Dẫm quái nạp lại ammo. | Đã chốt | 3.4 |
| D-07 | Nguồn gem | Gem rơi ra từ **cả quái lẫn đồ vật phá được**. Gem rơi ra thành vật phẩm và người chơi phải tự nhặt. | Đã chốt | 3.5, 3.8 |
| D-08 | Tiền mua hàng | Gem là tiền dùng để mua vật phẩm ở shop **trong run**. | Đã chốt | 3.1, 3.8, 15.1 |
| D-09 | Gem High | Gem High là **Frenzy mode**, dùng để giữ nhịp chiến đấu. Trong Frenzy, người chơi di chuyển ngang nhanh hơn và được nhiều điểm hơn khi diệt quái. Chi tiết sẽ bổ sung sau. | Đã chốt hướng | 3.1, 3.8, 15.1 |
| D-10 | Dựng màn | Ghép ngẫu nhiên các **chunk thiết kế tay** (cách B). | Đã chốt | 3.10, 4.5, 4.7 |
| D-11 | Scope | Giữ nguyên như GDD v1.0. | Đã chốt | 12 |
| D-12 | Phạm vi prototype | Định nghĩa rõ Mechanics Prototype (xem mục 4). | Đã chốt | 12.4 |

---

## 2. Chi tiết từng thay đổi

### D-01 + D-02 — Tốc độ rơi và tiếp đất (GDD 3.7)

**Trước (v1.0):** tốc độ rơi tối đa là "eventual maximum-speed rule", chưa xác định. Có 3 mức tiếp đất (an toàn / mất máu / chết).

**Sau:**

- Trọng lực làm tăng vận tốc rơi cho tới khi chạm **tốc độ rơi tối đa**.
- Ngưỡng tiếp đất nguy hiểm thấp hơn tốc độ rơi tối đa. Hệ quả là cứ rơi tự do đủ lâu thì chắc chắn vượt ngưỡng, nên người chơi buộc phải chủ động hãm tốc (D-03).
- Khi tiếp đất vượt ngưỡng, kết quả là **mất máu** hoặc **chết ngay**. Prototype sẽ có công tắc để thử cả hai rồi mới chốt.

**Lưu ý:** bảng *Core decisions* (dòng "Failure") và mục 2.1 đang ghi tiếp đất ở tốc độ tới hạn là chết ngay. Nội dung này sẽ được cập nhật sau khi chốt D-02.

### D-03 — Bắn xuống để hãm rơi (GDD 3.3, 3.7, 3.9)

**Trước (v1.0):** câu hỏi "Can the player actively brake...?" (15.1) chưa có câu trả lời.

**Sau:**

- Mỗi phát bắn xuống tạo một lực đẩy ngược lên.
  - Khi đang rơi nhanh: lực đẩy làm giảm vận tốc rơi.
  - Khi gần như đứng yên trên không: lực đẩy giúp nhân vật bay lên một chút.
- Có **trần vận tốc đi lên** để người chơi không leo ngược màn chơi bằng cách bắn liên tục.
- **Lực đẩy là một chỉ số của vũ khí**, giống như damage và fire rate. Ví dụ: súng bắn chùm hãm mạnh nhưng bắn chậm, súng liên thanh hãm yếu nhưng đều tay. Vì vậy chọn vũ khí ảnh hưởng tới cả chiến đấu lẫn di chuyển, hỗ trợ giả thuyết H-04.
- Bổ sung vào danh sách chỉ số vũ khí ở 3.3: *recoil / lực hãm*.

**Ghi chú về bản sắc (15.2):** bắn để giảm tốc rơi là cơ chế đặc trưng của game tham chiếu (Downwell). Bản sắc riêng của Nine Feet Downward nằm ở: ngưỡng tiếp đất nguy hiểm, lực hãm khác nhau theo vũ khí, Frenzy mode, và cơ chế nạp ammo bằng dẫm quái.

### D-04 — Ammo (mục mới trong GDD 3.3)

- Vũ khí có số ammo giới hạn.
- Ammo **nạp đầy** khi:
  - đáp xuống một bề mặt đứng được, hoặc
  - dẫm lên quái.
- Hết ammo thì không bắn được, đồng nghĩa với không hãm được tốc độ.
- HUD (8.1) cần hiển thị ammo.

**Hệ quả thiết kế:** người chơi sẽ có xu hướng đáp đất thường xuyên để nạp đạn, và mỗi lần đáp đất là một quyết định: phải hãm tốc trước khi chạm đất.

### D-05 — Phím bắn (GDD 8.3)

| Action | Input |
| :-- | :-- |
| Fire weapon | **J** |

Còn mở: giữ phím thì bắn liên tục, hay mỗi lần nhấn một phát (xem mục 3).

### D-06 — Stomp (GDD 3.4)

**Trước (v1.0):** "How stomping affects falling speed, bounce and critical landings is to be determined."

**Sau:**

- Dẫm lên quái có thể dẫm được thì quái chết.
- Tốc độ dưới ngưỡng an toàn thì **không mất máu**.
- Tốc độ vượt ngưỡng thì áp dụng luật tiếp đất như bình thường (D-02).
- Dẫm quái **nạp đầy ammo**.
- *Đề xuất, thử trong prototype:* sau khi dẫm, nhân vật nảy lên một chút để có thời gian dùng lượng ammo vừa nạp. Như vậy chuỗi dẫm, nảy, bắn, dẫm tiếp trở thành một combo trên không.
- Quái có gai và hazard vẫn không dẫm được (giữ như v1.0).

### D-07 + D-08 — Gem và tiền (GDD 3.1, 3.5, 3.8)

**Trước (v1.0):** gem và "run currency" là hai hệ thống tách riêng, quan hệ giữa chúng chưa xác định.

**Sau:**

- Gem rơi ra từ quái bị diệt và từ đồ vật phá được, dưới dạng vật phẩm, và người chơi phải **nhặt**.
- Gem là **tiền mua vật phẩm trong shop** trong lúc chơi.
- Bỏ khái niệm "run currency" riêng trong bảng thuật ngữ 3.1, hoặc định nghĩa lại "run currency = gem".

**Còn mở:** khi chết, gem có được cộng vào tổng mở khóa không (xem mục 3).

### D-09 — Gem High = Frenzy mode (GDD 3.1, 3.8)

**Trước (v1.0):** "Its exact gameplay effect and activation rules are to be finalized."

**Sau (đã chốt hướng):**

- Gem High meter đầy thì vào **Frenzy mode**.
- Mục đích: giữ nhịp chiến đấu, thưởng cho lối chơi liên tục.
- Hiệu ứng trong Frenzy:
  - di chuyển ngang nhanh hơn;
  - được nhiều điểm hơn khi diệt quái;
  - các hiệu ứng khác sẽ bổ sung sau.
- Cách kích hoạt và cách kết thúc Frenzy sẽ quyết sau.

**Lưu ý:** Frenzy có nhắc tới "điểm", trong khi GDD v1.0 chưa có hệ thống điểm (xem mục 3).

### D-10 — Dựng màn bằng chunk (GDD 3.10, 4.5, 4.7)

**Trước (v1.0):** vừa có "randomized placement" vừa có "prioritizes campaign over procedural generation", chưa rõ cách dựng màn.

**Sau:**

- Mỗi biome gồm nhiều **chunk** do người thiết kế dựng tay.
- Mỗi run chọn ngẫu nhiên một số chunk của biome rồi ghép nối tiếp nhau.
- Quy chuẩn chunk (đề xuất):
  - cùng chiều rộng (bằng playfield);
  - cao khoảng 1–2 màn hình;
  - lối vào ở mép trên và lối ra ở mép dưới đặt theo vị trí quy ước, để chunk nào cũng nối được với chunk nào.
- Loại chunk:
  - **chunk thường**: đề xuất khoảng 8–12 chunk mỗi biome;
  - **chunk đặc biệt**: shop, mỏ gem lớn, weapon module;
  - **chunk cố định**: tutorial đầu game, chunk chuyển biome, arena boss.
- Mỗi chunk phải được kiểm tra để đảm bảo không có sát thương bắt buộc và không có cú rơi bất khả thi (giữ đúng yêu cầu ở 3.10).
- Thứ tự biome, mục tiêu, critical path và boss vẫn cố định (giữ như v1.0).

### D-11 — Scope (GDD 12)

Giữ nguyên toàn bộ scope của v1.0: 4 biome, roster enemy đầy đủ, boss 3 phase, màn escape.

Khuyến nghị (chưa chốt): làm theo thứ tự ưu tiên. Hoàn thành enemy cốt lõi và biome 1–2 trước, sau đó mới làm phần còn lại, để luôn có một bản hoàn chỉnh nếu bị trễ.

---

## 3. Các mục còn quyết sau

| # | Câu hỏi | Ghi chú |
| :-- | :-- | :-- |
| Q-01 | Tiếp đất vượt ngưỡng: mất máu hay chết ngay? Có cần mức thứ ba không? | Chốt sau khi thử công tắc trong prototype (D-02) |
| Q-02 | Có hệ thống điểm không? Điểm dùng để làm gì? | Frenzy có nhắc tới điểm (D-09) |
| Q-03 | Khi chết, gem có được cộng vào tổng mở khóa không? Mở khóa được gì? | Bảng *Core decisions* (dòng "Run currency / meta rewards") hiện đang ghi là **có** |
| Q-04 | Base resolution và bố cục playfield (full màn hình hay cột dọc ở giữa) | Ảnh hưởng tới camera, kích thước sprite và thời gian phản ứng |
| Q-05 | Giữ J thì bắn liên tục, hay mỗi lần nhấn một phát? | Thử trong prototype |
| Q-06 | Số ammo, lực hãm và trần vận tốc đi lên | Chỉnh trong prototype |
| Q-07 | Frenzy kích hoạt thế nào (tự động hay bấm nút) và kết thúc khi nào (hết giờ, trúng đòn, đáp đất)? | |
| Q-08 | Có nảy lên sau khi dẫm quái không? Nảy cao bao nhiêu? | Thử trong prototype |

---

## 4. Phạm vi Mechanics Prototype (bổ sung vào GDD 12.4)

**Câu hỏi cần trả lời:** vòng lặp "rơi, bắn xuống để diệt quái và hãm tốc, canh để không đáp đất quá nhanh" có vui không? (giả thuyết H-01, H-02)

**Có trong prototype:**

- Nhân vật placeholder: di chuyển trái phải, nhảy, trọng lực, tốc độ rơi tối đa.
- Bắn xuống bằng phím J, có recoil đẩy lên, ammo nạp lại khi đáp đất hoặc dẫm quái.
- Phán định tiếp đất theo ngưỡng, có công tắc giữa "mất máu" và "chết ngay".
- Báo hiệu tốc độ nguy hiểm, ví dụ nhân vật đổi màu hoặc hiện số tốc độ.
- Máu. Máu về 0 thì chết.
- Một loại quái: đi qua lại, bắn hoặc dẫm đều chết.
- Một màn grey-box dựng tay, có khoảng rơi ngắn, khoảng rơi dài, platform và quái.
- Camera bám theo xuống dưới, có look-ahead.
- Nhấn R để chơi lại từ đầu.

**Chưa có trong prototype:** gem, đồ vật phá được, shop, Frenzy, điểm, unlock, nhiều vũ khí, nhiều loại quái, hệ thống ghép chunk, art, âm thanh, menu.

**Giá trị tạm** (khai báo bằng `@export` để chỉnh trong Inspector):

| Thông số | Giá trị tạm |
| :-- | :-- |
| Ammo | 8 phát |
| Lực đẩy mỗi phát | khoảng 1/3 tốc độ rơi tối đa |
| Trần vận tốc đi lên khi bắn | thấp, đủ để lơ lửng hoặc nhích lên nhẹ |
| Lực nảy sau khi dẫm | khoảng 1/2 lực nhảy |
| Resolution tạm | 640×360, tile 16×16 |

**Điều kiện hoàn thành:** cho 3–5 người chưa từng chơi thử, rồi quan sát xem họ có:

- tự hiểu được rằng chỉ bắn xuống được;
- hiểu vì sao mình chết khi đáp đất;
- chủ động bắn để hãm tốc;
- muốn chơi lại.

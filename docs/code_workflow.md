# Quy trình và quy ước code (First Playable)

Cập nhật: 09-12-2026 (mục 1.2: ba mức nhánh và PR; mục 4.5: bỏ sở hữu file). Áp dụng cho mọi người viết code (Lead, Systems Programmer, Level Designer). Danh sách task (FP-xx) và quy tắc sửa file xem ở `production_plan.md` (mục 3.7). Kiến trúc xem ở `technical_design.md` (TDD).

Tài liệu này không lặp lại phần cài đặt và chạy test trong `README.md`. Nó chỉ ghi **cách làm một task** và **những quy tắc mà review sẽ kiểm tra**.

---

## 1. Flow của một task

```
Đọc task ─► Tạo nhánh ─► Viết test (fail) ─► Viết code ─► Chạy test + chơi thử ─► PR ─► Review ─► Merge
```

### 1.1. Đọc task

- Đọc task FP-xx trong `production_plan.md` và các mục GDD/TDD mà task dẫn tới.
- **Quyết định thiết kế trong mảng của mình thì tự chốt** (từ 16-12-2026, `production_plan.md` 4.2): ghi vào GDD và decision log trong cùng PR. Thông số cũng tự chốt, để trong `.tres` hoặc `@export`. Việc chạm tới mảng khác thì thỏa thuận với chủ mảng đó trước.
- **Hợp đồng kỹ thuật thì hỏi Lead trước khi code**, không tự đoán: thêm signal vào `Events`, input action, physics layer, autoload, sửa `project.godot` hay quy chuẩn chunk. Hai tài liệu mâu thuẫn nhau cũng hỏi Lead.
- Task phải sửa một `.tscn` thì báo nhóm trước, để không có hai người cùng sửa một scene (`production_plan.md` mục 5).

### 1.2. Tạo nhánh

```bash
git switch main
git pull
git switch -c feature/fp-10-gem
```

Cần nhánh và PR hay không tùy theo loại thay đổi (chốt 07-12-2026):

| Mức | Loại thay đổi | Cách làm |
| :-- | :-- | :-- |
| **A** | **Chỉ sửa tài liệu** (`docs/`, `README.md`, `CLAUDE.md`), không đụng `.gd`, `.tscn`, `.tres`, `.cfg` hay `project.godot` | Lead commit thẳng vào `main`. Người khác gom vào PR kế tiếp của mình, hoặc nhắn Lead sửa |
| **B** | **Việc nhỏ ngoài task FP**: sửa lỗi nhỏ, dọn file thừa, đổi thông số, sửa comment trong code. Không đổi hợp đồng giữa các role (signal, tên node, group, container, trường Resource, quy chuẩn chunk), không thêm signal, input action, physics layer hay autoload | Gom nhiều việc vào **một** nhánh `chore/<chủ-đề>` và **một** PR, mỗi việc một commit. Vẫn chạy toàn bộ test và theo checklist mục 6 |
| **C** | **Task FP-xx**, hoặc bất kỳ thay đổi nào chạm hợp đồng giữa các role | Mỗi task một nhánh, mỗi nhánh một PR |

- Không chắc thuộc mức nào thì chọn mức cao hơn.
- Tên nhánh mức C theo dạng `<loại>/fp-<số>-<mô-tả-ngắn>`. Loại dùng `feature/` cho tính năng mới và `fix/` cho sửa lỗi. Nhánh mức B dùng `chore/<chủ-đề>`, ví dụ `chore/post-merge-cleanup`.
- Ngoài mức A, **không commit thẳng vào `main`.**
- Task lớn (quá khoảng 3 ngày làm) thì tách thành nhiều PR nhỏ. Mỗi PR vẫn phải để `main` chạy được.

### 1.3. Viết test trước

- Phần **logic** viết test trước, chạy và thấy test fail, sau đó mới viết code. Logic gồm luật chơi, số liệu, signal, va chạm, đếm gem, lưu file.
- Phần **cảm giác và hình ảnh** không cần test tự động mà kiểm tra bằng cách chơi thử. Ví dụ: hiệu ứng, độ mượt camera, layout của HUD.
- Cách viết test xem mục 5.

### 1.4. Viết code

Làm theo các quy ước ở mục 3 và 4. Commit nhỏ, mỗi commit làm một việc (mục 2.1).

Thứ tự **giữa các task** do chủ mảng tự sắp theo backlog ở `production_plan.md` mục 4.3. Thứ tự **bên trong một tính năng** nên đi từ trong ra ngoài như sau:

| # | Bước | Ví dụ với FP-10 (gem) | Commit |
| :-- | :-- | :-- | :-- |
| 1 | **Resource thông số**: class `Resource` và file `.tres` với giá trị tạm | `GemTuning` (tốc độ văng, bán kính hút), `resources/pickups/gem_tuning.tres` | Có thể gộp với bước 2 |
| 2 | **Logic thuần và test**: phần tính toán viết thành `static func` hoặc component, test trước | Tính vận tốc hút theo khoảng cách | `feat(pickup): ...` |
| 3 | **Scene**: node, collision shape, layer và mask theo TDD 5.3, placeholder dễ nhìn | `scenes/pickups/gem.tscn`, layer `pickup`, mask `player` và `world` | |
| 4 | **Hợp đồng với bên ngoài**: signal phát ra, hàm public, signal trong `Events` | Phát `Events.gem_collected` khi nhặt | |
| 5 | **Test tích hợp**: dựng scene nhỏ trong test, kiểm tra tương tác thật | Player chạm gem → signal phát đúng một lần | `test(pickup): ...` |
| 6 | **Nối vào game**: gắn vào `game.tscn` hoặc `test_level.tscn` | Đặt vài gem trong `test_level.tscn` | |
| 7 | **Chơi thử và chỉnh thông số**: chỉ sửa `.tres`, không sửa code | Chỉnh bán kính hút cho dễ nhặt | `tune(pickup): ...` |
| 8 | **Tài liệu**: TDD hoặc `prototype_parameters.md` (mục 7) | Thêm Gem vào TDD | `docs: ...` |

Lý do đi theo thứ tự này: bước 1–5 chạy được và test được mà không cần màn chơi, nên không phải chờ ai. Bước 6 mới phụ thuộc vào scene khác.

### 1.5. Kiểm tra trước khi mở PR

```bash
godot --headless --path . --import          # sau khi thêm class_name mới
godot --headless --path . res://tests/run_tests.tscn
```

- Toàn bộ test phải qua, không chỉ test của mình.
- Chơi thử phần vừa làm trong `test_level.tscn`, hoặc `game.tscn` khi đã có.
- Mở editor và kiểm tra không có warning mới, nhất là warning thiếu kiểu (untyped).

### 1.6. Mở PR và review

- Mở PR vào `main`. Tiêu đề dạng `FP-10: Gem nhặt được và hút về player`. PR mức B không có FP-xx: tiêu đề nêu chủ đề, mô tả liệt kê từng việc.
- Mô tả PR theo mẫu ở mục 2.2.
- Lead review (FP-08) theo checklist ở mục 6. PR do chính Lead viết thì nhờ Systems Programmer review.
- Sửa theo góp ý trên cùng nhánh, không mở PR mới.
- **Chỉ Lead merge PR.** Người viết PR không tự merge, kể cả khi đã được approve.
- Merge xong thì xóa nhánh và cập nhật trạng thái task trong `production_plan.md` nếu cần.

---

## 2. Commit và PR

### 2.1. Commit message

Dùng dạng `loại(phạm vi): mô tả`, viết bằng tiếng Anh, ở thì hiện tại, giống lịch sử commit hiện có.

| Loại | Dùng khi | Ví dụ |
| :-- | :-- | :-- |
| `feat` | Thêm tính năng | `feat(pickup): gem is drawn to the player when close` |
| `fix` | Sửa lỗi | `fix(enemy): stomp kills go through HealthComponent` |
| `tune` | Chỉ đổi thông số sau playtest | `tune(player): dry brake cooldown 0.35 s` |
| `test` | Chỉ thêm hoặc sửa test | `test(gem): cover magnet radius` |
| `refactor` | Đổi cấu trúc, hành vi không đổi | `refactor(weapon): spawn bullets into Projectiles` |
| `docs` | Chỉ sửa tài liệu | `docs(tdd): GemDropper contract` |
| `chore` | Dọn dẹp không đổi hành vi, không thuộc loại nào ở trên | `chore: remove unused prototype assets` |
| `style` | Chỉ đổi hình placeholder, màu, format | `style(level): lighter platform colour` |

Phạm vi là tên hệ thống: `player`, `enemy`, `weapon`, `pickup`, `breakable`, `ui`, `level`, `camera`, `save`, `game`.

Thân commit, nếu có, giải thích **vì sao** thay đổi, không kể lại diff.

Stage **từng file một** (`git add <file>`), không dùng `git add -A` hay `git add .`. Như vậy file cục bộ (cài đặt editor riêng, file tạm) không lọt vào commit. Xem lại `git status` trước khi commit.

### 2.2. Mẫu mô tả PR

```markdown
## Task
FP-10. Gem (scenes/pickups/gem.tscn)

## Làm gì
- ...

## Cách kiểm tra
- Test mới: tests/unit/test_gem.gd
- Chơi thử: mở test_level.tscn, bắn quái, gem rơi ra và hút về player

## Ảnh / GIF
(bắt buộc nếu có thay đổi nhìn thấy được)

## Ghi chú
Quyết định mới, thông số tạm, việc để lại cho task sau
```

---

## 3. Quy ước GDScript

### 3.1. Định dạng

- Thụt lề bằng **tab**.
- **Luôn khai báo kiểu**: `var speed: float = 40.0`, `func try_fire(vy: float) -> bool:`. Vòng lặp cũng ghi kiểu: `for body: Node2D in bodies:`.
- Script dùng ở nơi khác thì có `class_name`.

### 3.2. Đặt tên

| Thứ | Quy ước | Ví dụ |
| :-- | :-- | :-- |
| File, thư mục | `snake_case` | `gem_dropper.gd`, `scenes/pickups/` |
| `class_name` | `PascalCase` | `GemDropper` |
| Tên node trong scene | `PascalCase` | `Health`, `StompBox` |
| Biến, hàm | `snake_case` | `max_ammo`, `try_stomp()` |
| Biến, hàm nội bộ | Có `_` ở đầu | `_cooldown`, `_patrol()` |
| Hằng số | `UPPER_SNAKE_CASE` | `HURT_BLINK_HZ` |
| Signal | Thì quá khứ, mô tả việc đã xảy ra | `died`, `shot_fired`, `gem_collected` |
| Hàm thử làm một việc rồi trả về `bool` | `try_...` | `try_fire()`, `try_stomp()` |

Bên ngoài chỉ gọi những hàm và biến không có `_` ở đầu.

### 3.3. Thứ tự trong một file

`class_name` → `extends` → comment `##` của lớp → `signal` → `const` → `@export` → biến public → biến `_` → `@onready` → `_ready` / `_process` / `_physics_process` → hàm public → `static func` → hàm `_` → hàm `_on_...` nhận signal.

### 3.4. Comment

- Đầu mỗi script có comment `##` ghi: script này là gì, ai gọi nó, và nó **không** làm gì nếu điều đó dễ bị hiểu nhầm.
- Hàm public có comment `##` một hai dòng.
- Comment giải thích **vì sao**, không giải thích code làm gì. Luật lấy từ GDD thì ghi ID quyết định thay vì chép lại luật: `## Landing is always safe (D-13).`
- Thông số `@export` có comment ghi đơn vị: `## Upward speed after a stomp, px/s.`
- Comment trong code viết bằng tiếng Anh.

### 3.5. Callback vật lý và hình ảnh

- Di chuyển và va chạm đặt trong `_physics_process`. Hình ảnh và UI đặt trong `_process`.
- Cần đếm theo frame vật lý thì dùng `Engine.get_physics_frames()`.

---

## 4. Quy ước kiến trúc

Các quy tắc dưới đây có lý do đầy đủ ở TDD mục 3–9. Review sẽ kiểm tra từng điều.

### 4.1. Giao tiếp giữa các node

- **Call down, signal up.** Node cha gọi hàm của node con. Node con báo lên bằng signal. Không dùng `get_node("../..")`, không tìm node ngang hàng.
- Node cần tham chiếu tới node khác cùng cấp (ví dụ camera cần player) thì nhận qua `@export`, để scene cha gán vào.
- **`Events` chỉ dành cho sự kiện toàn game**, khi hai hệ thống không biết nhau. Ví dụ: `gem_collected`, `run_ended`. Signal chỉ dùng trong một scene thì để trong scene đó. Thêm signal vào `Events` phải được Lead đồng ý (FP-03).
- Mỗi signal toàn cục chỉ có **một nơi phát**. Ví dụ `run_ended` chỉ do `game.gd` phát (FP-04a).

### 4.2. Dữ liệu và trạng thái

- **Thông số chỉnh được đặt trong Resource** (`resources/**/*.tres`) hoặc `@export`, không viết cứng trong code. Một số dùng chung cho nhiều thứ thì đặt trong Resource dùng chung, như `StompRules`.
- **`RunState`** giữ dữ liệu của run hiện tại và bị xóa khi run mới bắt đầu. **`SaveData`** giữ dữ liệu lâu dài và không bao giờ bị xóa. Không để dữ liệu của bên này nằm ở bên kia.
- Một giá trị chỉ có **một node được ghi**. Ví dụ chỉ `player.gd` ghi `velocity` của player, các node khác phải gọi `apply_recoil()`, `bounce()`, `take_damage()`. Khi thêm hệ thống mới, ghi rõ trong comment ai được ghi giá trị nào.

### 4.3. Combat và va chạm

- **Quái và đồ vật phá được ghép từ component** (`HealthComponent`, `Hitbox`, `Hurtbox`, `StompBox`, `SpikeTop`, `GemDropper`), không kế thừa nhiều tầng. Component mới đặt trong `scripts/components/`, có `class_name`, và dùng được trong mọi scene.
- **Mọi cái chết đi qua `HealthComponent`**: trúng đạn dùng `take_damage()`, bị stomp hoặc giết ngay dùng `kill()`. Như vậy `died` luôn được phát và `GemDropper` cùng các hiệu ứng luôn chạy. Không gọi `queue_free()` trực tiếp để giết.
- Hợp đồng nhận sát thương:
  - Đạn của player gọi `take_hit(damage)` trên `Hurtbox` hoặc body mà nó chạm vào.
  - `Hitbox` gọi `take_damage(amount)` trên body mà nó chạm vào. Hiện chỉ player có hàm này.
- Đặt layer và mask **đúng theo bảng ở TDD 5.3**. Cần layer mới thì hỏi Lead (`project.godot`).

### 4.4. Sinh node lúc đang chơi

- Đạn, gem và hiệu ứng sinh ra phải gắn vào container tương ứng trong `game.tscn` (`World/Projectiles`, `World/Pickups`; `World/Enemies` chỉ có group từ Phase 2, xem TDD 4.1), **không** gắn vào `get_tree().current_scene` hay vào chính node sinh ra nó. Cách lấy container: **tìm qua group** (`get_tree().get_first_node_in_group(Groups.PICKUPS)`), tên group lấy từ `Groups`, không gõ chuỗi. Không tìm thấy thì `push_error()` và không sinh gì. Chi tiết ở TDD 4.1.
- Chưa làm pooling, chỉ làm khi profiler cho thấy bị lag (TDD 10).

### 4.5. Scene và file

- **Mỗi lúc chỉ một người sửa một `.tscn`**, báo nhóm trước khi sửa (production plan 3.7). Merge conflict trong `.tscn` rất khó gỡ. Các file khác ai sửa cũng được, miễn qua PR và test pass.
- Scene nhỏ, chia theo chức năng. Mỗi scene phải tự chạy được, ví dụ bấm F6 mở riêng `gem.tscn` vẫn không lỗi.
- Sửa `project.godot` (input action, layer, autoload, cài đặt hiển thị) chỉ qua Lead.
- Commit file `.uid` cùng với script hoặc scene của nó. Không commit thư mục `.godot/`.
- Không build trước những thứ task chưa cần (TDD 3.5). Ví dụ: chưa cần ghép chunk ngẫu nhiên, chưa cần `UpgradeData`.

---

## 5. Test

- File test đặt ở `tests/unit/test_<script>.gd`, `extends TestCase`. Mỗi hàm có tên bắt đầu bằng `test_`.
- Mỗi test chạy trên một node mới đã nằm trong scene tree, nên được phép `await get_tree().physics_frame`.
- Dùng `check(điều_kiện, "mô tả")` và `check_eq(thực_tế, mong_đợi, "mô tả")`. Mô tả ghi **hành vi mong đợi** để khi fail đọc là hiểu ngay.
- Tên test mô tả hành vi: `test_stomp_kill_goes_through_health`, không đặt kiểu `test_1`.
- Mỗi lỗi được sửa phải có một test tái hiện lỗi đó, và test phải fail trước khi sửa.
- Logic tính toán thuần, không cần scene, nên viết thành `static func` để test trực tiếp. Ví dụ `Player.recoil_velocity()`, `ChunkStack.stack_offsets()`.
- Test cần vật lý thì dựng scene nhỏ nhất có thể trong test: một nền, player, quái. Không load cả màn chơi.
- Runner tự đánh fail khi engine báo lỗi trong lúc test chạy, nên **script error cũng làm test fail**.
- Test có bắn đạn hoặc sinh gem thì gọi `add_container(Groups.PROJECTILES)` (hoặc `Groups.PICKUPS`) trước khi sinh, để có container giống `game.tscn` (TDD 4.1).
- Test đường báo lỗi (ví dụ thiếu container thì `push_error()`) thì gọi `expect_error("một phần nội dung lỗi")` trước. Runner bỏ qua đúng lỗi đó, và đánh fail nếu lỗi không xảy ra.
- **Hợp đồng giữa các vai trò phải có test.** Khi làm thứ mà vai trò khác dựa vào (signal, tên node, group, container, field của Resource, quy chuẩn chunk), thêm một test sẽ fail nếu hợp đồng bị phá. Ví dụ: `test_chunk_standard.gd`, `test_game.gd`, `test_level_containers.gd`.
- **Không sửa test hợp đồng của vai trò khác để code của mình pass.** Test đó fail nghĩa là code của mình đang phá hợp đồng: sửa code, hoặc hỏi Lead.

---

## 6. Checklist review (FP-08)

Người review đi qua danh sách này. Người viết PR nên tự kiểm tra trước.

- [ ] PR mức C làm đúng **một** task, tiêu đề có FP-xx. PR mức B chỉ gồm việc nhỏ đúng định nghĩa ở mục 1.2, mỗi việc một commit (mục 1.2).
- [ ] Toàn bộ test qua. Có test mới cho logic mới, và có test tái hiện lỗi nếu là PR sửa lỗi.
- [ ] Không có warning mới, mọi khai báo đều có kiểu.
- [ ] Không sửa cùng lúc một `.tscn` với người khác (đã báo nhóm trước khi sửa scene).
- [ ] Không có số viết cứng mà lẽ ra nên đặt trong Resource hoặc `@export`.
- [ ] Không có `get_node("../..")`, không gắn node vào `current_scene`, không giết bằng `queue_free()` mà bỏ qua `HealthComponent`.
- [ ] Layer và mask đúng theo TDD 5.3.
- [ ] Signal mới trong `Events` đã được Lead đồng ý, và chỉ có một nơi phát.
- [ ] Có comment `##` cho script và hàm public, có ghi ID GDD nếu là luật chơi.
- [ ] Tài liệu đã cập nhật nếu cần (mục 7).
- [ ] Có ảnh hoặc GIF nếu có thay đổi nhìn thấy được.

---

## 7. Khi nào phải cập nhật tài liệu

Cập nhật trong **cùng PR** với code.

| Thay đổi | Sửa ở đâu |
| :-- | :-- |
| Đổi thông số sau playtest | `prototype_parameters.md` (giá trị và nhật ký tuning) |
| Đổi thông số làm lệch một số trong metrics sheet | `level_metrics.md` |
| Đổi quy chuẩn chunk (chỉ Lead) | `level_metrics.md` mục 6, `level_chunk.gd`, `test_chunk_standard.gd`, TDD 7 |
| Đổi hoặc thêm luật chơi | GDD, thêm hoặc sửa quyết định D-xx (Lead) |
| Thêm component, signal toàn cục, hợp đồng giữa các hệ thống, cây scene | TDD |
| Xong task, phát sinh task mới hoặc phụ thuộc mới | `production_plan.md` |
| Đổi cài đặt dự án, cách chạy test | `README.md` và TDD mục 2 |

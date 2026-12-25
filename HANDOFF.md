# Hordefall Protocol · Bàn giao

Cập nhật 26/12/2026. Dự án dùng **Godot 4.7.2, GDScript, GL Compatibility**. Thư mục mở trong Godot là `game/`. Tên RotGun trong tài liệu cũ và mã gói Android `com.rotgun.survival` vẫn là dự án này.

## Game hiện giờ

- **Một lượt chơi:** chọn lớp và một trong ba mức khó, qua bốn khu, mỗi khu lục đồ, giữ trạm, hạ Alpha, rồi lên trực thăng để gắn đồ, mua, chọn thẻ và chọn khu tiếp. Thắng ở khu 4 thì về nhà hoặc ở lại Vô tận.
- **Trụ cột là kết hợp súng:** súng × hệ × dạng. Xử lý chung ở [combo.gd](game/combo.gd), đồ và ba lô ở [bag.gd](game/bag.gd), màn hình ở [post_bag.gd](game/post_bag.gd), nội tại 16 lớp ở [calling.gd](game/calling.gd). `game.bag.on` đúng trong lượt chơi bình thường. Nhánh code khi nó sai chỉ phục vụ chế độ cũ, trường bắn và lượt đã lưu cũ.
- **Đã bỏ, không khôi phục:** level, cây kỹ năng, vật phẩm cộng dồn, dụng cụ, người bán, lệnh cho đội, nhiều loại tiền, giới hạn đạn, vòng tròn mục tiêu. Danh sách đầy đủ ở [prompt 06](docs/master_prompt_06.md) và [Plan-gameplay.md](docs/Plan-gameplay.md). Hai tệp này thắng prompt 01–05.
- **Bản đồ:** 33 khu. Các vùng rộng nằm trong `PLANS` của [area.gd](game/area.gd), mỗi vùng một tệp `area_*.gd`. Khu chưa có trong danh sách vẫn là con đường thẳng.
- **Còn thiếu gì:** xem đầu [docs/Prompt-status.md](docs/Prompt-status.md). Hình ảnh xem [docs/Visual-backlog.md](docs/Visual-backlog.md). Ghi chép từng mảng ở `docs/progress/`.

**Trạng thái thư mục:** làm việc trên nhánh `gun-combos`, đã đẩy lên GitHub. Commit `726f2f0` đã qua hơn 40 bài hoặc phần bài kiểm tra. Commit chốt ngày 26/12 (cảnh lớn, Dawn Field lớn, tải nhanh hơn) chỉ chạy một phần vì chủ dự án yêu cầu dừng chạy thử. Việc còn nợ nằm trong [Release-plan.md](docs/Release-plan.md) và [balance.md](docs/progress/balance.md).

## Bắt đầu nhận việc

1. Đọc [AGENTS.md](AGENTS.md), rồi [prompt 06](docs/master_prompt_06.md) và [Plan-gameplay.md](docs/Plan-gameplay.md). Tên tệp prompt 01–06 tương ứng với số 01, 05, 06, 08, 09, 10 bên trong tài liệu.
2. Chạy `git status -sb`. Nhiều agent dùng chung thư mục này. Ghi rõ phạm vi tệp sẽ sửa, đọc lại dòng ngay trước khi sửa. Tránh đổi nhánh, stash, reset hoặc clean. Khi commit, chỉ stage các tệp thuộc phần việc đã nhận.
3. Cơ chế mới đặt vào tệp riêng, tệp chung chỉ thêm một dòng gọi.

## Art 3D được tạo thế nào

[main.tscn](game/main.tscn) chỉ khai báo node gốc và [main.gd](game/main.gd). Khi chạy, game tạo camera, nhân vật, địa hình và các cụm mesh bằng GDScript. Muốn sửa hình khẩu súng, thân xe hay áo giáp, hãy tìm hàm dựng bộ phận đó trong bảng bên dưới. Mở riêng scene gốc trong editor sẽ không thấy toàn bộ màn chơi.

### Từ hình khối đến mesh

[geometry.gd](game/geometry.gd) là bộ hàm dựng hình dùng chung. Mỗi `Geo.new()` giữ các mảng đỉnh, pháp tuyến và màu. `tri()` tính một pháp tuyến cho cả tam giác, tạo các mặt phẳng rõ nét. Màu đỉnh tối đi một chút theo vị trí, nên bề mặt có biến thiên ổn định. `mesh()` đóng các mảng thành một `ArrayMesh` có một surface. `build(parent, category)` tạo thêm `MeshInstance3D` và gắn vào node cha.

| Hàm | Cách dùng |
| --- | --- |
| `at(p, yaw)` | Đặt lại hệ toạ độ cho các lệnh vẽ tiếp theo. Góc tính bằng radian. Gọi `at()` để về gốc khi thích hợp. Nếu đang vẽ vào mesh của nhà, lưu và trả lại `g.frame` của bên gọi. |
| `box(p, size, col, tilt)` | Hộp bốn cạnh, đặt theo tâm. `size` là kích thước đầy đủ trên X, Y, Z. |
| `solid(p, size, col, top, tilt, sides, offset)` | Mặc định tám cạnh vát góc. `top` là tỉ lệ mặt trên so với đáy. Dùng `offset` để làm lệch mặt trên, tạo vỏ dập hoặc tấm móp. |
| `rod(a, b, r, col, end, sides)` | Nối hai điểm bằng thanh có bán kính `r`. `end` thu hoặc loe đầu cuối. Dùng cho nòng, ống, tay vịn và thanh giằng. |
| `loft(rings, tint, sides)` | Nối các tiết diện theo thứ tự từ dưới lên. Mỗi vòng gồm `[cao độ Y, rộng X, sâu Z, lệch Z, lệch X tuỳ chọn]`. Dùng cho đầu, thân, áo hoặc vỏ cong. |

Mặt đất dùng XZ, chiều cao là Y. Trong `main.gd`, `flat(node)` lấy XZ, `world(p, h)` đổi `Vector2` thành `Vector3`, `surface(p, h)` cộng thêm cao độ địa hình, kể cả hố nổ. Với nhân vật và súng, hướng trước trong hệ cục bộ là **+Z**. Camera chơi là trực giao, thường nhìn từ `(0, 23, 27)` về `(0, 0.85, 0)`, cỡ khoảng 14. Cần đọc được hình dáng từ góc này trước khi thêm chi tiết nhỏ.

### Ví dụ dựng bộ đàm trên bàn

Đây là hàm minh hoạ, chưa gắn vào màn chơi. Truyền vào bộ dựng mesh của mặt bàn và tâm đáy của bộ đàm trong cùng hệ toạ độ. Vỏ, nắp, khe loa, núm và ăng-ten dùng chung một mesh. Khi đưa vào nhà, để hàm dựng nhà gọi `build()` sau cùng.

```gdscript
static func draw_radio(g, p: Vector3):
	var shell = "4b5745"
	var rubber = "252831"
	g.solid(p + Vector3(0, .16, 0), Vector3(.48, .32, .29), shell, .94)
	g.box(p + Vector3(0, .31, 0), Vector3(.45, .035, .28), rubber)
	for i in 3:
		g.box(p + Vector3(-.065, .10 + .049 * i, .144),
			Vector3(.23, .021, .018), rubber)
	g.rod(p + Vector3(.15, .17, .13), p + Vector3(.15, .17, .186),
		.047, "b99862", .91, 8)
	g.rod(p + Vector3(-.16, .32, 0), p + Vector3(-.19, .69, 0),
		.019, rubber, .55, 6)
```

Với đạo cụ độc lập, khai báo `const Geo = preload("res://geometry.gd")`, tạo `var g = Geo.new()`, gọi `draw_radio(g, Vector3.ZERO)`, rồi `var node = g.build(parent, Geo.Paint.MACHINE)`. Khi chạy riêng trên Godot 4.7.2, ví dụ tạo **1 surface, 456 đỉnh**, với đáy nằm ở Y = 0. Đặt vị trí bằng node hoặc `g.at()` một lần. Dịch cả hai sẽ làm lệch hình. Mesh tự tạo chưa có va chạm, tương tác hay trạng thái phá huỷ.

### Cách tách bộ phận

- Gộp chi tiết đứng yên cùng nhau. Tách riêng các phần cần xoay, ẩn, thay trang bị hoặc văng ra. Đặt gốc node tại khớp quay. Tránh tạo một node cho từng con ốc.
- [actor.gd](game/actor.gd) dùng `piece(parent, key, fn)` để tái sử dụng mesh theo `str(kind) + key`. Hàm vẽ chỉ chạy khi cache chưa có khoá. Nếu hình hoặc màu phụ thuộc cấp, lớp hay biến thể, đưa các giá trị đó vào khoá. Trang phục ghép ở [wardrobe.gd](game/wardrobe.gd), từng món vẽ ở [attire.gd](game/attire.gd) và [tailor.gd](game/tailor.gd). Kiểm tra bằng cách đổi qua lại hai trang phục trong cùng phiên.
- [materials.gd](game/art/materials.gd) dùng chung material theo nhóm. Chọn đúng `Geo.Paint.RIFLE`, `UNIFORM`, `VEHICLE`, `STRUCTURE` hoặc nhóm tương ứng. Thay màu riêng qua màu đỉnh. Sửa shader parameter trên material dùng chung sẽ ảnh hưởng mọi mesh cùng nhóm.
- [surface.gdshader](game/art/surface.gdshader) và [paint.gdshaderinc](game/art/paint.gdshaderinc) chiếu hoạ tiết có sẵn theo vị trí và pháp tuyến cục bộ, chọn ô theo nhóm vật liệu và màu. Bộ dựng hình này không yêu cầu trải UV thủ công. `--stock-art` tắt lớp hoạ tiết trên mesh và địa hình để kiểm tra hình khối, màu đỉnh và ánh sáng. Cờ này vẫn giữ các ảnh giao diện.

## Sửa ở đâu

| Phần | Điểm vào và điều cần giữ |
| --- | --- |
| Nhân vật, quần áo | [actor.gd](game/actor.gd) có `create`, `body_mesh`, `skull_mesh`, `equip`, `animate`, `roll_pose`. [wardrobe.gd](game/wardrobe.gd), [attire.gd](game/attire.gd) và [headgear.gd](game/art/headgear.gd) xử lý lớp áo, giáp, mũ, kính. Gắn đúng node để trang bị đi theo người khi chạy, nạp đạn và lăn. |
| Zombie và boss | [feral.gd](game/feral.gd) xử lý tư thế và đòn đánh. [specimens.gd](game/specimens.gd) gắn lõi. [alpha_rig.gd](game/alpha_rig.gd) dựng các phần riêng của boss. Giữ hình báo đòn, vị trí điểm yếu và cách khôi phục sau khi tải. |
| Súng | [arsenal.gd](game/arsenal.gd) và [smith.gd](game/smith.gd) dựng 33 súng, [gun_rig.gd](game/gun_rig.gd) lo phần chuyển động, [gun_dress.gd](game/gun_dress.gd) lo cấp và màu sơn. Đối chiếu `actor.equip()` và `barrel_position()` với [gun_fx.gd](game/gun_fx.gd). `qa/armory_sheet.gd` là công cụ cũ, không còn chạy được. |
| Nhà và đường | [region.gd](game/region.gd) chọn lô. [district.gd](game/district.gd) đặt nhà qua `structure()`, [facades.gd](game/facades.gd) dựng mái, [rooms.gd](game/rooms.gd) dựng nội thất. Mái, tường trên, chân tường và nội thất cùng đăng ký với `wreckage`. Giữ cửa, bảng hiệu, vật phẩm và va chạm cùng phép quay, tỉ lệ của nhà. |
| Xe và trực thăng | [scenery.gd](game/scenery.gd) dựng xe và đạo cụ, [convoy.gd](game/convoy.gd) quản lý xe lái được. Trong [flight.gd](game/flight.gd), đối chiếu `construct`, `break_airframe`, `build_wreck` và `park`. Xác máy bay phải nhất quán khi xem hết, bỏ qua và tải lại. |
| Phá huỷ và cháy nổ | [wreckage.gd](game/wreckage.gd) điều phối phần bị phá, mảnh bay, va chạm và lưu trạng thái. [breach.gdshader](game/breach.gdshader) cắt hình, [terrain.gd](game/terrain.gd) tạo hố. [pyro.gd](game/pyro.gd) phối A + C, [shock.gd](game/shock.gd) xử lý sóng xung kích. Giữ mảnh đã nằm yên đến khi rời khu hoặc đặt lại sân tập. |
| Ánh sáng và HUD | [scenery.gd](game/scenery.gd) có `lighting()`, [ground.gdshader](game/ground.gdshader) vẽ mặt đường. [hud.gd](game/hud.gd), [hud_shapes.gd](game/hud_shapes.gd) và [interface.gd](game/interface.gd) vẽ HUD và vùng bấm. Kiểm tra tiếng Việt, cỡ chữ lớn và bố cục thuận tay trái. |

## Kiểm tra hình ảnh

Sáu PNG gốc nằm trong `references/` trên máy dự án. Git bỏ qua thư mục này và `build/`. Khi clone sang máy khác, có thể đối chiếu trước với [cảnh trực thăng](qa/hordefall-nano-crash.png), [trạm xăng ban đêm](qa/hordefall-nano-night.png), [trang phục](qa/hordefall-dusk-uniforms.png) và [màn hình Android](qa/hordefall-orders-android.png) đã có trên Git.

Giữ cỏ ô liu pha vàng khô, đường xám tím, đất nâu và sơn xe đỏ gạch bạc màu. Ban đêm dùng nền xanh chàm với đèn pin có hướng. Ưu tiên hình khối dễ nhận ra, cạnh vát, khe ghép và vết mòn theo công năng. Dành màu sáng nhất cho cảnh báo, mục tiêu và vật phẩm.

Chạy PowerShell từ thư mục gốc của repo. Thay đường dẫn Godot nếu máy khác dùng vị trí cài khác. Khối lệnh dùng hồ sơ QA riêng và chụp cùng cảnh hai lần với seed 4415.

```powershell
$godot = "$env:LOCALAPPDATA\DreadveinDev\Godot_v4.7.2-stable_win64_console.exe"
$originalAppData = $env:APPDATA
$originalTag = $env:QA_TAG
try {
    $env:APPDATA = (New-Item -ItemType Directory -Force -Path 'qa/profile-exp19-handoff').FullName
    & $godot --headless --path game --import
    if ($LASTEXITCODE -ne 0) { throw 'Godot import failed' }
    foreach ($mode in 'stock', 'painted') {
        $env:QA_TAG = "handoff-$mode-"
        $options = @('--path','game','--resolution','1440x810','--script','../qa/dusk.gd','--quit-after','2400')
        if ($mode -eq 'stock') { $options += @('--','--stock-art') }
        & $godot @options
        if ($LASTEXITCODE -ne 0) { throw "Dusk failed ($mode)" }
    }
} finally {
    $env:APPDATA = $originalAppData
    $env:QA_TAG = $originalTag
}
```

Kiểm tra log có `PASS []` và ảnh mới trong `qa/p19-handoff-*-dusk-*.png`. So sánh các cặp `crash`, `inside`, `0`, `1`, `4`, `5`. Nếu cả hai bản cùng lỗi, xem mesh, hệ toạ độ hoặc ánh sáng trước. Nếu chỉ bản có hoạ tiết lỗi, kiểm tra nhóm vật liệu và phép chiếu của shader.

Để chạy bộ kiểm tra mở rộng, dùng `./qa/check.ps1 -Godot $godot -Extended` trong cùng cửa sổ PowerShell. Script tự tách hồ sơ QA. Với thay đổi phá huỷ, xem riêng kết quả `layout`, `sections`, `destruction` và ảnh trước, trong, sau vụ nổ. Với trang bị, xem `outfits`, `alpha_art`, `paint` và `companions`. Chạy `paint` ở chế độ mặc định. Không quay video khi xuất AAB.

## Khi bàn giao lại

Ghi rõ tệp và model đã đổi, seed, ảnh trước và sau cùng góc máy, bài kiểm tra đạt hoặc lỗi, phần chưa thử và commit. Tách kết quả Windows, Android Emulator và thiết bị thật. Bản Routes ngày 24/12/2026 đã chạy trên Windows và giả lập Android; gameplay kết hợp súng mới chỉ chạy trên Windows. Hiệu năng điện thoại thật, iOS và tích hợp Steamworks vẫn cần kiểm chứng riêng.

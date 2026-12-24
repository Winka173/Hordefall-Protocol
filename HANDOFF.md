# Hordefall Protocol · Bàn giao cho agent phụ

Mốc đối chiếu là [`b0f0e18` trên main](https://github.com/Winka173/Hordefall-Protocol/commit/b0f0e1822ffd3e2cddbad800166d59a985fa71f5), bản thử Routes. Dự án dùng **Godot 4.7.2, GDScript, GL Compatibility**. Thư mục mở trong Godot là `game/`. Tên RotGun trong tài liệu cũ và mã gói Android `com.rotgun.survival` vẫn thuộc dự án này.

**Phạm vi hiện tại là dựng hình 3D, chuyển động và hiệu ứng bằng code.** Tạm dừng tạo ảnh qua Antigravity cho đến khi có lại hạn mức. Các ảnh đã có trong `game/art/` vẫn được game sử dụng. Có thể làm toàn bộ quy trình dưới đây ở máy local.

## Bắt đầu nhận việc

1. Đọc [AGENTS.md](AGENTS.md) để nắm quy tắc mỹ thuật, bố trí và phá huỷ. Xem [tiến độ 5 prompt](docs/Prompt-status.md) và [danh sách 300 mục](RotGun-300.md) trước khi chọn việc. Tên tệp prompt 01–05 tương ứng với số 01, 05, 06, 08, 09 bên trong tài liệu.
2. Chạy `git status -sb` và `git log -1 --oneline`. Ghi rõ phạm vi tệp sẽ sửa để hai agent tránh đụng nhau. Nếu dùng chung thư mục làm việc, tránh đổi nhánh giữa lúc agent kia đang sửa. Khi commit, chỉ stage các tệp thuộc phần việc đã nhận.
3. **Việc đầu tiên đề xuất** là tăng khác biệt giữa các khu dùng chung bố cục. Có thể bắt đầu với cụm thiết bị y tế ở Mercy Clinic và phụ tùng xưởng ở Iron Yard. Dùng [rooms.gd](game/rooms.gd) để thêm chi tiết vào bàn, kệ hiện có. Giữ nguyên vị trí tương tác, lối đi và mã công trình. Đây là gợi ý chia việc, chưa phải yêu cầu thay đổi bản đồ.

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
- [actor.gd](game/actor.gd) dùng `piece(parent, key, fn)` để tái sử dụng mesh theo `str(kind) + key`. Hàm vẽ chỉ chạy khi cache chưa có khoá. Nếu hình hoặc màu phụ thuộc cấp, lớp hay biến thể, đưa các giá trị đó vào khoá. Xem `layer()` và `jacket()` trong [outfit.gd](game/outfit.gd). Kiểm tra bằng cách đổi qua lại hai trang phục trong cùng phiên.
- [materials.gd](game/art/materials.gd) dùng chung material theo nhóm. Chọn đúng `Geo.Paint.RIFLE`, `UNIFORM`, `VEHICLE`, `STRUCTURE` hoặc nhóm tương ứng. Thay màu riêng qua màu đỉnh. Sửa shader parameter trên material dùng chung sẽ ảnh hưởng mọi mesh cùng nhóm.
- [surface.gdshader](game/art/surface.gdshader) và [paint.gdshaderinc](game/art/paint.gdshaderinc) chiếu hoạ tiết có sẵn theo vị trí và pháp tuyến cục bộ, chọn ô theo nhóm vật liệu và màu. Bộ dựng hình này không yêu cầu trải UV thủ công. `--stock-art` tắt lớp hoạ tiết trên mesh và địa hình để kiểm tra hình khối, màu đỉnh và ánh sáng. Cờ này vẫn giữ các ảnh giao diện.

## Sửa ở đâu

| Phần | Điểm vào và điều cần giữ |
| --- | --- |
| Nhân vật, quần áo | [actor.gd](game/actor.gd) có `create`, `body_mesh`, `skull_mesh`, `equip`, `animate`, `roll_pose`. [mastery.gd](game/mastery.gd), [outfit.gd](game/outfit.gd) và [headgear.gd](game/art/headgear.gd) xử lý lớp áo, giáp, mũ, kính. Gắn đúng node để trang bị đi theo người khi chạy, nạp đạn và lăn. |
| Zombie và boss | [feral.gd](game/feral.gd) xử lý tư thế và đòn đánh. [specimens.gd](game/specimens.gd) gắn lõi. [alpha_rig.gd](game/alpha_rig.gd) dựng các phần riêng của boss. Giữ hình báo đòn, vị trí điểm yếu và cách khôi phục sau khi tải. |
| Súng | [weapons.gd](game/weapons.gd) dựng từng model trong `model(g, index)` và cache qua `mesh(index)`. Đối chiếu `actor.equip()` và `barrel_position()` với [gun_fx.gd](game/gun_fx.gd). [qa/armory_sheet.gd](qa/armory_sheet.gd) render 33 model qua `SubViewport` và **ghi đè** `game/armory.png`. Chỉ chạy khi cần cập nhật ảnh thu nhỏ. |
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

Ghi rõ tệp và model đã đổi, seed, ảnh trước và sau cùng góc máy, bài kiểm tra đạt hoặc lỗi, phần chưa thử và commit. Tách kết quả Windows, Android Emulator và thiết bị thật. Mốc Routes đã chạy trên Windows và giả lập Android. Hiệu năng điện thoại thật, iOS và tích hợp Steamworks vẫn cần kiểm chứng riêng.

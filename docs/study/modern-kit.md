# Modern kit: `game/area_modern.gd`

Bộ dùng chung cho vùng hiện đại. Ảnh cả bộ: `qa/modern-kit.png`, chạy lại bằng `qa/modern_kit.gd`. Trong file của bạn: `const Kit=preload("res://area_modern.gd")`, gọi trong `furnish(b)` của plan. `p` là mét trên bản đồ, `yaw` 0 quay mặt về camera, `points` là `[[x,y],...]`, `gaps` là `[[số mét từ đầu, bề rộng],...]`. Mọi hàm tự bỏ đoạn nào chắn đường, cửa nhà hoặc đè lên nhà.

## Nhà vào được

Thêm một dòng vào plan, nhà trong `CORE` và `SLOTS` đổi sang bê tông và kính. Phá hủy, ẩn mái, cửa sau, va chạm, đồ trong phòng giữ nguyên.

- `var MODERN=true` : cả bản đồ.
- `var MODERN=["TÊN KHU", ...]` : chỉ các khu đó.
- `var MODERN={"TÊN KHU":"", "KHU KHÁC":"office"}` : ép một kiểu cho cả khu, `""` là chọn theo công năng.

Kiểu theo số phòng: `hospital` 11 12 13 14 30, `pharmacy` 10, `police` 9 28, `school` 7, `office` 6 26 27 32 35 39, `shop` 3 4 5, `depot` 2 15 16 17 21 31 33, `flats` 0 1 8, `lab` 34 36 37 38, `plant` 18 19 20 22 23. Khu nông thôn cứ bỏ ngoài `MODERN`.

## Nhà lớn, cắt mở

- `Kit.block(b,p,yaw,half,rooms,kind,fit)` : cánh bệnh viện, trường hoặc văn phòng chạy xuyên qua, có hành lang và `rooms` phòng. `half` là nửa kích thước, từ `(6,4)` tới `(16,6)`. `fit(b,room,centre,yaw,half)` bày đồ từng phòng.
- `Kit.partition(b,p,yaw,a,c,doors,Kit.LOOKS[kind],high,wide,word)` : một bức tường có cửa, cao phía sau, thấp phía camera.
- `Kit.pylon(b,p,yaw,text,kind,high)` : biển sáng hai chân bên đường.

## Mặt nền

Nền lớn vẽ bằng `GROUND` trong plan: `CONCRETE` tấm 4,6 m có khe, `YARD` nhựa bãi đỗ, `SLAB` gạch vỉa hè, `COBBLE` đá. Lên trên đó:

- `Kit.kerb(b,points,gaps)` : bó vỉa, không cản người.
- `Kit.parking(b,p,yaw,n,cars,wide,deep,kind)` : `n` ô đỗ, `cars` là tỉ lệ có xe, `kind="care"` là ô xe lăn.
- `Kit.arrow(b,p,yaw,turn)` : mũi tên, `turn` -1, 0, 1.
- `Kit.hatch(b,p,yaw,half,tint)` : ô gạch chéo cấm đỗ. `Kit.zebra(b,p,yaw,wide,deep)` : vạch qua đường.
- `Kit.words(b,p,yaw,"AMBULANCE",tint,high)` : chữ sơn trên nền. Mỗi chữ thêm một lượt vẽ, dùng ít.
- `Kit.drain(b,a,c)`, `Kit.manhole(b,p)`, `Kit.tactile(b,a,c)`, `Kit.marks(b,p,yaw,long)` : rãnh nước, nắp cống, vạch nổi, vết lốp và dầu.
- `Kit.island(b,p,yaw,half,trees)` : bồn cây có bó vỉa, cản người.
- `Kit.ramp(b,p,yaw,long,wide,high)` : dốc có lan can, chỉ để nhìn, không nâng người chơi.

## Ranh giới

Chắn người, đạn bay qua. Để từ hai khoảng hở trở lên cho mỗi lô.

- `Kit.chain(b,points,gaps,barbed,sheet)` : lưới thép, kẽm gai, `sheet` là tỉ lệ ô có tấm che.
- `Kit.palisade(b,points,gaps,tint)` : song thép nhọn. `Kit.brick(b,points,gaps,rails,tint)` : tường gạch thấp có song.
- `Kit.jersey(b,points,gaps)` : dải bê tông. `Kit.bollards(b,a,c,step)` : cọc vàng đen.
- `Kit.hoarding(b,points,gaps,tint)` : vách công trường, chắn cả đạn. `Kit.tape(b,points)` : băng đỏ trắng, không cản.
- `Kit.slide(b,p,yaw,wide,open)` : cổng trượt đã mở. `Kit.booth(b,p,yaw,reach,up,text)` : chốt gác và thanh chắn.
- `Kit.tunnel(b,p,yaw,long,wide,tint)` : lều cách ly đi xuyên được.

## Vẽ thêm món riêng

`Kit.cast(b,p,yaw)` trả về nơi vẽ bê tông, kính, sơn (chất liệu mới `CONCRETE`, không vân gỗ, không ngói). `Kit.hard(b,p,yaw)` là thép và máy.

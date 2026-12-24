extends RefCounted
# One sentence per hidden room, three for each kind: cellar, room behind the
# shelf, sealed container, bunker. Shown once and kept in the codex.
const NAMES=["CELLAR","ROOM BEHIND THE SHELF","SEALED CONTAINER","CODED BUNKER"]
const EN=["Height marks on the post stop at nine years old. The jars are labelled for birthdays.",
"A radio, five batteries and one bowl. He told the neighbours nobody was down here.",
"The family left in March. Someone kept this lamp filled until yesterday.",
"Nine people slept here in turns. The owner charged nothing and wrote down every name.",
"Payroll for a crew that was reported dead. They were paid for six more weeks.",
"Maps of the patrol routes, drawn by a child in crayon. None of them are wrong.",
"The seal went on from outside. The scratches are on the inside.",
"Relief food, signed for as delivered. It never left this yard.",
"Medicine on the label, ammunition under the lid. The town hall ordered it.",
"The last order is to keep the door shut. It does not say against whom.",
"Two chairs and two launch keys. One of them was never turned.",
"The clock runs on another country's time. Somebody was waiting for a call."]
const VI=["Vạch đo chiều cao trên cột dừng ở chín tuổi. Mỗi lọ đều ghi tên một dịp sinh nhật.",
"Một máy bộ đàm, năm viên pin và một cái bát. Ông ta bảo hàng xóm dưới này không có ai.",
"Gia đình này rời đi từ tháng Ba. Có người vẫn châm đèn đến tận hôm qua.",
"Chín người thay nhau ngủ ở đây. Chủ nhà không lấy tiền và ghi lại từng cái tên.",
"Bảng lương của một đội đã báo tử. Họ vẫn được trả thêm sáu tuần nữa.",
"Bản đồ đường tuần tra do một đứa trẻ vẽ bằng bút sáp. Không có đường nào sai.",
"Niêm phong được gắn từ bên ngoài. Vết cào lại nằm ở bên trong.",
"Lương thực cứu trợ, giấy ghi đã giao xong. Nó chưa từng rời khỏi bãi này.",
"Nhãn ghi thuốc men, dưới nắp là đạn. Tòa thị chính đã đặt hàng.",
"Lệnh cuối cùng là giữ cửa đóng. Lệnh không nói để chặn ai.",
"Hai chiếc ghế và hai chìa khóa phóng. Một chìa chưa từng được vặn.",
"Đồng hồ chạy theo giờ của một nước khác. Có người đã ngồi đợi một cuộc gọi."]
static func line(id,language):return (VI if language else EN)[id]
static func title(id):return NAMES[id/3]

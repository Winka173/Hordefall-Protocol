// Map specification IDs to the actual shared geometry and event handlers.
const fs = require("node:fs")
const path = require("node:path")
const src = name => fs.readFileSync(path.join(__dirname,"../game",name+".gd"),"utf8")
function constant(file, name) {
  const raw = src(file).split("const " + name + "=")[1]
  if (!raw) throw Error(file + ": " + name)
  let expr = ""
  for (const line of raw.split(/\r?\n/)) {
    expr += line.split("+Feral.")[0]
    if (!expr.trimEnd().endsWith("]")) continue
    try { return JSON.parse(expr) } catch (err) {
      if (line.trim()==="]") throw err
    }
  }
  throw Error("Missing array " + name)
}
const records = key => constant("catalog",key)
const main = constant("main","MUTANTS").concat(constant("feral","NAMES"))
const models = constant("main","BOSSES")
const skins = constant("threat","SKINS")
const bodies = constant("threat","BODIES")
const forms = constant("operation","FORMS")
const layouts = constant("district","TITLES")
const groups = constant("events","GROUPS")
const signs = constant("region","SIGNS")
const decks = constant("region","DECKS")
const pools = constant("threat","POOLS")
const roles = constant("squad","ROLES")
const events = ["Phòng thủ","Giải cứu","Tiếp tế","Săn địch","Sửa chữa","Hộ tống","Cô lập"]
const out = [
  "# Hordefall Protocol • Đối chiếu danh mục",
  "",
  "Tạo lại bằng `node qa/catalog-report.cjs`. Mã bắt đầu từ 0 theo thứ tự dữ liệu trong game. Cột mục tiêu lấy nguyên văn ngắn từ tài liệu thiết kế của dự án. Cột triển khai cho biết hành vi hoặc hình mẫu dùng chung. Việc có tên trong bảng chưa chứng minh độ hoàn thiện của hình ảnh, phần thưởng hay cân bằng. Xem [phạm vi chạy thử](Hordefall-Protocol-1.8.md).",
  "",
  "Bảng ghi các nội dung có thể đối chiếu tự động. Các loại vật liệu, đạo cụ, địa điểm, quân và phương tiện còn chờ đối chiếu thủ công được liệt kê trong báo cáo."
]
function table(title,key,heading,describe) {
  out.push("", "## "+title, "", "| Mã | Tên | Mục tiêu | "+heading+" |","| --- | --- | --- | --- |")
  records(key).forEach(([name,goal],i)=>{
    const info = describe(i)
    if (!info || String(info).includes("undefined")) throw Error(key+" "+i)
    out.push("| "+i+" | "+name+" | "+(goal||"")+" | "+info+" |")
  })
}
table("Kẻ địch","ENEMIES","Thân và biến thể gốc",i=>bodies[i][0]+" / "+main[bodies[i][1]])
table("Boss","BOSSES","Mẫu gốc",i=>models[skins[i]])
table("Bầy","HORDES","Mã địch trong nhóm ưu tiên",i=>pools[i].join(", "))
table("Sự kiện","EVENTS","Nhóm xử lý",i=>{
  const matches=groups.filter(row=>row.includes(i))
  if(matches.length!==1)throw Error("Event groups: "+i)
  return events[groups.indexOf(matches[0])]
})
table("Khu vực","MAPS","Bố cục trung tâm và số lô phụ",i=>layouts[forms[i]]+" / "+decks[i].length)
table("Công trình","BUILDINGS","Biển hiệu và số cấu hình có lô này",i=>{
  const uses=decks.filter(row=>row.includes(i)).length
  if(!uses)throw Error("No lot for building "+i)
  return signs[i]+" / "+uses
})
for (const [family,key] of ["TURRETS","DRONES","ALLIES","MINIONS"].entries()) {
  table(["Tháp","Drone","Đồng đội","Sinh vật"][family],key,"Vai trò trong đội",i=>roles[family][i])
}
table("Rút quân","EXTRACTIONS","Tên trên bản đồ",i=>constant("evac","NAMES")[i])
fs.writeFileSync(path.join(__dirname,"../docs/Hordefall-Catalog.md"),out.join("\n")+"\n")

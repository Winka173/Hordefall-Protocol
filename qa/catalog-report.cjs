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
    try { return JSON.parse(expr.replace(/([0-9])[.](?=,|\])/g,"$1.0")) } catch (err) {
      if (line.trim()==="]") throw err
    }
  }
  throw Error("Missing array " + name)
}
const records = key => constant("catalog",key)
const main = constant("main","MUTANTS").concat(constant("feral","NAMES"))
const models = constant("main","BOSSES")
const skins = constant("threat","SKINS")
const attacks = constant("alpha","DECK")
const finals = constant("alpha","FINAL")
const departures = constant("departure","Names")
const exits = constant("departure","Regions")
if(attacks.length!==40 || finals.length!==4 || new Set(exits).size!==10 || exits.length!==30)throw Error("Missing boss / extraction definition")
const bodies = constant("threat","BODIES")
const forms = constant("operation","FORMS")
const layouts = constant("district","TITLES")
const groups = constant("events","GROUPS")
const signs = constant("region","SIGNS")
const decks = constant("region","DECKS")
const pools = constant("threat","POOLS")
const roles = constant("squad","ROLES")
const events = ["Phòng thủ","Giải cứu","Tiếp tế","Săn địch","Sửa chữa","Hộ tống","Kích hoạt","Thu hồi","Sống sót","Tiếp viện","Đánh chặn","Phá hủy"]
const troops=constant("squad","SOLDIERS")
const duties=constant("squad","DUTIES")
const kits=constant("squad","KITS")
const guns=constant("weapons","NAMES")
const units=constant("reinforcement","NAMES")
const life=constant("reinforcement","LIFE")
const rotations=constant("reinforcement","ROTATION")
const research=constant("research","NAMES")
const branches=constant("research","BRANCH")
const targets=constant("research","TARGETS")
const need=constant("research","NEED")
if(troops.length!==18 || units.length!==15 || new Set(rotations).size!==15 || research.length!==18) throw Error("Missing deployment / research definitions")
const out = [
  "# Hordefall Protocol • Đối chiếu danh mục",
  "",
  "Tạo lại bằng `node qa/catalog-report.cjs`. Mã bắt đầu từ 0 theo thứ tự dữ liệu trong game. Cột mục tiêu lấy nguyên văn ngắn từ tài liệu thiết kế của dự án. Cột triển khai cho biết hành vi hoặc hình mẫu dùng chung. Việc có tên trong bảng chưa chứng minh độ hoàn thiện của hình ảnh, phần thưởng hay cân bằng. Xem [phạm vi chạy thử](Hordefall-Protocol-1.12.md).",
  "",
  "Bảng ghi các nội dung có thể đối chiếu tự động. Vật liệu và đạo cụ trong bảng áp dụng cho các điểm khám phá ở hai bên đường. Nhà và xe giữ cơ chế phá hủy từng mảng."
]
function table(title,key,heading,describe) {
  out.push("", "## "+title, "", "| Mã | Tên | Mục tiêu | "+heading+" |","| --- | --- | --- | --- |")
  records(key).forEach(([name,goal],i)=>{
    const info = describe(i)
    if (!info || String(info).includes("undefined")) throw Error(key+" "+i)
    out.push("| "+i+" | "+name+" | "+(goal||"")+" | "+info+" |")
  })
}
const parts=constant("main","PARTS")
const lineage=constant("adaptation","LINEAGE")
const families=constant("adaptation","FAMILIES")
const labels=constant("strains","LABELS")
const perks=constant("skills","PERKS")
const orders=constant("mastery","ORDERS")
const goals=constant("mastery","GOAL")
const classes=records("CLASSES")
if(orders.length!==16 || goals.length!==16 || labels.length!==32 || lineage.length!==80 || families.flat().includes(4) || new Set(families.flat()).size!==19 || parts.length!==20) throw Error("Incomplete build catalog")
out.push("", "## Lớp nhân vật", "", "| Tên | Chiêu cuối | Thử thách từ cấp 10 | Hiệu ứng của 12 nút theo nhánh |", "| --- | --- | --- | --- |")
classes.forEach((c,i)=>{
  const slots=perks[i].split(" ")
  if (slots.length!==12 || c.skill.length!==12) throw Error(c.name)
  out.push("| "+c.name+" | "+c.ultimate+" | "+orders[i]+" ×"+goals[i]+" | "+slots.slice(0,6).join(", ")+" / "+slots.slice(6).join(", ")+" |")
})
out.push("", "## Hiệu ứng kết hợp", "", "| Tên | Điều kiện | Tác dụng |", "| --- | --- | --- |")
const pairs=constant("adaptation","REQUIRES")
const bonus=constant("adaptation","BONUS")
constant("adaptation","TITLES").forEach((name,i)=>out.push("| "+name+" | "+pairs[i]+" | "+bonus[i]+" |"))
table("Biến thể tinh nhuệ","ELITES","Ký hiệu chiến đấu",i=>labels[i])
const hosts=constant("specimens","HOSTS")
const powers=constant("specimens","POWER_VI")
if(hosts.length!==powers.length || new Set(hosts.flat()).size!==hosts.flat().length || hosts.flat().some(id=>!bodies[id]))throw Error("Invalid core")
table("Kẻ địch","ENEMIES","Thân, biến thể gốc, nhóm bộ phận và xung bị vô hiệu khi vỡ lõi",i=>{
  const core=hosts.findIndex(pool=>pool.includes(i))
  return bodies[i][0]+" / "+main[bodies[i][1]]+" · "+families[lineage[i]].map(k=>parts[k]).join(", ")+(core<0?"":" · "+powers[core])
})
table("Boss","BOSSES","Mẫu gốc và vòng đòn theo pha",i=>models[skins[i]]+" · "+(i<36?attacks[i].join(" → "):finals[i-36].map(row=>row.join(" → ")).join(" / ")))
table("Bầy","HORDES","Mã địch trong nhóm ưu tiên",i=>pools[i].join(", "))
table("Sự kiện","EVENTS","Nhóm xử lý",i=>{
  const matches=groups.filter(row=>row.includes(i))
  if(matches.length!==1)throw Error("Event groups: "+i)
  return events[groups.indexOf(matches[0])]
})
table("Khu vực","MAPS","Bố cục, số lô phụ và cảnh rút mặc định",i=>layouts[forms[i]]+" / "+decks[i].length+" / "+departures[exits[i]])
const rooms=constant("rooms","KITS")
const actions=constant("salvage","ACTIONS")
if (new Set(rooms.map(row=>row.join("/"))).size!==40 || rooms.length!==40 || actions.length!==40) throw Error("Incomplete room catalog")
const themes=constant("focus","TITLES")
const poolsByTheme=["GUNS","PASSIVES","ORGANS"].map(key=>constant("focus",key))
const namesByTheme=[guns,constant("skills","LOOT"),parts]
out.push("","## Ưu tiên trước khi xuất phát","","| Chủ đề | Vũ khí | Nội tại | Bộ phận |","| --- | --- | --- | --- |")
themes.forEach((theme,i)=>{
  const cells=poolsByTheme.map((pool,j)=>pool[i].map(id=>{
    if(!namesByTheme[j][id])throw Error("Unknown reward in "+theme)
    return namesByTheme[j][id]
  }).join(", ")||"—")
  out.push("| "+[theme,...cells].join(" | ")+" |")
})
table("Công trình","BUILDINGS","Biển hiệu, số cấu hình, nội thất và thao tác",i=>{
  const uses=decks.filter(row=>row.includes(i)).length
  if(!uses)throw Error("No lot for building "+i)
  return signs[i]+" / "+uses+" · "+rooms[i].join(" + ")+" · "+actions[i]
})
for (const [family,key] of ["TURRETS","DRONES","ALLIES","MINIONS"].entries()) {
  table(["Tháp","Drone","Đồng đội","Sinh vật"][family],key,"Vai trò trong đội",i=>roles[family][i])
}
table("Rút quân","EXTRACTIONS","Tên trên bản đồ",i=>constant("evac","NAMES")[i])
out.push("", "## Bộ binh tiếp viện", "", "| Mã | Tên | Vai trò | Vũ khí hiển thị |","| --- | --- | --- | --- |")
troops.forEach((name,id)=>out.push("| "+id+" | "+name+" | "+duties[id]+" | "+guns[kits[id]]+" |"))
out.push("", "## Phương tiện yểm trợ trong Endless", "", "Đi theo thứ tự điều động. Trực thăng đổ quân có thể thay xe khi đường bị chặn.", "", "| Mã | Loại | Phương tiện | Thời lượng dự kiến (giây) |","| --- | --- | --- | --- |")
rotations.forEach(id=>out.push("| "+id+" | "+(id<6?"Mặt đất":"Trên không")+" | "+units[id]+" | "+life[id]+" |"))
out.push("", "## Nghiên cứu", "", "Mỗi bậc yêu cầu mở bậc trước cùng nhánh. Mỗi phát hiện chỉ tính một lần trên tài khoản.", "", "| Mã | Nhánh | Lựa chọn | Phát hiện cần có | Mẫu |","| --- | --- | --- | --- | --- |")
research.forEach((name,id)=>out.push("| "+id+" | "+branches[id%6]+" | "+name+" | "+(id<6?"—":need[id-6]+" "+targets[id])+" | "+(id<12?3:5)+" |"))
const objects=constant("fixtures","NAMES")
const materials=constant("fixtures","MATERIALS")
const params=constant("fixtures","DATA")
const mapping=constant("fixtures","MAT")
const plans=constant("fixtures","PLANS")
const sites=constant("fixtures","SITES")
const states=constant("front","STATES")
const rewards=constant("front","REWARDS")
if(objects.length!==60 || materials.length!==12 || sites.length!==24 || states.length!==7 || groups.length!==12)throw Error("Incomplete world catalog")
out.push("", "## Vật liệu tại các điểm khám phá", "", "| Mã | Vật liệu | Độ bền | Giáp | Hệ số nổ | Bắt lửa | Dẫn điện |","| --- | --- | --- | --- | --- | --- | --- |")
materials.forEach((name,i)=>out.push("| "+i+" | "+name+" | "+params[i].join(" | ")+" |"))
out.push("", "## Đạo cụ", "", "| Mã | Đạo cụ | Vật liệu | Có tại các điểm |","| --- | --- | --- | --- |")
objects.forEach((name,i)=>{
  const at=sites.filter((s,k)=>plans[k][0]===i || plans[k][2].includes(i) || (i===6 && plans[k][1]))
  if(!at.length)throw Error("Missing fixture "+name)
  out.push("| "+i+" | "+name+" | "+materials[mapping[i]]+" | "+at.join(", ")+" |")
})
out.push("", "## Điểm khám phá", "", "| Mã | Địa điểm | Thiết bị chính | Cần điện | Phần thưởng | Số lần thử gọi địch |","| --- | --- | --- | --- | --- | --- |")
sites.forEach((name,i)=>{
  const [main,power,,reward,hostile]=plans[i]
  out.push("| "+i+" | "+name+" | "+objects[main]+" | "+(power?"Có":"Không")+" | "+rewards[reward]+" | "+hostile+" |")
})
out.push("", "## Trạng thái khu vực", "",states.join(" · "))
if(out.some(line=>line.includes("undefined")))throw Error("Unresolved catalog entry")
fs.writeFileSync(path.join(__dirname,"../docs/Hordefall-Catalog.md"),out.join("\n")+"\n")

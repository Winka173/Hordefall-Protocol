extends RefCounted
# The thirty badges for runs with a bag. Skill points, passive stacks and rule
# cards are gone from those runs, so every badge asks for something that can
# still happen. Order and names: Archive.BADGES. The words are in the book.
const HOW=["Win a run|Thắng một lượt","Win without rescuing anyone|Thắng mà không cứu ai","Win as Engineer or Drone Operator|Thắng với lớp Kỹ sư hoặc Lái drone","Win with a shock part on the gun|Thắng khi súng gắn nòng điện",
	"Win wearing armor III|Thắng khi mặc giáp cấp III","Hold four cards as Necromancer|Có bốn thẻ khi chơi lớp Chiêu hồn","Win on Nightmare|Thắng ở mức Ác Mộng","Finish 2 rescues in one run|Xong 2 lần cứu người trong một lượt",
	"Find 8 kinds of gun parts in one run|Tìm 8 loại đồ gắn súng trong một lượt","Defeat 5 kinds of Alpha in one run|Hạ 5 loại Alpha trong một lượt","Win without losing health|Thắng mà không mất máu","Win carrying one gun beside the pistol|Thắng khi chỉ mang một súng ngoài súng lục",
	"Win without upgrading armor|Thắng mà không nâng giáp","Finish a defense call wearing armor III|Giữ xong một vị trí khi mặc giáp cấp III","Get 3 air strikes in one run|Được không kích 3 lần trong một lượt","Survive 5 minutes of Endless|Trụ 5 phút ở Vô tận",
	"Win on Nightmare, then reach Endless 3|Thắng ở mức Ác Mộng rồi tới Vô tận 3","Win with all 16 classes|Thắng với đủ 16 lớp","Win on Standard or harder with every gun slot filled|Thắng từ mức Chuẩn trở lên khi súng đủ năm món","Survive 20 minutes of Endless|Trụ 20 phút ở Vô tận",
	"Recover 400 health in one run|Hồi 400 máu trong một lượt","Reach Endless 4 wearing armor III|Tới Vô tận 4 khi mặc giáp cấp III","Reach Endless 5 with a team of 5|Tới Vô tận 5 với đội 5 người","Win on Nightmare without fusing doubles|Thắng ở mức Ác Mộng mà không gộp món trùng",
	"Win with two guns merged into one|Thắng với hai khẩu ghép thành một","Win with a living gun|Thắng với súng sống","Get 60 kills with turrets and drones|Hạ 60 địch bằng tháp súng và drone","Reach Endless 8|Tới Vô tận 8",
	"Kill 10 with one explosion|Hạ 10 địch bằng một vụ nổ","Kill 15 in a row without a pause|Hạ 15 địch liên tiếp không ngắt quãng"]

static func how(g,i):return HOW[i].get_slice("|",int(g.language==1))

# Rows for the book. Other titles in g.achievements are not badges.
static func rows(g):
	var names=preload("res://old/archive.gd").BADGES
	var out=[]
	for i in names.size():
		if g.achievements.has(names[i]):out.append(names[i]+" / "+how(g,i))
	return out

# The last two are given on the spot by main.gd.
static func tests(g):
	var s=g.op.s
	var b=g.bag
	var gear=g.op.build.s.gear
	var count=func(group):return s.seen.filter(func(id):return id.begins_with(group)).size()
	var full=b.s.fit.values().all(func(row):return row!=null)
	var core=b.s.fit.core
	var robots=s.sources.get("TURRET",[0,0,0])[1]+s.sources.get("DRONE",[0,0,0])[1]
	return [s.won,s.won and s.rescued==0,s.won and s.job in [1,2],s.won and core!=null and 1 in b.ITEMS[core[0]][1],
		s.won and gear[1]>=3,s.job==10 and g.op.build.s.ultimate,s.won and s.danger>=8,s.rescued>=2,
		count.call("part.")>=8,count.call("boss.")>=5,s.won and s.damage_taken==0,s.won and b.s.guns.size()<=1,
		s.won and gear[1]<=1,s.defense and gear[1]>=3,s.air_calls>=3,s.overtime>=300.,
		s.won and s.danger>=8 and s.tier>=3,g.account.marks.size()==16,s.won and s.danger>=3 and full,s.overtime>=1200.,
		s.healed>=400.,s.tier>=4 and gear[1]>=3,s.tier>=5 and g.op.review.data.pop[1]>=5,s.won and s.danger>=8 and s.mutations==0,
		s.won and b.s.guns.any(func(row):return row.shell>=0),s.won and b.nature()==1,robots>=60,s.tier>=8]

extends RefCounted
# A second way to open each of the ten later classes: one deed in one run.
# Credits still work. The best result of any run is kept in account.feats.
const NEED={6:30,7:3,8:250,9:200,10:150,11:4,12:1,13:3,14:3,15:1}
const TEXT={6:"%d critical kills in one run|Hạ %d địch bằng chí mạng trong một lượt",7:"Defeat %d Alphas in one run|Hạ %d Alpha trong một lượt",8:"Heal %d HP in one run|Hồi %d máu trong một lượt",9:"Lose %d HP and clear a region|Mất %d máu mà vẫn dọn xong một khu",10:"%d kills in one run|Hạ %d địch trong một lượt",
	11:"Fuse %d doubles of gun parts in one run|Gộp %d món trùng trong một lượt",12:"Clear a region losing under 20 HP|Dọn một khu, mất dưới 20 máu",13:"Finish %d events in one run|Xong %d sự kiện trong một lượt",14:"Open %d caches in one run|Mở %d kho đồ trong một lượt",15:"Clear a region, then end the run with a living gun|Dọn xong một khu và giữ súng sống tới cuối lượt"}

static func measure(g,job):
	var s=g.op.s
	match job:
		6:return s.sources.values().reduce(func(sum,row):return sum+row[2],0)
		7:return s.bosses
		8:return int(s.healed)
		9:return int(s.damage_taken) if s.cleared>0 else 0
		10:return g.kills
		11:return s.mutations
		12:return int(s.cleared>0 and s.damage_taken<20.)
		13:return s.events
		14:return s.caches
		15:return int(s.cleared>0 and (g.op.build.Pacts.held(g.op.build)>0 or g.bag.nature()==1))
	return 0

# Returns the classes opened by this run.
static func finish(g):
	var a=g.account
	if not a.has("feats"):a["feats"]={}
	var out=[]
	for job in NEED:
		var key="c%d"%job
		a.feats[key]=maxi(a.feats.get(key,0),measure(g,job))
		if a.feats[key]>=NEED[job] and not job in a.classes:
			a.classes.append(job)
			out.append(job)
	g.op.s["opened"]=out
	return out

static func line(g,job):
	if not NEED.has(job):return ""
	var note=TEXT[job].get_slice("|",int(g.language==1))
	return (note%NEED[job] if "%d" in note else note)+("    •    %d / %d"%[mini(NEED[job],g.account.get("feats",{}).get("c%d"%job,0)),NEED[job]] if NEED[job]>1 else "")

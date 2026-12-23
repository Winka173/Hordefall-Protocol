extends SceneTree
# Read only the file supplied by the tester. Never search user:// for profiles.
static func merge_counts(target,source):
	for key in source:target[key]=target.get(key,0)+source[key]

static func percent(n,total):
	return null if total<=0 else snappedf(100.*n/total,.01)

static func summarize(history):
	var stats={"runs":0,"logged":0,"victories":0,"extracted":0,"deaths":{},"seconds":0,"endless_seconds":0,
		"peak_hostile":0,"peak_friendly":0,"frames":0,"slow":0,"max_dt":0.,"sectors":{},
		"incoming":{},"injuries":{},"untracked_hp":0,"seen":{},"kills":{},"contact":{},"sources":{},"outcomes":{}}
	for row in history:
		if not row.has("extract"):continue
		stats.runs+=1
		stats.victories+=int(row.win)
		stats.extracted+=int(row.extract)
		stats.seconds+=row.time
		stats.endless_seconds+=row.get("endless",0)
		if not row.extract:
			var cause=row.get("cause","")
			if not cause:cause="UNKNOWN"
			stats.deaths[cause]=stats.deaths.get(cause,0)+1
		if not row.has("review"):
			stats.untracked_hp+=row.get("damage_taken",0)
			continue
		var d=row.review
		stats.logged+=1
		var tracked=0.
		for amount in d.get("incoming",{}).values():tracked+=amount
		stats.untracked_hp+=maxf(0.,row.get("damage_taken",0)-tracked)
		for field in ["seen","kills","contact","sources","outcomes","incoming","injuries"]:
			merge_counts(stats[field],d.get(field,{}))
		stats.peak_hostile=maxi(stats.peak_hostile,d.pop[0])
		stats.peak_friendly=maxi(stats.peak_friendly,d.pop[1])
		stats.frames+=d.frames
		stats.slow+=d.slow
		stats.max_dt=maxf(stats.max_dt,d.longest)
		for i in mini(row.zones.size(),d.zones.size()):
			var id=row.zones[i]
			if not stats.sectors.has(id):stats.sectors[id]={"visits":0,"seconds":0.,"horde":0.,"alpha":0.}
			var area=stats.sectors[id]
			area.visits+=1
			area.seconds+=d.zones[i]
			area.horde+=d.waves[i]
			area.alpha+=d.boss[i]
	var events=0
	for n in stats.outcomes.values():events+=n
	stats.extraction_pct=percent(stats.extracted,stats.runs)
	stats.success_pct=percent(stats.outcomes.get("success",0),events)
	stats.failed_pct=percent(stats.outcomes.get("failed",0),events)
	stats.over_34ms_pct=percent(stats.slow,stats.frames)
	return stats

func _initialize():
	var files=OS.get_cmdline_user_args()
	var cfg=ConfigFile.new()
	if files.size()!=1 or cfg.load(files[0])!=OK or not cfg.has_section_key("profile","account"):
		printerr("Supply a playtest profile after --")
		quit(1)
		return
	var profile=cfg.get_value("profile","account")
	print(JSON.stringify(summarize(profile.get("history",[])),"  "))
	quit()

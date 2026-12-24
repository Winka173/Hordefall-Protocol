extends SceneTree
# Lists player-facing names of the newer systems that have no Vietnamese text.
const L=preload("res://locale.gd")
func _initialize():
	var A=load("res://ascend.gd")
	var P=load("res://prestige.gd")
	var T=load("res://tactics.gd")
	var R=load("res://research.gd")
	var B=load("res://archive.gd")
	var words=[]
	for row in A.FORMS:words.append_array(row)
	words.append_array(A.NODES+P.SUPPLY+P.VARIANTS+P.FINISH+T.PATTERNS+R.NAMES+B.BADGES)
	words.append_array(load("res://lots.gd").NAMES.slice(1)+load("res://lots.gd").DONE.filter(func(w):return w!=""))
	for row in T.TIERS:words.append(row[0])
	words.append_array(["ADVANCED GEAR","COMPLETION BOARD","STARTING KIT","SUPPLY","FIRST SUPPORT CALL","WEAPON FINISH","TITLE","NONE","ARCHIVIST","CORRUPTED PACT","APEX FUSION","RANK 3 PART REQUIRED","DAMAGE NUMBERS","CRITICAL","ALL","ABOUT","RULE","ENCIRCLEMENT","OPEN ROAD","HELICOPTER CALLED","LANDING ZONE READY","RETURN TO RELAY","CALL HELICOPTER","HELICOPTER","SIGNAL LOST","IV","STARTING SUPPLY","DEFENSE","MILITARY","EXTRACT","COUNTER","STORM","SHOCKWAVE"])
	for name in ["talents","instincts","skills","focus"]:
		var c=load("res://%s.gd"%name).get_script_constant_map()
		for k in c:
			if c[k] is Array:
				for v in c[k]:
					if v is String and v.length()>3 and v==v.to_upper() and " " in v:words.append(v)
	# The whole catalog. Only names the interface keeps in English may match.
	var C=load("res://catalog.gd")
	var catalog=[]
	for job in C.CLASSES:catalog.append_array([job.name,job.passive,job.active,job.ultimate,job.summary]+job.skill+job.branch)
	for table in [C.TURRETS,C.DRONES,C.ALLIES,C.MINIONS,C.SUPPORT,C.ENEMIES,C.ELITES,C.HORDES,C.EXTRACTIONS,C.BOSSES,C.EVENTS]:
		for row in table:catalog.append_array(row)
	for row in C.MAPS:catalog.append(row[1])
	for row in C.BUILDINGS:catalog.append(row[0])
	for pair in [["weapons","NAMES"],["main","MUTANTS"],["main","PERKS"],["main","MUTANT_HINTS"],["main","KIT"],["main","KIT_INFO"],["main","CHARACTERS"],["main","PARTS"],["main","TRAITS"],["main","KEY_NAMES"],["main","BOSSES"],["fixtures","SITES"],["operation","CONDITIONS"],["strains","LABELS"],["horde","HEADINGS"],["adaptation","TITLES"],["reinforcement","NAMES"],["fleet","MODELS"]]:
		catalog.append_array(load("res://%s.gd"%pair[0]).get_script_constant_map().get(pair[1],[]))
	var stay=["shotgun","apc","apex omega","spine","chimera","apex"]
	for row in load("res://weather.gd").CALLS:words.append_array(row)
	words.append_array(load("res://annex.gd").LABELS.values()+load("res://hidden_tales.gd").NAMES+["LIFT THE RUG","MOVE THE SHELF","BREAK THE SEAL","DOOR CODE NEEDED","ENTER THE CODE","DOOR CODE","READ THE ORDERS","OPEN THE STASH","AN OFFICER ON THIS MAP CARRIES THE CODE","TOOLBOX","FRESH HERBS","WATER RELEASED","HIDDEN ROOM","FALLING STEEL"])
	var E=load("res://encounters.gd")
	var D=load("res://deals.gd")
	for row in E.PLAN:words.append(row[0])
	words.append_array(D.TITLE.values()+D.HINT.values()+["FIELD MEDICINE","ARMOR PLATE","RADIO CODES","ROUTE MAPS","SELL LAST PART","REBUILD A PASSIVE","FUSE A MUTATION","FIELD TRAINING","BLOOD PRICE","MARKED ONE","LAST LIGHT","LEAVE IT SEALED","NEW STOCK"])
	# What dealt the damage, and the last words that had no Vietnamese.
	words.append_array(["FIREBALL","WILDFIRE","BALL LIGHTNING","FORKED BOLT","DEEP WINTER","SHATTER","ACID POOL","OVERLOAD","STEAM BURST","CHEMICAL BLAST","CHEMICAL FLASH","WET ARC","GROUND","SCREAM","LARVA","SAW BLADE","BOOMSTICK","TORCH","ZOMBIE JAW","FRAGMENT","INFECTION","DEVOUR","VEHICLE","INFANTRY","GUNSHIP","BARREL","VENOM","POISON","GAS","INFECTED LEFT","SECONDS","THREAT","ALPHA REWARD","FIELD SUPPLIES","GET INSIDE THE ZONE"])
	var missing=[]
	for w in catalog:
		for word in ([w] if " " in w and w.length()>26 else [w,w.to_upper()]):
			if L.vi(word)==word and not w.to_lower() in stay:missing.append(word)
	for w in words:
		for part in w.split("    /    "):
			if not part in missing and not L.PHRASES.has(part) and not L.LABELS.has(part) and L.Names.find(part)=="":missing.append(part)
	print("FAIL " if missing else "PASS ",missing)
	quit(int(not missing.is_empty()))

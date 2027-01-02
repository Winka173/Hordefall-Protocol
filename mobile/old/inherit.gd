extends RefCounted
# What each passive item gives to machines, soldiers and minions. An item that
# is missing here stays with its owner.
enum { OWNER, PARTIAL, CUSTOM, TRIGGER }
const FAMILY=[.50,.35,.25,.25]
# Item: mode, share for turret, drone, human, minion.
const RULES={
	0:[PARTIAL,.50,.35,.25,.25],
	1:[PARTIAL,.50,.35,.25,0.],
	2:[CUSTOM,.60,.50,.40,0.],
	3:[TRIGGER,0.,0.,1.,.6],
	4:[CUSTOM,.45,.25,.45,.30],
	5:[TRIGGER,1.,1.,0.,0.],
	6:[PARTIAL,0.,.35,.25,.25],
	7:[CUSTOM,.60,.60,.50,0.]}
const MODES=["OWNER ONLY","PARTIAL","CUSTOM","CHANGED EFFECT"]
const MODES_VI=["CHỈ CHỦ","MỘT PHẦN","TỈ LỆ RIÊNG","ĐỔI HIỆU ỨNG"]

# Stacks of an item as this ally feels them.
static func stacks(b,item,family):
	var rule=RULES.get(item)
	if rule==null or item>=b.s.loot.size() or rule[family+1]==0.:return 0.
	return b.s.loot[item]*(rule[family+1]+.2*b.perk("inherit"))

static func power(b,f):return 1.+.06*stacks(b,0,f)
static func rate(b,f):return .45*(1.-pow(.81,stacks(b,1,f)))
static func crit(b,f):return minf(.3,.025*stacks(b,2,f))
static func mend(b,f):return minf(6.,1.5*stacks(b,3,f))
static func plate(b,f):return minf(4.,stacks(b,4,f))
static func speed(b,f):return 1.+minf(.2,.03*stacks(b,6,f))
static func ready(b,f):return 1.+minf(.5,.08*stacks(b,7,f))

static func text(item,vi):
	var rule=RULES.get(item,[OWNER,0.,0.,0.,0.])
	var label=(MODES_VI if vi else MODES)[rule[0]]
	if rule[0]==OWNER:return ("ĐỒNG ĐỘI: " if vi else "ALLIES: ")+label
	return ("ĐỒNG ĐỘI: " if vi else "ALLIES: ")+label+"  %d / %d / %d / %d%%"%[roundi(rule[1]*100),roundi(rule[2]*100),roundi(rule[3]*100),roundi(rule[4]*100)]

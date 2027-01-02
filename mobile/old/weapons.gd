extends RefCounted
const NAMES=["PISTOL","RIFLE","AUTO SHOTGUN","FLAMETHROWER","SHOTGUN",
	"REVOLVER","TWIN SMG","BURST CARBINE","LEVER ACTION","BELT FED LMG","LONGSHOT","DOUBLE BARREL","AIR RIFLE","CYCLONE","SCRAP CANNON",
	"GRENADE LAUNCHER","ROCKET TUBE","NAIL GUN","ARC RIFLE","CRYO GUN","RECALL BOW","SAW LAUNCHER","HARPOON","SONIC CANNON","BROOD GUN","RAIL LANCE","FROST BUCK","CINDER SIX","FORK COIL","PILE DRIVER","CLUSTER MORTAR","LEECH CARBINE","SHARD FAN"]
const CAP=[12,38,20,112,6,6,56,27,9,96,5,2,15,9,4,6,2,44,22,60,7,5,6,14,20,4,7,6,21,8,3,24,12]
const DELAY=[.237,.099,.293,.057,.64,.356,.059,.121,.444,.105,.84,.293,.25,.224,.57,.74,1.14,.112,.235,.084,.419,.562,.68,.392,.26,.795,.672,.38,.291,.48,1.085,.159,.44]
const DAMAGE=[31,17,14,9,24,71,13,18,83,15,173,29,43,37,17,131,201,24,28,12,64,66,97,38,25,146,12,52,31,79,65,22,13]
const RELOAD=[1.02,1.5,1.75,2.04,1.24,1.39,1.81,1.13,1.62,2.85,1.67,1.16,.95,1.38,1.75,1.97,2.1,1.56,1.31,1.82,1.19,1.31,1.56,1.29,1.43,1.96,1.72,1.28,1.75,1.54,2.42,1.59,1.66]
const INFO=["Reliable sidearm","Accurate automatic fire","Rapid pellet fan","Burns a wide path","High stopping power",
	"Punches through armor","Alternating muzzles","Three shots per trigger","Knocks back anyone close","Spins up while firing","Pierces five targets","Two blasts of heavy buckshot","Quiet precision shots","Alternates fire, shock and frost","Scatters scrap in a wide cone",
	"Lobs a charge over cover","Detonates on impact","Pins enemies in place","Lightning jumps between targets","Freezes the horde","Bolts hit again on return","Blades ricochet through crowds","Reels enemies towards you","Throws back a whole group","Kills hatch larvae","Pierces armor and up to eight enemies","Freezes targets in a short cone","Incendiary rounds ignite on hit","Arcs to four nearby enemies","Heavy slugs launch targets backwards","Three staggered blasts over cover","Recover 2 HP per direct kill","Wide fan of bleeding shards"]
const TONES=["414446","946244","484b51","ce4625","8c5538","c6b9a3","ed8b36","93a377","825337","c59446","394e40","855337","427468","c58a45","905839","7e853d","aa4e34","e4ac39","45bbda","96e4ee","8e714b","a7a39e","728b8d","b581da","a4ca36","65e5ed","9fcbf4","ef672b","b985ed","efb43d","c97e32","ba4758","c1d169"]

const LENGTH=[.702,1.127,1.065,1.102,1.049,.834,.892,1.0,1.057,1.123,1.259,.971,1.051,1.054,1.027,1.046,.553,.919,1.07,1.09,1.018,1.022,1.0,1.049,1.033,1.243,1.074,.867,1.076,1.03,1.046,1.082,1.057]
const IRON="383e43"
const RIM="868583"
const BLACK="202226"
const BRASS="d3a154"
const WOOD="975634"
const Geo=preload("res://old/geometry.gd")
const Arsenal=preload("res://old/arsenal.gd")

# Still part of a gun. Moving parts hang below it, see arsenal.gd and gun_rig.gd.
static func mesh(index):
	return Arsenal.build(index).mesh.body

# Every part in one mesh.
static func whole(index):
	return Arsenal.whole(index)

extends Node
# The mobile game has its own sounds (src/sfx.gd). The world of the earlier game still calls this player at some
# two hundred places, so it stays, silent: nothing is read from disk and no bus is made.
# The full player is in game/audio.gd.
class Mute:
	extends Node
	var pitch_scale=1.
	func enter(_g):pass
	func tick(_g,_dt,_indoors=false):pass
	func turn(_on):pass

# Other scripts look the kind of a gun and of a beast up here.
const REPORT=["pistol","rifle","shotgun","flame","shotgun","revolver","smg","rifle","revolver","heavy","sniper","shotgun","air","energy","shotgun",
	"launcher","rocket","air","energy","cryo","bow","saw","launcher","sonic","bio","rail","cryo","revolver","energy","heavy","launcher","bio","shotgun"]
const CRY=["hound_growl","hound_growl","rats","boar_grunt","bear_huff","centi_click","spider_hiss","maw_gulp","bear_huff","bat_wing"]

var scape=Mute.new()
var music=Mute.new()
var samples={}
var beds=[]
var effects=false
var duck=0.
var mood=0.
var danger=0.
var pulse=0.
var beat=0.

func _ready():
	add_child(scape)
	add_child(music)

func loop(_stream):pass
func room(_value):pass
func song(_on):pass
func levels(_fx,_tune):pass
func settings(_fx,_tune):pass
func allow(_key):return false
func take(_key):return null
func voice(_list=null,_at=null):return null
func busy():return 0
func play(_key,_db=null,_pitch=1.,_exact=false):pass
func touch(_e,_offset):pass
func landed(_z,_amount,_critical,_offset):pass
func felled(_n,_big):pass
func answer(_key):pass
func found(_rank):pass
func ground(_levels):pass
func gun(_id):pass
func blast(_offset,_size):pass
func step(_ground,_heavy=false):pass
func impact(_offset,_weight):pass
func warning(_key,_offset,_db=null,_pitch=1.):pass
func ambient(_slot,_stream,_db,_dt):pass
func mix_threat(_dt,_count,_boss,_health=120.,_night=false):pass

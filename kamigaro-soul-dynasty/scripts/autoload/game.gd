extends Node
## Autoload "Game" : état global, roster, bibliothèque d'animations partagée.

const Roster = preload("res://scripts/roster_data.gd")
const UAL_PATHS: Array = [
	"res://assets/anim/UAL1_Standard.glb",
	"res://assets/anim/UAL2_Standard.glb",
]
const SAVE_PATH := "user://kamigaro_save.cfg"
const GROUP_LABEL := {"BGS": "INVITÉS BGS", "SAMURAI": "SAMOURAÏS", "DIMENSION": "AUTRES DIMENSIONS"}

var selected_id: int = 16
var best_score: int = 0
var best_wave: int = 0
var start_weapon: int = 0
var shadows_on: bool = true
var ui_font: Font = null

var _anim_lib: AnimationLibrary = null
var _anim_skel_path: NodePath = NodePath("")
var _rewritten: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if ResourceLoader.exists("res://assets/fonts/KenneyFuture.ttf"):
		ui_font = load("res://assets/fonts/KenneyFuture.ttf")
	load_save()


func character(id: int) -> Dictionary:
	return Roster.CHARACTERS[clampi(id, 1, Roster.CHARACTERS.size()) - 1]


func character_count() -> int:
	return Roster.CHARACTERS.size()


func color_of(id: int) -> Color:
	return Color.html(character(id)["color"])


func load_save() -> void:
	var cf := ConfigFile.new()
	if cf.load(SAVE_PATH) == OK:
		selected_id = int(cf.get_value("game", "selected_id", 16))
		best_score = int(cf.get_value("game", "best_score", 0))
		best_wave = int(cf.get_value("game", "best_wave", 0))
		shadows_on = bool(cf.get_value("game", "shadows_on", true))


func save_game() -> void:
	var cf := ConfigFile.new()
	cf.set_value("game", "selected_id", selected_id)
	cf.set_value("game", "best_score", best_score)
	cf.set_value("game", "best_wave", best_wave)
	cf.set_value("game", "shadows_on", shadows_on)
	cf.save(SAVE_PATH)


func find_first(node: Node, cls: String) -> Node:
	var found: Array = node.find_children("*", cls, true, false)
	if found.size() > 0:
		return found[0]
	return null


## Bibliothèque d'animations (UAL1 + UAL2 fusionnées), construite une seule fois.
func base_library() -> AnimationLibrary:
	if _anim_lib != null:
		return _anim_lib
	_anim_lib = AnimationLibrary.new()
	for path in UAL_PATHS:
		if not ResourceLoader.exists(path):
			push_warning("UAL manquant : " + path)
			continue
		var ps: PackedScene = load(path)
		var inst: Node = ps.instantiate()
		var ap = find_first(inst, "AnimationPlayer")
		var sk = find_first(inst, "Skeleton3D")
		if _anim_skel_path.is_empty() and sk != null:
			_anim_skel_path = inst.get_path_to(sk)
		if ap != null:
			for n in ap.get_animation_list():
				if _anim_lib.has_animation(n):
					continue
				var a: Animation = ap.get_animation(n)
				if String(n).ends_with("_Loop"):
					a.loop_mode = Animation.LOOP_LINEAR
				_anim_lib.add_animation(n, a)
		inst.free()
	# Godot retire le suffixe "_Loop" à l'import glTF et active la boucle :
	# on recrée l'alias "<nom>_Loop" pour que play("Idle_Loop") fonctionne.
	for n in _anim_lib.get_animation_list():
		var sn := String(n)
		if sn.ends_with("_Loop"):
			continue
		var al: Animation = _anim_lib.get_animation(n)
		if al.loop_mode != Animation.LOOP_NONE and not _anim_lib.has_animation(sn + "_Loop"):
			_anim_lib.add_animation(sn + "_Loop", al)
	return _anim_lib


## Renvoie la bibliothèque adaptée au chemin du squelette du modèle cible.
func library_for(skel_path: NodePath) -> AnimationLibrary:
	var base := base_library()
	if skel_path == _anim_skel_path or _anim_skel_path.is_empty():
		return base
	var key := String(skel_path)
	if _rewritten.has(key):
		return _rewritten[key]
	var lib := AnimationLibrary.new()
	for n in base.get_animation_list():
		var a: Animation = base.get_animation(n).duplicate()
		for i in a.get_track_count():
			var p: NodePath = a.track_get_path(i)
			var subs := p.get_concatenated_subnames()
			a.track_set_path(i, NodePath(key + ":" + subs))
		lib.add_animation(n, a)
	_rewritten[key] = lib
	return lib


func go(path: String) -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(path)

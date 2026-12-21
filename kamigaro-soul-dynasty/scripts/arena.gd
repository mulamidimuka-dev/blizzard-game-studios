extends Node3D
## Arène : vagues de démons / monstres / aliens avec boss, caméra, pause, fin de partie.

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
const StageScript = preload("res://scripts/stage.gd")
const HudScript = preload("res://scripts/hud.gd")
const UI = preload("res://scripts/ui.gd")
const Fx = preload("res://scripts/fx.gd")

const CAM_OFFSET := Vector3(0.0, 9.5, 10.5)
const MAX_ALIVE: int = 14

# realm : demon / monster / alien
const WAVES: Array = [
	{"realm": "demon", "title": "ROYAUME DES DÉMONS", "spawn": [["shade", 5], ["imp", 3]]},
	{"realm": "demon", "title": "ROYAUME DES DÉMONS", "spawn": [["shade", 5], ["imp", 4], ["demon_girl", 2]]},
	{"realm": "demon", "title": "ROYAUME DES DÉMONS", "spawn": [["oni", 2], ["imp", 4], ["demon_girl", 3], ["red_demon", 1]]},
	{"realm": "demon", "title": "BOSS DÉMON", "spawn": [["demon_lord", 1], ["imp", 4]]},
	{"realm": "monster", "title": "NUIT DES MONSTRES", "spawn": [["skeleton", 5], ["ratman", 6], ["eyeball", 3]]},
	{"realm": "monster", "title": "NUIT DES MONSTRES", "spawn": [["skeleton", 4], ["skel_mage", 3], ["fire_elem", 3], ["vampire", 2]]},
	{"realm": "monster", "title": "NUIT DES MONSTRES", "spawn": [["golem", 1], ["vampire", 3], ["skel_mage", 3], ["fire_elem", 2]]},
	{"realm": "monster", "title": "BOSS MONSTRE", "spawn": [["lich", 1], ["skeleton", 4]]},
	{"realm": "alien", "title": "INVASION EXTRATERRESTRE", "spawn": [["grey", 6], ["drone", 4], ["racer", 2]]},
	{"realm": "alien", "title": "INVASION EXTRATERRESTRE", "spawn": [["grey", 5], ["drone", 4], ["pod", 3], ["mech", 1]]},
	{"realm": "alien", "title": "BOSS EXTRATERRESTRE", "spawn": [["mothership", 1], ["grey", 4], ["drone", 2]]},
	{"realm": "kpop", "title": "FINALE — CONCERT DU CHAOS", "spawn": [["dragon", 1], ["red_demon", 2], ["mech", 2], ["golem", 1]]},
]

var player = null
var boss = null
var hud = null
var stage = null
var cam: Camera3D = null
var wave: int = 0
var score: int = 0
var kills: int = 0
var phase: String = "intro"   # intro | fight | between | over
var smoke_mode: bool = false
var cam_free: bool = false   # caméra pilotée de l'extérieur (tests / captures)

var _queue: Array = []
var _spawn_t: float = 0.0
var _phase_t: float = 0.0
var _shake: float = 0.0
var _orbs: Array = []
var _pause_layer: CanvasLayer = null
var _end_layer: CanvasLayer = null
var _t: float = 0.0
var _won: bool = false


func _ready() -> void:
	Engine.time_scale = 1.0
	stage = StageScript.new()
	stage.name = "Stage"
	add_child(stage)
	stage.build(Game.shadows_on, Game.shadows_on)
	cam = Camera3D.new()
	cam.name = "Cam"
	cam.fov = 58.0
	cam.near = 0.2
	cam.far = 220.0
	add_child(cam)
	cam.current = true
	player = PlayerScript.new()
	player.name = "Player"
	add_child(player)
	player.setup(self, Game.selected_id, Game.start_weapon)
	player.position = Vector3(0, 0, 4)
	player.died.connect(_on_player_died)
	hud = HudScript.new()
	hud.name = "Hud"
	add_child(hud)
	hud.setup(self, player)
	hud.pause_pressed.connect(toggle_pause)
	cam.position = player.position + CAM_OFFSET
	cam.look_at(player.position + Vector3(0, 1.0, 0), Vector3.UP)
	Sfx.play_music("battle_zero_flinch", -8.0)
	_start_wave(1)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		toggle_pause()
	elif what == NOTIFICATION_PREDELETE:
		Engine.time_scale = 1.0


func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_ESCAPE:
		toggle_pause()


# ------------------------------------------------------------------ API publique --
func enemies_alive() -> int:
	var n := 0
	for e in get_tree().get_nodes_in_group("enemy"):
		if not e.dead:
			n += 1
	return n


func queued_enemies() -> int:
	return _queue.size()


func spawn_enemy(kind: String, pos: Vector3):
	if not EnemyScript.KINDS.has(kind):
		return null
	var e = EnemyScript.new()
	add_child(e)
	e.setup(self, kind, pos)
	if e.is_boss and boss == null:
		boss = e
	return e


func shake(a: float) -> void:
	_shake = maxf(_shake, a)


func banner(text: String, col: Color, sub: String = "") -> void:
	if hud != null:
		hud.show_banner(text, col, sub)


func flash(col: Color, a: float) -> void:
	if hud != null:
		hud.flash(col, a)


func on_enemy_killed(e) -> void:
	score += int(e.score_value)
	kills += 1
	player.soul = minf(player.SOUL_MAX, player.soul + (45.0 if e.is_boss else 6.0))
	Fx.text3d(self, e.global_position + Vector3(0, e.height + 0.4, 0), "+" + str(e.score_value), Color(1.0, 0.9, 0.3), 44)
	Fx.confetti(self, e.global_position + Vector3(0, 1.0, 0), 50 if e.is_boss else 18)
	Fx.binbun(self, "wave", kills, e.global_position + Vector3(0, 0.3, 0), 0.0, e.col, e.col.lightened(0.4), 0.5, 1.4)
	if e.is_boss or randf() < 0.14:
		_drop_orb(e.global_position)
	if e.is_boss:
		shake(0.9)
		flash(Color(1, 1, 1), 0.6)
		banner("BOSS VAINCU !", e.col, e.display_name)
		Sfx.play("victory", -4.0)
		Engine.time_scale = 0.35
		get_tree().create_timer(0.7, true, false, true).timeout.connect(func(): Engine.time_scale = 1.0)
		if boss == e:
			boss = null


# ------------------------------------------------------------------ vagues --
func _start_wave(n: int) -> void:
	wave = n
	var w: Dictionary = WAVES[n - 1]
	_queue.clear()
	for pair in w["spawn"]:
		for i in int(pair[1]):
			_queue.append(pair[0])
	# les boss d'abord, le reste mélangé
	var bosses: Array = []
	var rest: Array = []
	for k in _queue:
		if EnemyScript.KINDS[k].get("boss", false):
			bosses.append(k)
		else:
			rest.append(k)
	rest.shuffle()
	_queue = bosses + rest
	stage.set_realm(w["realm"])
	var is_boss_wave: bool = bosses.size() > 0
	var col: Color = Color(1.0, 0.3, 0.65)
	match w["realm"]:
		"demon":
			col = Color(1.0, 0.25, 0.35)
		"monster":
			col = Color(0.6, 0.4, 1.0)
		"alien":
			col = Color(0.5, 1.0, 0.25)
	banner(("BOSS · " if is_boss_wave else "") + "VAGUE %d" % n, col, String(w["title"]))
	Sfx.play("reveal_riser" if is_boss_wave else "unlock", -4.0)
	if is_boss_wave:
		Sfx.play_music("boss_heavy_crown", -7.0)
	elif n > 1 and String(WAVES[n - 2]["title"]).begins_with("BOSS"):
		Sfx.play_music("battle_zero_flinch", -8.0)
	phase = "intro"
	_phase_t = 2.0
	_spawn_t = 0.0


func _spawn_pos() -> Vector3:
	for i in 8:
		var a := randf() * TAU
		var p := Vector3(sin(a), 0, cos(a)) * 19.5
		if player == null or p.distance_to(player.global_position) > 10.0:
			return p
	return Vector3(0, 0, -19.5)


func _physics_process(delta: float) -> void:
	_t += delta
	_update_camera(delta)
	_update_orbs(delta)
	if phase == "over":
		return
	match phase:
		"intro":
			_phase_t -= delta
			if _phase_t <= 0.0:
				phase = "fight"
		"fight":
			_spawn_t -= delta
			if _spawn_t <= 0.0 and not _queue.is_empty() and enemies_alive() < MAX_ALIVE:
				var kind: String = _queue.pop_front()
				spawn_enemy(kind, _spawn_pos())
				_spawn_t = 0.7
			if _queue.is_empty() and enemies_alive() == 0:
				if wave >= WAVES.size():
					_end(true)
				else:
					phase = "between"
					_phase_t = 3.5
					player.heal(player.max_hp * 0.25)
					banner("VAGUE TERMINÉE", Color(1.0, 0.9, 0.3), "+%d" % (wave * 100))
					score += wave * 100
					Fx.confetti(self, player.global_position + Vector3(0, 2.0, 0), 70)
					Sfx.play("achievement", -5.0)
		"between":
			_phase_t -= delta
			if _phase_t <= 0.0:
				_start_wave(wave + 1)


func _update_camera(delta: float) -> void:
	if cam == null or player == null or cam_free:
		return
	var target: Vector3 = player.global_position
	var want := target + CAM_OFFSET
	cam.position = cam.position.lerp(want, minf(1.0, 6.0 * delta))
	var off := Vector3.ZERO
	if _shake > 0.01:
		off = Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _shake * 0.5
		_shake = maxf(0.0, _shake - delta * 2.2)
	cam.position += off
	cam.look_at(target + Vector3(0, 1.0, 0), Vector3.UP)


# ------------------------------------------------------------------ soins ----
func _drop_orb(pos: Vector3) -> void:
	var n := Node3D.new()
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.32
	sm.height = 0.64
	sm.radial_segments = 12
	sm.rings = 6
	mi.mesh = sm
	mi.material_override = Fx.glow_mat(Color(0.4, 1.0, 0.65), 0.95)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
	var l := OmniLight3D.new()
	l.light_color = Color(0.4, 1.0, 0.65)
	l.light_energy = 1.2
	l.omni_range = 5.0
	n.add_child(l)
	add_child(n)
	n.global_position = Vector3(pos.x, 0.8, pos.z)
	_orbs.append({"node": n, "t": 0.0})


func _update_orbs(delta: float) -> void:
	var i := 0
	while i < _orbs.size():
		var o: Dictionary = _orbs[i]
		var n: Node3D = o["node"]
		o["t"] = float(o["t"]) + delta
		n.position.y = 0.8 + 0.2 * sin(float(o["t"]) * 4.0)
		if player != null and not player.dead and n.global_position.distance_to(player.global_position + Vector3(0, 0.8, 0)) < 1.6:
			player.heal(player.max_hp * 0.18)
			Fx.burst(self, n.global_position, Color(0.4, 1.0, 0.65), 14, 4.0, 0.5)
			n.queue_free()
			_orbs.remove_at(i)
			continue
		if float(o["t"]) > 20.0:
			n.queue_free()
			_orbs.remove_at(i)
			continue
		i += 1


# ------------------------------------------------------------------ pause / fin --
func toggle_pause() -> void:
	if phase == "over":
		return
	if get_tree().paused:
		get_tree().paused = false
		if _pause_layer != null:
			_pause_layer.queue_free()
			_pause_layer = null
		return
	get_tree().paused = true
	_pause_layer = CanvasLayer.new()
	_pause_layer.layer = 30
	_pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_pause_layer)
	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.0, 0.12, 0.7)
	UI.full_rect(dim)
	_pause_layer.add_child(dim)
	var center := CenterContainer.new()
	UI.full_rect(center)
	_pause_layer.add_child(center)
	var pan := UI.panel(Color(1.0, 0.3, 0.7))
	center.add_child(pan)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.custom_minimum_size = Vector2(420, 0)
	pan.add_child(v)
	v.add_child(UI.label("PAUSE", 48, Color(1.0, 0.85, 0.35), HORIZONTAL_ALIGNMENT_CENTER))
	var b1 := UI.button("REPRENDRE", 30, Color(0.15, 0.9, 1.0))
	b1.pressed.connect(toggle_pause)
	v.add_child(b1)
	var b2 := UI.button("MENU PRINCIPAL", 28, Color(1.0, 0.3, 0.7))
	b2.pressed.connect(func(): Game.go("res://scenes/main_menu.tscn"))
	v.add_child(b2)


func _on_player_died() -> void:
	_end(false)


func _rank() -> String:
	var r := float(score) / 6000.0
	if _won and r >= 1.0:
		return "S"
	if r >= 0.7:
		return "A"
	if r >= 0.4:
		return "B"
	return "C"


func _end(won: bool) -> void:
	if phase == "over":
		return
	phase = "over"
	_won = won
	hud.enabled = false
	player.enabled_input = false
	player.move_input = Vector2.ZERO
	player.attack_held = false
	if won:
		score += 2000
		Fx.confetti(self, player.global_position + Vector3(0, 2.0, 0), 120)
		Sfx.play("victory", -3.0)
		player.fighter.play("Dance_Loop", 1.0, 0.2)
		for i in 5:
			var a := TAU * float(i) / 5.0
			Fx.binbun(self, "wave", i, player.global_position + Vector3(sin(a) * 2.0, 0.4, cos(a) * 2.0), a, player.col, Color(1, 1, 1), 1.2, 1.6)
	if score > Game.best_score:
		Game.best_score = score
	if wave > Game.best_wave:
		Game.best_wave = wave
	Game.save_game()
	_end_layer = CanvasLayer.new()
	_end_layer.layer = 30
	_end_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_end_layer)
	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.0, 0.12, 0.55)
	UI.full_rect(dim)
	_end_layer.add_child(dim)
	var center := CenterContainer.new()
	UI.full_rect(center)
	_end_layer.add_child(center)
	var accent := Color(1.0, 0.85, 0.3) if won else Color(1.0, 0.25, 0.4)
	var pan := UI.panel(accent)
	center.add_child(pan)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.custom_minimum_size = Vector2(520, 0)
	pan.add_child(v)
	v.add_child(UI.label("VICTOIRE !" if won else "TON ÂME S'ÉTEINT…", 46, accent, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UI.label("Rang  %s" % _rank(), 64, Color(0.2, 0.95, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UI.label("Score  %d   (record %d)" % [score, Game.best_score], 26, UI.IVORY, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UI.label("Vague %d / %d  ·  Ennemis vaincus : %d" % [wave, WAVES.size(), kills], 22, UI.IVORY, HORIZONTAL_ALIGNMENT_CENTER))
	var b1 := UI.button("REJOUER", 30, Color(0.15, 0.9, 1.0))
	b1.pressed.connect(func(): Game.go("res://scenes/arena.tscn"))
	v.add_child(b1)
	var b2 := UI.button("MENU PRINCIPAL", 28, Color(1.0, 0.3, 0.7))
	b2.pressed.connect(func(): Game.go("res://scenes/main_menu.tscn"))
	v.add_child(b2)

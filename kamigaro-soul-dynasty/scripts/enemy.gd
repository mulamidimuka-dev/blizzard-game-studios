extends Node3D
## Ennemis : démons, monstres et extraterrestres + boss. Données pilotées par KINDS.

const FighterScript = preload("res://scripts/fighter.gd")
const CreatureScript = preload("res://scripts/creature.gd")
const ProjectileScript = preload("res://scripts/projectile.gd")
const Fx = preload("res://scripts/fx.gd")
const ARENA_R: float = 23.0
const C := "res://assets/creatures/"

const PINK := Color(1.0, 0.22, 0.62)
const CYAN := Color(0.10, 0.90, 1.0)
const LIME := Color(0.55, 1.0, 0.20)
const VIOLET := Color(0.62, 0.28, 1.0)
const ORANGE := Color(1.0, 0.50, 0.10)
const YELLOW := Color(1.0, 0.90, 0.25)
const RED := Color(1.0, 0.15, 0.28)
const BLUE := Color(0.25, 0.45, 1.0)

# ai : melee | ranged | charger | boss
const KINDS := {
	# ---------------- DÉMONS ----------------
	"shade": {"name": "Shade Kurayami", "realm": "DÉMON", "ai": "melee", "visual": "mannequin", "col": PINK, "emit": 0.5, "scl": 1.0,
		"hp": 45, "spd": 3.4, "dmg": 9, "rng": 1.9, "wind": 0.55, "rec": 0.6, "cd": 1.3, "score": 100,
		"walk": "Zombie_Walk_Fwd_Loop", "attack": "Zombie_Scratch", "attack_spd": 1.7},
	"imp": {"name": "Imp cornu", "realm": "DÉMON", "ai": "charger", "visual": "creature", "model": C + "horned_imp_01.glb", "h": 1.15, "col": ORANGE,
		"hp": 30, "spd": 3.8, "dmg": 8, "rng": 7.0, "wind": 0.6, "rec": 0.7, "cd": 2.2, "score": 90},
	"demon_girl": {"name": "Succube Kurayami", "realm": "DÉMON", "ai": "ranged", "visual": "creature", "model": C + "anime-demon-girl.glb", "h": 1.85, "col": PINK,
		"hp": 55, "spd": 2.6, "dmg": 9, "rng": 15.0, "wind": 0.6, "rec": 0.5, "cd": 2.4, "score": 160, "shots": 3, "spread": 14.0, "shot_spd": 11.0},
	"red_demon": {"name": "Démon ailé", "realm": "DÉMON", "ai": "melee", "visual": "creature", "model": C + "horned-red-demon.glb", "h": 2.5, "col": RED,
		"hp": 160, "spd": 2.7, "dmg": 18, "rng": 2.8, "wind": 0.8, "rec": 0.8, "cd": 1.6, "score": 300, "armored": true, "aoe": 3.2},
	"oni": {"name": "Oni Brute", "realm": "DÉMON", "ai": "melee", "visual": "mannequin", "col": RED, "emit": 0.7, "scl": 1.45, "horns": true,
		"hp": 190, "spd": 2.5, "dmg": 22, "rng": 2.8, "wind": 0.95, "rec": 0.9, "cd": 1.8, "score": 350, "armored": true, "aoe": 3.4,
		"walk": "Walk_Loop", "attack": "Melee_Hook", "attack_spd": 0.55},
	"demon_lord": {"name": "SEIGNEUR DÉMON AKUMA", "realm": "DÉMON", "ai": "boss", "visual": "creature", "model": C + "armored-demon-lord.glb", "h": 4.6, "col": RED,
		"hp": 1300, "spd": 2.6, "dmg": 30, "rng": 4.6, "wind": 1.1, "rec": 0.8, "cd": 1.6, "score": 3000, "armored": true, "boss": true,
		"pats": ["slam", "ring", "slam", "summon"], "summon": ["imp", "shade"]},
	# ---------------- MONSTRES ----------------
	"skeleton": {"name": "Squelette guerrier", "realm": "MONSTRE", "ai": "melee", "visual": "creature", "model": C + "skeleton-warrior.glb", "h": 1.95, "col": CYAN,
		"hp": 60, "spd": 3.1, "dmg": 11, "rng": 2.1, "wind": 0.6, "rec": 0.6, "cd": 1.3, "score": 130},
	"skel_mage": {"name": "Squelette mage", "realm": "MONSTRE", "ai": "ranged", "visual": "creature", "model": C + "skeleton-mage-character.glb", "h": 1.9, "col": LIME,
		"hp": 42, "spd": 2.4, "dmg": 9, "rng": 15.0, "wind": 0.6, "rec": 0.5, "cd": 2.2, "score": 160, "shots": 1, "spread": 0.0, "shot_spd": 12.0},
	"eyeball": {"name": "Œil marcheur", "realm": "MONSTRE", "ai": "charger", "visual": "creature", "model": C + "eyeball_walker_01.glb", "h": 1.0, "col": YELLOW,
		"hp": 28, "spd": 4.2, "dmg": 8, "rng": 8.0, "wind": 0.5, "rec": 0.6, "cd": 2.0, "score": 100},
	"ratman": {"name": "Homme-rat", "realm": "MONSTRE", "ai": "melee", "visual": "creature", "model": C + "rat_man_01.glb", "h": 1.3, "col": VIOLET,
		"hp": 26, "spd": 4.4, "dmg": 6, "rng": 1.7, "wind": 0.4, "rec": 0.4, "cd": 0.9, "score": 80},
	"fire_elem": {"name": "Élémentaire de feu", "realm": "MONSTRE", "ai": "ranged", "visual": "creature", "model": C + "fire_elemental_01.glb", "h": 1.7, "col": ORANGE,
		"hp": 55, "spd": 2.4, "dmg": 10, "rng": 14.0, "wind": 0.55, "rec": 0.5, "cd": 2.0, "score": 170, "shots": 2, "spread": 10.0, "shot_spd": 10.0},
	"vampire": {"name": "Vampire gothique", "realm": "MONSTRE", "ai": "charger", "visual": "creature", "model": C + "gothic-vampire-character.glb", "h": 1.95, "col": PINK,
		"hp": 80, "spd": 3.4, "dmg": 14, "rng": 9.0, "wind": 0.55, "rec": 0.7, "cd": 2.4, "score": 220},
	"golem": {"name": "Golem de pierre", "realm": "MONSTRE", "ai": "melee", "visual": "creature", "model": C + "stone-golem.glb", "h": 3.6, "col": CYAN,
		"hp": 520, "spd": 2.0, "dmg": 26, "rng": 3.6, "wind": 1.1, "rec": 1.0, "cd": 2.0, "score": 700, "armored": true, "aoe": 4.2},
	"lich": {"name": "Liche sorcier", "realm": "MONSTRE", "ai": "boss", "visual": "creature", "model": C + "lich-undead-sorcerer.glb", "h": 3.0, "col": LIME,
		"hp": 650, "spd": 2.3, "dmg": 16, "rng": 12.0, "wind": 1.0, "rec": 0.8, "cd": 2.0, "score": 1200, "armored": true, "boss": true,
		"pats": ["ring", "summon", "ring", "fan"], "summon": ["skeleton", "skel_mage"]},
	"dragon": {"name": "DRAGON ROUGE", "realm": "MONSTRE", "ai": "boss", "visual": "creature", "model": C + "dragon_red_boss_01.glb", "h": 5.2, "col": RED, "yaw": 0.0,
		"hp": 1700, "spd": 2.3, "dmg": 34, "rng": 5.5, "wind": 1.2, "rec": 0.9, "cd": 1.7, "score": 4000, "armored": true, "boss": true,
		"pats": ["fan", "slam", "ring", "fan"], "summon": ["imp", "fire_elem"]},
	# ---------------- EXTRATERRESTRES ----------------
	"grey": {"name": "Alien gris", "realm": "ALIEN", "ai": "melee", "visual": "mannequin", "col": LIME, "emit": 0.7, "scl": 1.0, "alien": true,
		"hp": 42, "spd": 3.6, "dmg": 9, "rng": 1.9, "wind": 0.5, "rec": 0.5, "cd": 1.2, "score": 110,
		"walk": "Jog_Fwd_Loop", "attack": "Punch_Jab", "attack_spd": 1.2},
	"drone": {"name": "Drone alien", "realm": "ALIEN", "ai": "ranged", "visual": "creature", "model": C + "alien_drone.glb", "h": 1.1, "col": CYAN, "hover": true,
		"hp": 26, "spd": 3.4, "dmg": 7, "rng": 13.0, "wind": 0.5, "rec": 0.4, "cd": 1.6, "score": 120, "shots": 1, "spread": 0.0, "shot_spd": 14.0},
	"racer": {"name": "Moto-vaisseau", "realm": "ALIEN", "ai": "charger", "visual": "creature", "model": C + "alien_racer.glb", "h": 1.4, "col": PINK, "hover": true, "yaw": 0.0,
		"hp": 60, "spd": 3.8, "dmg": 13, "rng": 10.0, "wind": 0.5, "rec": 0.6, "cd": 2.2, "score": 200},
	"pod": {"name": "Capsule invasive", "realm": "ALIEN", "ai": "ranged", "visual": "creature", "model": C + "alien_pod.glb", "h": 1.9, "col": VIOLET, "hover": true,
		"hp": 95, "spd": 2.6, "dmg": 10, "rng": 14.0, "wind": 0.6, "rec": 0.5, "cd": 2.0, "score": 230, "shots": 3, "spread": 18.0, "shot_spd": 12.0},
	"mech": {"name": "Méca extraterrestre", "realm": "ALIEN", "ai": "melee", "visual": "creature", "model": C + "alien_mech.glb", "h": 2.9, "col": LIME,
		"hp": 300, "spd": 2.5, "dmg": 24, "rng": 3.2, "wind": 0.9, "rec": 0.8, "cd": 1.7, "score": 600, "armored": true, "aoe": 3.8},
	"mothership": {"name": "VAISSEAU-MÈRE ZORGON", "realm": "ALIEN", "ai": "boss", "visual": "creature", "model": C + "alien_ufo.glb", "h": 4.2, "col": LIME, "hover": true, "yaw": 0.0,
		"hp": 1500, "spd": 2.2, "dmg": 28, "rng": 5.0, "wind": 1.2, "rec": 0.8, "cd": 1.7, "score": 5000, "armored": true, "boss": true,
		"pats": ["strike", "ring", "summon", "fan"], "summon": ["grey", "drone"]},
}

var arena = null
var kind: String = "shade"
var def: Dictionary = {}
var display_name: String = "Kurayami"
var fighter = null

var max_hp: float = 45.0
var hp: float = 45.0
var speed: float = 3.3
var dmg: float = 9.0
var radius: float = 0.55
var height: float = 1.8
var attack_range: float = 1.9
var windup: float = 0.55
var recover: float = 0.6
var cooldown: float = 1.3
var score_value: int = 100
var is_boss: bool = false
var armored: bool = false
var col: Color = Color.WHITE

var dead: bool = false
var state: String = "chase"
var state_t: float = 0.0
var atk_cd: float = 1.0
var facing: float = 0.0
var pattern: int = 0
var summon_cd: float = 12.0
var _kb: Vector3 = Vector3.ZERO
var _bar: MeshInstance3D = null
var _bar_bg: MeshInstance3D = null
var _bar_show: float = 0.0
var _cur_act: String = ""
var _charge_dir: Vector3 = Vector3.ZERO
var _charge_hit: bool = false
var _pat: String = ""
var _t: float = 0.0


func setup(p_arena, p_kind: String, pos: Vector3) -> void:
	arena = p_arena
	kind = p_kind
	def = KINDS[p_kind]
	position = pos
	add_to_group("enemy")
	display_name = def["name"]
	col = def["col"]
	max_hp = float(def["hp"]) * (1.0 + 0.04 * float(arena.wave))
	hp = max_hp
	speed = float(def["spd"])
	dmg = float(def["dmg"]) * (1.0 + 0.03 * float(arena.wave))
	attack_range = float(def["rng"])
	windup = float(def["wind"])
	recover = float(def["rec"])
	cooldown = float(def["cd"])
	score_value = int(def["score"])
	is_boss = def.get("boss", false)
	armored = def.get("armored", false)
	_build_visual()
	_make_bar()
	atk_cd = randf_range(0.6, 1.8)
	facing = 0.0
	Fx.burst(arena, pos + Vector3(0, 0.5, 0), col.lightened(0.3), 18, 3.5, 0.6)
	Fx.ring(arena, pos + Vector3(0, 0.08, 0), 1.6 * maxf(1.0, height * 0.4), col, 0.5)
	if is_boss:
		_act("idle")


func _build_visual() -> void:
	if def["visual"] == "mannequin":
		var scl: float = def.get("scl", 1.0)
		fighter = FighterScript.new()
		fighter.name = "Fighter"
		add_child(fighter)
		fighter.scale = Vector3.ONE * scl
		fighter.build("mannequin", col, false, float(def.get("emit", 0.5)))
		radius = 0.55 * scl
		height = 1.85 * scl
		if def.get("horns", false):
			_add_horns()
		if def.get("alien", false):
			_add_alien_head()
	else:
		fighter = CreatureScript.new()
		fighter.name = "Fighter"
		add_child(fighter)
		var h: float = def["h"]
		fighter.build(def["model"], h, col, 0.28, def.get("hover", false), float(def.get("yaw", 0.0)))
		radius = clampf(h * 0.28, 0.5, 2.2)
		height = h + (1.0 if def.get("hover", false) else 0.0)
		if def.get("hover", false):
			radius = maxf(radius, 0.8)


func _act(a: String, spd: float = 1.0) -> void:
	if _cur_act == a and a != "attack" and a != "hit":
		return
	_cur_act = a
	if fighter.has_method("act"):
		fighter.act(a, spd)
		return
	var nm := "Idle_Loop"
	var sp := spd
	match a:
		"walk":
			nm = def.get("walk", "Walk_Loop")
		"attack":
			nm = def.get("attack", "Punch_Jab")
			sp = spd * float(def.get("attack_spd", 1.0))
		"hit":
			nm = "Hit_Chest"
			sp = 1.3
		"death":
			nm = "Death01"
			sp = 1.5
	fighter.play(nm, sp, 0.1)


func _add_horns() -> void:
	if fighter.skeleton == null:
		return
	var ba := BoneAttachment3D.new()
	ba.bone_name = "Head"
	fighter.skeleton.add_child(ba)
	var ivory := StandardMaterial3D.new()
	ivory.albedo_color = Color(1.0, 0.95, 0.85)
	ivory.emission_enabled = true
	ivory.emission = Color(1.0, 0.8, 0.5)
	ivory.emission_energy_multiplier = 0.5
	for sx in [-1.0, 1.0]:
		var horn := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.0
		cm.bottom_radius = 0.07
		cm.height = 0.38
		cm.radial_segments = 8
		horn.mesh = cm
		horn.material_override = ivory
		horn.position = Vector3(0.09 * sx, 0.16, 0.05)
		horn.rotation_degrees = Vector3(0, 0, -28.0 * sx)
		ba.add_child(horn)


func _add_alien_head() -> void:
	if fighter.skeleton == null:
		return
	var ba := BoneAttachment3D.new()
	ba.bone_name = "Head"
	fighter.skeleton.add_child(ba)
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.45, 1.0, 0.25)
	skin.emission_enabled = true
	skin.emission = Color(0.3, 1.0, 0.2)
	skin.emission_energy_multiplier = 0.5
	var head := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.2
	sm.height = 0.5
	head.mesh = sm
	head.material_override = skin
	head.position = Vector3(0, 0.12, 0.03)
	head.scale = Vector3(1.0, 1.15, 1.0)
	ba.add_child(head)
	var eye := StandardMaterial3D.new()
	eye.albedo_color = Color(0.0, 0.0, 0.05)
	eye.emission_enabled = true
	eye.emission = Color(1.0, 0.1, 0.6)
	eye.emission_energy_multiplier = 1.2
	for sx in [-1.0, 1.0]:
		var e := MeshInstance3D.new()
		var em := SphereMesh.new()
		em.radius = 0.06
		em.height = 0.09
		e.mesh = em
		e.material_override = eye
		e.position = Vector3(0.09 * sx, 0.1, 0.2)
		e.scale = Vector3(1.0, 0.7, 0.6)
		e.rotation_degrees = Vector3(0, 0, 18.0 * sx)
		ba.add_child(e)
	# antennes
	for sx in [-1.0, 1.0]:
		var a := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.008
		cm.bottom_radius = 0.012
		cm.height = 0.3
		a.mesh = cm
		a.material_override = skin
		a.position = Vector3(0.09 * sx, 0.42, 0.0)
		a.rotation_degrees = Vector3(0, 0, -15.0 * sx)
		ba.add_child(a)
		var tip := MeshInstance3D.new()
		var tm := SphereMesh.new()
		tm.radius = 0.03
		tm.height = 0.06
		tip.mesh = tm
		tip.material_override = eye
		tip.position = Vector3(0.12 * sx, 0.57, 0.0)
		ba.add_child(tip)


func _make_bar() -> void:
	_bar_bg = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(1.1, 0.12)
	_bar_bg.mesh = q
	var bgm := StandardMaterial3D.new()
	bgm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bgm.albedo_color = Color(0, 0, 0, 0.7)
	bgm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bgm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	bgm.no_depth_test = true
	_bar_bg.material_override = bgm
	_bar_bg.position = Vector3(0, height + 0.3, 0)
	_bar_bg.visible = false
	_bar_bg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_bar_bg)
	_bar = MeshInstance3D.new()
	var q2 := QuadMesh.new()
	q2.size = Vector2(1.06, 0.08)
	_bar.mesh = q2
	var bm := StandardMaterial3D.new()
	bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bm.albedo_color = Color(1.0, 0.2, 0.5)
	bm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	bm.no_depth_test = true
	bm.render_priority = 2
	_bar.material_override = bm
	_bar.position = Vector3(0, height + 0.3, 0)
	_bar.visible = false
	_bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_bar)


func _update_bar() -> void:
	var r := clampf(hp / max_hp, 0.0, 1.0)
	_bar.scale.x = maxf(r, 0.001)
	var vis := _bar_show > 0.0 and not dead and not is_boss
	_bar.visible = vis
	_bar_bg.visible = vis


func _physics_process(delta: float) -> void:
	_t += delta
	if dead:
		return
	_bar_show = maxf(0.0, _bar_show - delta)
	_update_bar()
	var p = arena.player
	if p == null:
		return
	state_t -= delta
	var to: Vector3 = p.global_position - global_position
	to.y = 0.0
	var dist := to.length()
	var dir := to / maxf(dist, 0.001)
	var vel := Vector3.ZERO
	var ai: String = def["ai"]
	if is_boss:
		summon_cd -= delta
	match state:
		"chase":
			if not p.dead:
				facing = lerp_angle(facing, atan2(dir.x, dir.z), minf(1.0, 7.0 * delta))
			var moving := false
			if p.dead:
				pass
			elif ai == "ranged":
				if dist < 7.0:
					vel = -dir * speed
					moving = true
				elif dist > 12.5:
					vel = dir * speed
					moving = true
				else:
					vel = Vector3(dir.z, 0, -dir.x) * speed * 0.5
					moving = true
			elif ai == "charger":
				if dist > 5.0:
					vel = dir * speed
					moving = true
				else:
					vel = Vector3(dir.z, 0, -dir.x) * speed * 0.6
					moving = true
			else:
				if dist > attack_range * 0.8:
					vel = dir * speed
					moving = true
			atk_cd -= delta
			if is_boss and summon_cd <= 0.0 and arena.enemies_alive() < 9 and def.has("summon"):
				summon_cd = 18.0
				_summon()
			var in_range := dist <= attack_range
			if ai == "ranged" or ai == "charger":
				in_range = dist <= attack_range and dist > 3.0
			if atk_cd <= 0.0 and not p.dead and in_range:
				_start_windup()
			if state == "chase":
				_act("walk" if moving else "idle", 1.0 if not is_boss else 0.8)
		"windup":
			if state_t > windup * 0.35 and not p.dead:
				facing = lerp_angle(facing, atan2(dir.x, dir.z), minf(1.0, 10.0 * delta))
			fighter.flash(Color(1.0, 0.95, 0.3), 0.6 + 0.3 * sin(_t * 30.0))
			if state_t <= 0.0:
				_resolve_attack(p, dist)
		"charge":
			vel = _charge_dir * 15.0
			if not _charge_hit and not p.dead and dist < radius + 0.9:
				_charge_hit = true
				p.take_damage(dmg, global_position)
			if state_t <= 0.0:
				state = "recover"
				state_t = recover
				_act("idle")
		"recover":
			if state_t <= 0.0:
				state = "chase"
				atk_cd = cooldown * randf_range(0.8, 1.3)
		"stagger":
			if state_t <= 0.0:
				state = "chase"
	# séparation des ennemis
	for o in get_tree().get_nodes_in_group("enemy"):
		if o == self or o.dead:
			continue
		var diff: Vector3 = global_position - o.global_position
		diff.y = 0.0
		var dd := diff.length()
		var mind: float = radius + o.radius
		if dd < mind and dd > 0.01:
			vel += diff / dd * (mind - dd) * 5.0
	if not p.dead and dist < radius + 0.4 and state != "charge":
		vel -= dir * (radius + 0.4 - dist) * 8.0
	vel += _kb
	_kb = _kb.move_toward(Vector3.ZERO, 22.0 * delta)
	var np := global_position + vel * delta
	var flat := Vector2(np.x, np.z)
	if flat.length() > ARENA_R:
		flat = flat.normalized() * ARENA_R
	global_position = Vector3(flat.x, 0.0, flat.y)
	fighter.rotation.y = facing


func _start_windup() -> void:
	var ai: String = def["ai"]
	state = "windup"
	state_t = windup
	if ai == "boss":
		var pats: Array = def["pats"]
		pattern = (pattern + 1) % pats.size()
		_pat = pats[pattern]
		match _pat:
			"slam":
				Fx.ring(arena, global_position + Vector3(0, 0.08, 0), 7.5, Color(1.0, 0.2, 0.3), windup)
			"strike":
				var pp = arena.player
				for i in 3:
					var a := randf() * TAU
					var off := Vector3(sin(a), 0, cos(a)) * (0.0 if i == 0 else 3.5)
					var c: Vector3 = pp.global_position + off
					Fx.ring(arena, Vector3(c.x, 0.08, c.z), 3.0, Color(1.0, 0.9, 0.2), windup + 0.3)
					_schedule_strike(c, windup + 0.3)
		_act("attack", 0.9)
	else:
		if def.has("aoe"):
			Fx.ring(arena, global_position + Vector3(0, 0.08, 0), float(def["aoe"]), Color(1.0, 0.25, 0.3), windup)
		_act("attack", 1.0)


func _schedule_strike(c: Vector3, delay: float) -> void:
	var tw := create_tween()
	tw.tween_interval(delay)
	tw.tween_callback(func():
		if dead or arena == null or arena.player == null:
			return
		var pos := Vector3(c.x, 0.1, c.z)
		Fx.ring(arena, pos, 3.0, Color(1.0, 0.95, 0.4), 0.35)
		Fx.orb(arena, pos + Vector3(0, 1.0, 0), 1.2, Color(1.0, 0.95, 0.5), 0.3)
		Sfx.play("explosion_02", -7.0, 1.1)
		var pl = arena.player
		var d: float = Vector2(pl.global_position.x - c.x, pl.global_position.z - c.z).length()
		if d < 3.0:
			pl.take_damage(dmg, pos))


func _shoot(origin: Vector3, dir: Vector3, spd: float, d: float, c: Color) -> void:
	var pr = ProjectileScript.new()
	pr.setup(arena, "enemy", origin, dir * spd, d, c, 0.18)
	pr.life = 3.0


func _resolve_attack(p, dist: float) -> void:
	var pos := global_position
	var ai: String = def["ai"]
	var d: float = dist
	if ai == "melee":
		if def.has("aoe"):
			var r: float = def["aoe"]
			Fx.ring(arena, pos + Vector3(0, 0.1, 0), r, col, 0.3)
			Fx.burst(arena, pos + Vector3(0, 0.3, 0), col, 14, 5.0, 0.5)
			arena.shake(0.3)
			Sfx.play("explosion_02", -7.0, 0.7)
			if d <= r:
				p.take_damage(dmg, pos)
		else:
			Sfx.play("hit_01", -8.0, 0.7)
			if d <= attack_range + 0.7:
				p.take_damage(dmg, pos)
		state = "recover"
		state_t = recover
	elif ai == "ranged":
		var n: int = def.get("shots", 1)
		var spread: float = def.get("spread", 0.0)
		var base: Vector3 = p.global_position - pos
		base.y = 0.0
		base = base.normalized()
		for i in n:
			var off := 0.0
			if n > 1:
				off = -spread * 0.5 * float(n - 1) + spread * float(i)
			var dd: Vector3 = base.rotated(Vector3.UP, deg_to_rad(off))
			_shoot(pos + Vector3(0, minf(height * 0.6, 2.0), 0) + dd * 0.8, dd, float(def.get("shot_spd", 11.0)), dmg, col.lightened(0.2))
		Sfx.play("throw", -8.0, 0.8)
		state = "recover"
		state_t = recover
	elif ai == "charger":
		var dd2: Vector3 = p.global_position - pos
		dd2.y = 0.0
		_charge_dir = dd2.normalized()
		facing = atan2(_charge_dir.x, _charge_dir.z)
		_charge_hit = false
		state = "charge"
		state_t = 0.55
		_act("walk", 1.8)
		Sfx.play("air_whoosh", -6.0, 0.9)
	else:
		_resolve_boss(p, d, pos)
	if state == "recover" and not fighter.has_method("act"):
		fighter.play("Idle_Loop", 1.0, 0.2)
	elif state == "recover":
		_act("idle")


func _resolve_boss(p, d: float, pos: Vector3) -> void:
	arena.shake(0.45)
	Sfx.play("explosion_01", -3.0, 0.6)
	match _pat:
		"slam":
			Fx.ring(arena, pos + Vector3(0, 0.1, 0), 7.5, Color(1.0, 0.3, 0.3), 0.4)
			Fx.burst(arena, pos + Vector3(0, 0.3, 0), col, 26, 7.0, 0.6)
			if d <= 7.5:
				p.take_damage(dmg, pos)
		"ring":
			for i in 14:
				var a := TAU * float(i) / 14.0
				_shoot(pos + Vector3(0, 1.4, 0), Vector3(sin(a), 0, cos(a)), 8.0, dmg * 0.45, col.lightened(0.2))
		"fan":
			var base: Vector3 = p.global_position - pos
			base.y = 0.0
			base = base.normalized()
			for i in 9:
				var dd: Vector3 = base.rotated(Vector3.UP, deg_to_rad(-40.0 + 10.0 * float(i)))
				_shoot(pos + Vector3(0, 1.8, 0) + dd, dd, 11.0, dmg * 0.4, col.lightened(0.3))
		"summon":
			_summon()
		"strike":
			pass
	state = "recover"
	state_t = recover


func _summon() -> void:
	arena.banner(display_name + " APPELLE DES RENFORTS", col, "")
	var list: Array = def.get("summon", ["shade"])
	for i in 3:
		var a := randf() * TAU
		arena.spawn_enemy(list[i % list.size()], global_position + Vector3(sin(a), 0, cos(a)) * 5.0)


func take_damage(amount: float, from_pos: Vector3, kb: float, crit: bool = false) -> float:
	if dead:
		return 0.0
	hp -= amount
	_bar_show = 3.0
	fighter.flash(Color(1, 1, 1), 1.0)
	Fx.burst(arena, global_position + Vector3(0, height * 0.55, 0), Color(1.0, 0.95, 0.7), 8 if not crit else 14, 4.5, 0.35)
	var away := global_position - from_pos
	away.y = 0.0
	if away.length() > 0.05:
		var mass := 1.0
		if armored:
			mass = 0.4
		if is_boss:
			mass = 0.1
		_kb += away.normalized() * kb * mass
	if hp <= 0.0:
		_die()
		return amount
	var can_stagger := (not armored) or amount > 30.0
	if can_stagger and not is_boss and state != "windup" and state != "charge":
		state = "stagger"
		state_t = 0.28 if not armored else 0.35
		_act("hit")
	return amount


func _die() -> void:
	dead = true
	remove_from_group("enemy")
	_bar.visible = false
	_bar_bg.visible = false
	_act("death")
	Fx.burst(arena, global_position + Vector3(0, 1.0, 0), col.lightened(0.2), 22, 5.5, 0.7)
	Fx.ring(arena, global_position + Vector3(0, 0.1, 0), 2.2 * maxf(1.0, height * 0.4), col, 0.5)
	arena.on_enemy_killed(self)
	var tw := create_tween()
	tw.tween_interval(1.5)
	tw.tween_property(self, "position:y", -3.0, 0.9)
	tw.tween_callback(queue_free)

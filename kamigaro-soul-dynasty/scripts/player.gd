extends Node3D
## Joueur : Kagetsu Ren (ou n'importe lequel des 45 personnages) avec 3 armes,
## techniques S / E / U, éveil à 4 niveaux et TRIPLE SOUL LINK.

const FighterScript = preload("res://scripts/fighter.gd")
const ProjectileScript = preload("res://scripts/projectile.gd")
const Fx = preload("res://scripts/fx.gd")

signal died

const LEVEL_NAMES: Array = ["SCELLÉ", "ÉVEIL", "ASCENSION", "TRANSCENDANCE"]
const WEAPON_KEYS: Array = ["katana", "firearm", "okatana"]
const SOUL_MAX: float = 100.0
const AWAKEN_COST: float = 40.0
const SKILL_CD: float = 5.0
const LINK_WINDOW: float = 10.0
const MAG_SIZE: int = 12
const ARENA_R: float = 21.0

var arena = null
var fighter = null
var cdata: Dictionary = {}
var col: Color = Color.WHITE
var radius: float = 0.45
var height: float = 1.8

var max_hp: float = 120.0
var hp: float = 120.0
var soul: float = 0.0
var level: int = 0
var level_time: float = 0.0
var atk_mult: float = 1.0
var spd_mult: float = 1.0
var weapon: int = 0
var facing: float = 0.0
var dead: bool = false

var busy: float = 0.0
var action: String = "none"
var invuln: float = 0.0
var combo: int = 0
var combo_timer: float = 0.0
var ammo: int = MAG_SIZE
var reloading: bool = false
var cd_skill: Array = [0.0, 0.0, 0.0]
var cd_dodge: float = 0.0
var cd_swap: float = 0.0
var link_times: Array = [-99.0, -99.0, -99.0]
var move_input: Vector2 = Vector2.ZERO
var attack_held: bool = false
var enabled_input: bool = true

var _time: float = 0.0
var _sched: Array = []
var _dash_dir: Vector3 = Vector3.ZERO
var _dash_time: float = 0.0
var _dash_speed: float = 0.0
var _vel: Vector3 = Vector3.ZERO
var _aura: CPUParticles3D = null
var _aura_light: OmniLight3D = null
var _heavy_flip: bool = false
var _kb: Vector3 = Vector3.ZERO


func setup(p_arena, char_id: int, start_weapon: int = 0) -> void:
	arena = p_arena
	cdata = Game.character(char_id)
	col = Color.html(cdata["color"])
	max_hp = 120.0 * float(cdata["hp"])
	hp = max_hp
	atk_mult = float(cdata["atk"])
	spd_mult = float(cdata["spd"])
	add_to_group("player")
	fighter = FighterScript.new()
	fighter.name = "Fighter"
	add_child(fighter)
	fighter.build("hero", col, cdata["gender"] == "f")
	weapon = start_weapon
	fighter.set_weapon(weapon)
	_make_aura()


func _make_aura() -> void:
	_aura = CPUParticles3D.new()
	_aura.amount = 40
	_aura.lifetime = 1.1
	_aura.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_aura.emission_sphere_radius = 0.55
	_aura.direction = Vector3.UP
	_aura.spread = 18.0
	_aura.initial_velocity_min = 1.2
	_aura.initial_velocity_max = 2.4
	_aura.gravity = Vector3(0, 0.4, 0)
	var sm := SphereMesh.new()
	sm.radius = 0.045
	sm.height = 0.09
	sm.radial_segments = 6
	sm.rings = 3
	sm.material = Fx.glow_mat(col.lightened(0.3), 1.0)
	_aura.mesh = sm
	_aura.position = Vector3(0, 0.8, 0)
	_aura.emitting = false
	_aura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_aura)
	_aura_light = OmniLight3D.new()
	_aura_light.light_color = col
	_aura_light.light_energy = 0.0
	_aura_light.omni_range = 7.0
	_aura_light.position = Vector3(0, 1.4, 0)
	add_child(_aura_light)


func fwd() -> Vector3:
	return Vector3(sin(facing), 0.0, cos(facing))


func right_vec() -> Vector3:
	return Vector3(cos(facing), 0.0, -sin(facing))


func level_mult() -> float:
	return 1.0 + 0.25 * float(level)


func weapon_data() -> Dictionary:
	return cdata["weapons"][weapon]


func _schedule(delay: float, fn: Callable) -> void:
	_sched.append({"t": _time + delay, "fn": fn})


func _run_sched() -> void:
	var i := 0
	while i < _sched.size():
		if _sched[i]["t"] <= _time:
			var fn: Callable = _sched[i]["fn"]
			_sched.remove_at(i)
			fn.call()
		else:
			i += 1


func _input_vec() -> Vector2:
	var v := move_input
	if v.length() < 0.05:
		v = Vector2.ZERO
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			v.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			v.x += 1.0
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			v.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			v.y += 1.0
		if v.length() > 1.0:
			v = v.normalized()
	return v


func _unhandled_key_input(event: InputEvent) -> void:
	if not enabled_input or dead:
		return
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	match k.keycode:
		KEY_J: do_attack()
		KEY_K: do_skill()
		KEY_L: do_awaken()
		KEY_I: do_ult()
		KEY_SPACE: do_dodge()
		KEY_1: do_swap(0)
		KEY_2: do_swap(1)
		KEY_3: do_swap(2)


func _physics_process(delta: float) -> void:
	_time += delta
	_run_sched()
	if dead:
		return
	busy = maxf(0.0, busy - delta)
	invuln = maxf(0.0, invuln - delta)
	combo_timer = maxf(0.0, combo_timer - delta)
	cd_dodge = maxf(0.0, cd_dodge - delta)
	cd_swap = maxf(0.0, cd_swap - delta)
	for i in 3:
		cd_skill[i] = maxf(0.0, cd_skill[i] - delta)
	soul = minf(SOUL_MAX, soul + 1.4 * delta)
	if level > 0:
		level_time -= delta
		if level_time <= 0.0:
			level -= 1
			level_time = 18.0
			_update_aura()
			Fx.text3d(arena, global_position + Vector3(0, 2.4, 0), "NIVEAU " + LEVEL_NAMES[level], col, 44)
	if busy <= 0.0 and action != "none":
		action = "none"
	if enabled_input and attack_held and busy <= 0.0:
		do_attack()
	if Input.is_key_pressed(KEY_J) and enabled_input and busy <= 0.0:
		do_attack()

	var v2 := _input_vec() if enabled_input else Vector2.ZERO
	var dir := Vector3(v2.x, 0.0, v2.y)
	var speed := 6.4 * spd_mult * (1.0 + 0.08 * float(level))
	var moving := dir.length() > 0.08
	var vel := Vector3.ZERO
	if _dash_time > 0.0:
		_dash_time -= delta
		vel = _dash_dir * _dash_speed
	elif action == "ult" or action == "awaken":
		vel = Vector3.ZERO
	else:
		var f := 1.0
		if action == "melee":
			f = 0.3
		elif action == "shoot" or action == "reload":
			f = 0.6
		vel = dir * speed * f
		if moving and (action == "none" or action == "shoot" or action == "reload"):
			if action == "none" or weapon != 1:
				facing = lerp_angle(facing, atan2(dir.x, dir.z), minf(1.0, 14.0 * delta))
	vel += _kb
	_kb = _kb.move_toward(Vector3.ZERO, 30.0 * delta)
	var np := global_position + vel * delta
	var flat := Vector2(np.x, np.z)
	if flat.length() > ARENA_R:
		flat = flat.normalized() * ARENA_R
	global_position = Vector3(flat.x, 0.0, flat.y)
	fighter.rotation.y = facing

	if busy <= 0.0 or action == "shoot" or action == "reload":
		_locomotion(moving, v2.length())
	if _aura_light != null and level > 0:
		_aura_light.light_energy = 0.5 + 0.45 * float(level) + 0.12 * sin(_time * 6.0)


func _locomotion(moving: bool, mag: float) -> void:
	if action == "reload" and fighter.is_playing_anim("Pistol_Reload"):
		return
	if action == "shoot" and fighter.is_playing_anim("Pistol_Shoot"):
		return
	var idle := "Sword_Idle"
	if weapon == 1:
		idle = "Pistol_Idle_Loop"
	if moving:
		var run := "Sprint_Loop" if mag > 0.85 and weapon != 1 else "Jog_Fwd_Loop"
		if fighter.current_anim != run:
			fighter.play(run, 1.0, 0.15)
	else:
		if fighter.current_anim != idle:
			fighter.play(idle, 1.0, 0.2)


func _update_aura() -> void:
	_aura.emitting = level > 0
	_aura.amount = 30 + 30 * level
	if level <= 0 and _aura_light != null:
		_aura_light.light_energy = 0.0


# ------------------------------------------------------------------ cibles --
func nearest_enemy(max_d: float, cone_deg: float = 360.0):
	var best = null
	var bd := max_d
	for e in get_tree().get_nodes_in_group("enemy"):
		if e.dead:
			continue
		var to: Vector3 = e.global_position - global_position
		to.y = 0.0
		var d: float = to.length() - e.radius
		if d > bd:
			continue
		if cone_deg < 359.0 and to.length() > 0.1:
			if rad_to_deg(fwd().angle_to(to)) > cone_deg * 0.5:
				continue
		bd = d
		best = e
	return best


func face_target(max_d: float) -> void:
	var t = nearest_enemy(max_d)
	if t != null:
		var to: Vector3 = t.global_position - global_position
		facing = atan2(to.x, to.z)
		fighter.rotation.y = facing


func hit_enemy(e, base: float, kb: float) -> void:
	var dmg := base * atk_mult * level_mult() * randf_range(0.92, 1.1)
	var crit := randf() < 0.12
	if crit:
		dmg *= 1.8
	var dealt: float = e.take_damage(dmg, global_position, kb, crit)
	soul = minf(SOUL_MAX, soul + 2.2)
	Fx.text3d(arena, e.global_position + Vector3(0, e.height + 0.3, 0), str(int(dealt)),
		Color(1.0, 0.85, 0.3) if crit else Color(1, 1, 1), 64 if crit else 50)


func _melee_hit(base: float, rng: float, arc_deg: float, kb: float, origin_off: float = 0.0) -> int:
	var f := fwd()
	var origin := global_position + f * origin_off
	var hits := 0
	for e in get_tree().get_nodes_in_group("enemy"):
		if e.dead:
			continue
		var to: Vector3 = e.global_position - origin
		to.y = 0.0
		var d := to.length()
		if d > rng + e.radius:
			continue
		if arc_deg < 359.0 and d > 0.6 and rad_to_deg(f.angle_to(to)) > arc_deg * 0.5:
			continue
		hits += 1
		hit_enemy(e, base, kb)
	if hits > 0:
		Sfx.play_rand(["hit_01", "hit_02", "hit_03"], -2.0)
		arena.shake(0.12 + 0.03 * float(hits))
	return hits


# ------------------------------------------------------------- actions HUD --
func do_swap(i: int) -> void:
	if dead or i == weapon or cd_swap > 0.0 or not enabled_input:
		return
	weapon = i
	cd_swap = 0.25
	fighter.set_weapon(i)
	reloading = false
	if busy > 0.0 and action != "ult":
		busy = 0.0
		action = "none"
	Sfx.play("slide_01", -6.0, 1.3)
	Fx.ring(arena, global_position + Vector3(0, 0.1, 0), 1.3, col, 0.3)


func do_attack() -> void:
	if dead or busy > 0.0 or _dash_time > 0.0 or not enabled_input:
		return
	match weapon:
		0: _attack_katana()
		1: _attack_gun()
		2: _attack_okatana()


func _attack_katana() -> void:
	if combo_timer <= 0.0:
		combo = 0
	var anims := ["Sword_Regular_A", "Sword_Regular_B", "Sword_Regular_C"]
	var spd := [1.6, 1.6, 1.8]
	var hit_at := [0.12, 0.14, 0.28]
	var dur := [0.38, 0.42, 0.72]
	var dmg := [12.0, 14.0, 26.0]
	var arcs := [130.0, 140.0, 190.0]
	var rngs := [2.7, 2.8, 3.4]
	var c := combo
	face_target(5.0)
	fighter.play(anims[c], spd[c], 0.04)
	busy = dur[c]
	action = "melee"
	Sfx.play("air_whoosh", -8.0, 1.15 + 0.1 * float(c))
	var r: float = rngs[c] + 0.5 * float(level)
	var yaw := facing
	var tilt := [-25.0, 25.0, 0.0]
	_schedule(hit_at[c], func():
		if dead:
			return
		Fx.arc(arena, global_position + Vector3(0, 1.1, 0), yaw, r * 0.45, r * 0.95, arcs[c] * 0.75, col.lightened(0.35), 0.22, tilt[c], 1.15)
		_melee_hit(dmg[c], r, arcs[c], 3.0 if c < 2 else 7.0))
	combo = (combo + 1) % 3
	combo_timer = dur[c] + 0.7


func _attack_gun() -> void:
	if reloading:
		return
	if ammo <= 0 and level <= 0:
		_reload()
		return
	var tgt = nearest_enemy(22.0)
	var dir := fwd()
	if tgt != null:
		var to: Vector3 = tgt.global_position - global_position
		to.y = 0.0
		dir = to.normalized()
		facing = atan2(dir.x, dir.z)
		fighter.rotation.y = facing
	if level <= 0:
		ammo -= 1
	var rate := 0.24 * (1.0 - 0.18 * float(level))
	busy = rate
	action = "shoot"
	fighter.play("Pistol_Shoot", 2.6, 0.03)
	_spawn_bullet(dir, 8.0, 0.0)
	Sfx.play("pistol_fire", -9.0, randf_range(0.95, 1.2))
	if ammo <= 0 and level <= 0:
		_schedule(rate, func(): _reload())


func _spawn_bullet(dir: Vector3, base: float, angle_off_deg: float, speed: float = 30.0) -> void:
	var d := dir.rotated(Vector3.UP, deg_to_rad(angle_off_deg))
	var pos := global_position + Vector3(0, 1.35, 0) + dir * 0.8
	var p = ProjectileScript.new()
	p.source = self
	p.setup(arena, "player", pos, d * speed, base, col.lightened(0.4))
	p.life = 1.2
	p.pierce = level
	p.vel.y = 0.0
	Fx.orb(arena, pos, 0.18, col.lightened(0.5), 0.1)


func _reload() -> void:
	if reloading or dead:
		return
	reloading = true
	action = "reload"
	busy = 1.1
	fighter.play("Pistol_Reload", 1.6, 0.05)
	Sfx.play("gun_reload", -6.0)
	_schedule(1.1, func():
		ammo = MAG_SIZE
		reloading = false)


func _attack_okatana() -> void:
	face_target(5.5)
	_heavy_flip = not _heavy_flip
	var an := "Sword_Regular_C" if _heavy_flip else "Sword_Heavy_Combo"
	fighter.play(an, 1.5, 0.05)
	busy = 0.82
	action = "melee"
	Sfx.play("air_whoosh", -5.0, 0.8)
	var r := 3.7 + 0.7 * float(level)
	var yaw := facing
	_schedule(0.36, func():
		if dead:
			return
		Fx.arc(arena, global_position + Vector3(0, 0.9, 0), yaw, r * 0.4, r, 220.0, Color(1.0, 0.85, 0.4), 0.3, 0.0, 1.2)
		Fx.ring(arena, global_position + Vector3(0, 0.1, 0), r * 0.8, col, 0.3)
		_melee_hit(40.0, r, 220.0, 9.0)
		arena.shake(0.2))


# ----------------------------------------------------------------- skills S --
func do_skill() -> void:
	if dead or busy > 0.0 or _dash_time > 0.0 or not enabled_input:
		return
	if cd_skill[weapon] > 0.0:
		return
	var w: Dictionary = weapon_data()
	cd_skill[weapon] = SKILL_CD
	link_times[weapon] = _time
	Fx.text3d(arena, global_position + Vector3(0, 2.5, 0), String(w["s"]).to_upper(), col.lightened(0.3), 40)
	match weapon:
		0: _skill_moon_phantom()
		1: _skill_volley()
		2: _skill_severance()
	_check_link()


func _skill_moon_phantom() -> void:
	face_target(9.0)
	_dash_dir = fwd()
	_dash_speed = 30.0
	_dash_time = 0.26
	invuln = 0.4
	busy = 0.45
	action = "skill"
	fighter.play("Sword_Dash", 2.2, 0.04)
	Sfx.play("air_whoosh", -3.0, 0.7)
	var yaw := facing
	for i in 5:
		_schedule(0.04 + 0.05 * float(i), func():
			if dead:
				return
			Fx.arc(arena, global_position + Vector3(0, 1.0, 0), yaw, 0.8, 1.6, 150.0, col.lightened(0.4), 0.3, 0.0, 1.3)
			_melee_hit(20.0, 2.3, 360.0, 5.0))


func _skill_volley() -> void:
	face_target(22.0)
	busy = 0.7
	action = "shoot"
	fighter.play("Pistol_Shoot", 2.0, 0.04)
	var dir := fwd()
	for i in 7:
		var off := -24.0 + 8.0 * float(i)
		_schedule(0.04 * float(i), func():
			if dead:
				return
			_spawn_bullet(dir, 11.0, off, 34.0)
			Sfx.play("pistol_fire", -11.0, 0.9 + 0.05 * float(i)))
	if level <= 0:
		ammo = maxi(ammo, 3)


func _skill_severance() -> void:
	face_target(10.0)
	busy = 0.9
	action = "skill"
	fighter.play("Sword_Heavy_Combo", 1.9, 0.05)
	Sfx.play("air_whoosh", -2.0, 0.6)
	var yaw := facing
	var f := fwd()
	var origin := global_position
	_schedule(0.38, func():
		if dead:
			return
		for k in 4:
			Fx.arc(arena, origin + f * (1.5 + 2.8 * float(k)) + Vector3(0, 0.6, 0), yaw, 1.2, 1.9, 70.0, Color(1.0, 0.85, 0.4), 0.38, 0.0, 1.3)
		Sfx.play("explosion_01", -8.0, 1.2)
		arena.shake(0.35)
		for e in get_tree().get_nodes_in_group("enemy"):
			if e.dead:
				continue
			var to: Vector3 = e.global_position - origin
			to.y = 0.0
			var along := to.dot(f)
			var lat := absf(to.dot(Vector3(f.z, 0.0, -f.x)))
			if along > -0.5 and along < 13.0 and lat < 2.2 + e.radius:
				hit_enemy(e, 58.0, 10.0))


# -------------------------------------------------------------- Soul Link --
func link_progress() -> int:
	var n := 0
	for t in link_times:
		if _time - float(t) <= LINK_WINDOW:
			n += 1
	return n


func _check_link() -> void:
	if link_progress() < 3:
		return
	link_times = [-99.0, -99.0, -99.0]
	soul = minf(SOUL_MAX, soul + 30.0)
	hp = minf(max_hp, hp + 15.0)
	var pos := global_position + Vector3(0, 0.1, 0)
	Fx.ring(arena, pos, 14.0, Color(0.5, 0.7, 1.0), 0.7)
	Fx.ring(arena, pos, 10.0, Color(1.0, 0.8, 0.3), 0.6)
	Fx.ring(arena, pos, 6.0, Color(1.0, 0.3, 0.4), 0.5)
	Fx.orb(arena, pos + Vector3(0, 1, 0), 2.0, Color(1, 1, 1), 0.4)
	arena.banner("TRIPLE SOUL LINK", Color(1.0, 0.85, 0.4), "Katana · Arme à feu · Ōkatana")
	arena.flash(Color(1, 1, 1), 0.5)
	arena.shake(0.7)
	Sfx.play("unlock", -2.0)
	Sfx.play("explosion_01", -4.0, 0.8)
	_schedule(0.25, func():
		for e in get_tree().get_nodes_in_group("enemy"):
			if e.dead:
				continue
			var d: float = (e.global_position - global_position).length()
			if d < 14.0 + e.radius:
				hit_enemy(e, 95.0, 12.0))


# ---------------------------------------------------------------- Éveil E --
func do_awaken() -> void:
	if dead or busy > 0.0 or not enabled_input:
		return
	if level >= 3:
		Fx.text3d(arena, global_position + Vector3(0, 2.4, 0), "TRANSCENDANCE MAX", col, 40)
		return
	if soul < AWAKEN_COST:
		Fx.text3d(arena, global_position + Vector3(0, 2.4, 0), "ÂME INSUFFISANTE", Color(1, 0.4, 0.4), 40)
		return
	soul -= AWAKEN_COST
	level += 1
	level_time = 26.0
	busy = 0.6
	invuln = 0.7
	action = "awaken"
	fighter.play("Spell_Simple_Shoot", 0.9, 0.05)
	_update_aura()
	var pos := global_position + Vector3(0, 0.1, 0)
	Fx.ring(arena, pos, 5.0 + 1.5 * float(level), col.lightened(0.3), 0.6)
	Fx.orb(arena, pos + Vector3(0, 1.0, 0), 1.2, col.lightened(0.4), 0.4)
	Sfx.play("reveal_riser", -4.0)
	var w: Dictionary = weapon_data()
	arena.banner(String(w["e"]).to_upper(), col.lightened(0.3), "ÉVEIL · " + LEVEL_NAMES[level])
	arena.shake(0.3)
	# onde de choc de l'éveil
	for e in get_tree().get_nodes_in_group("enemy"):
		if e.dead:
			continue
		var d: float = (e.global_position - global_position).length()
		if d < 6.0:
			hit_enemy(e, 20.0, 9.0)


# ----------------------------------------------------------------- Ultime U --
func do_ult() -> void:
	if dead or busy > 0.0 or not enabled_input:
		return
	if soul < SOUL_MAX:
		Fx.text3d(arena, global_position + Vector3(0, 2.4, 0), "ÂME INSUFFISANTE", Color(1, 0.4, 0.4), 40)
		return
	soul = 0.0
	var w: Dictionary = weapon_data()
	action = "ult"
	arena.banner(String(w["u"]).to_upper(), Color(1.0, 0.85, 0.4), String(cdata["name"]))
	Sfx.play("reveal_riser", -2.0, 1.1)
	match weapon:
		0: _ult_moonfall()
		1: _ult_barrage()
		2: _ult_dominion()


func _ult_moonfall() -> void:
	busy = 2.7
	invuln = 3.0
	fighter.play("Sword_Regular_Combo", 1.1, 0.05)
	for i in 12:
		_schedule(0.3 + 0.18 * float(i), func():
			if dead:
				return
			var a := randf() * TAU
			var rr := randf_range(1.5, 7.0)
			var p := global_position + Vector3(sin(a) * rr, 0.7, cos(a) * rr)
			Fx.arc(arena, p, randf() * TAU, 1.2, 2.6, 160.0, Color(0.7, 0.8, 1.0), 0.28, randf_range(-50.0, 50.0), 1.4)
			Fx.orb(arena, p + Vector3(0, 0.6, 0), 0.5, Color(0.85, 0.9, 1.0), 0.2)
			Sfx.play_rand(["hit_01", "hit_02", "hit_03"], -5.0)
			arena.shake(0.2)
			for e in get_tree().get_nodes_in_group("enemy"):
				if e.dead:
					continue
				var d: float = (e.global_position - global_position).length()
				if d < 8.0 + e.radius:
					hit_enemy(e, 17.0, 2.0))


func _ult_barrage() -> void:
	busy = 2.9
	invuln = 3.2
	fighter.play("Pistol_Shoot", 1.2, 0.05)
	for i in 14:
		_schedule(0.2 * float(i), func():
			if dead:
				return
			fighter.play("Pistol_Shoot", 2.6, 0.02)
			Sfx.play("pistol_fire", -9.0, randf_range(0.8, 1.1)))
	for i in 28:
		_schedule(0.35 + 0.085 * float(i), func():
			if dead:
				return
			var tgt = nearest_enemy(16.0)
			var p: Vector3 = global_position
			if tgt != null and randf() < 0.65:
				p = tgt.global_position
			var a := randf() * TAU
			var rr := randf_range(0.0, 7.0)
			p += Vector3(sin(a) * rr, 0.0, cos(a) * rr)
			var proj = ProjectileScript.new()
			proj.source = self
			proj.setup(arena, "player", Vector3(p.x, 13.0, p.z), Vector3(0, -34.0, 0), 24.0, Color(1.0, 0.55, 0.3), 0.2)
			proj.aoe = 2.6
			proj.life = 2.0)


func _ult_dominion() -> void:
	busy = 2.2
	invuln = 2.6
	fighter.play("Sword_Heavy_Combo", 1.15, 0.05)
	Fx.ring(arena, global_position + Vector3(0, 0.1, 0), 3.0, Color(1.0, 0.85, 0.4), 0.9)
	_schedule(1.1, func():
		if dead:
			return
		var pos := global_position + Vector3(0, 0.1, 0)
		Fx.ring(arena, pos, 15.0, Color(1.0, 0.85, 0.4), 0.8)
		Fx.ring(arena, pos, 10.0, Color(0.6, 0.7, 1.0), 0.7)
		Fx.ring(arena, pos, 5.0, Color(1.0, 0.3, 0.4), 0.6)
		Fx.orb(arena, pos + Vector3(0, 1.0, 0), 3.0, Color(1, 1, 1), 0.5)
		arena.flash(Color(1.0, 0.95, 0.8), 0.7)
		arena.shake(1.0)
		Sfx.play("explosion_01", 0.0, 0.7)
		for e in get_tree().get_nodes_in_group("enemy"):
			if e.dead:
				continue
			var d: float = (e.global_position - global_position).length()
			if d < 15.0 + e.radius:
				hit_enemy(e, 150.0, 14.0))


# -------------------------------------------------------------------- dodge --
func do_dodge() -> void:
	if dead or cd_dodge > 0.0 or not enabled_input:
		return
	if busy > 0.0 and action != "melee" and action != "shoot" and action != "reload":
		return
	var v := _input_vec()
	var d := Vector3(v.x, 0.0, v.y)
	if d.length() < 0.1:
		d = -fwd()
	_dash_dir = d.normalized()
	facing = atan2(_dash_dir.x, _dash_dir.z)
	_dash_speed = 13.0
	_dash_time = 0.42
	invuln = 0.5
	busy = 0.48
	cd_dodge = 0.7
	reloading = false
	action = "dodge"
	fighter.play("Roll", 2.4, 0.03)
	Sfx.play("slide_01", -3.0)


# -------------------------------------------------------------------- dégâts --
func take_damage(dmg: float, from_pos: Vector3) -> void:
	if dead or invuln > 0.0:
		return
	hp -= dmg
	invuln = 0.55
	fighter.flash(Color(1.0, 0.2, 0.2), 1.0)
	Sfx.play("hit_03", -2.0, 0.8)
	arena.shake(0.35)
	arena.flash(Color(1.0, 0.1, 0.1), 0.18)
	var away := global_position - from_pos
	away.y = 0.0
	if away.length() > 0.05:
		_kb = away.normalized() * 6.0
	Fx.text3d(arena, global_position + Vector3(0, 2.2, 0), "-" + str(int(dmg)), Color(1.0, 0.3, 0.3), 56)
	if hp <= 0.0:
		_die()
	elif busy <= 0.0 or action == "melee" or action == "shoot":
		busy = 0.22
		action = "hit"
		fighter.play("Hit_Chest", 1.5, 0.03)


func heal(amount: float) -> void:
	hp = minf(max_hp, hp + amount)
	Fx.text3d(arena, global_position + Vector3(0, 2.3, 0), "+" + str(int(amount)), Color(0.4, 1.0, 0.6), 48)
	Sfx.play("heal", -4.0)


func _die() -> void:
	dead = true
	hp = 0.0
	_aura.emitting = false
	fighter.play("Death01", 1.1, 0.05)
	Sfx.play("player_loss", -4.0)
	_schedule(1.8, func(): died.emit())

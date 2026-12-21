extends Node3D
## Créature à partir d'un modèle statique (GLB) : normalise la taille, applique un voile de
## couleur vive (style K-pop) et joue des animations procédurales (marche, attaque, mort...).
## Même interface que fighter.gd côté ennemi : act(), flash(), current_anim, skeleton.

const Fx = preload("res://scripts/fx.gd")

var skeleton = null
var model: Node3D = null
var current_anim: String = ""
var accent: Color = Color.WHITE
var target_height: float = 1.8
var hover: bool = false            # flottant (drones, vaisseaux)
var yaw_offset: float = 0.0        # corrige l'orientation du modèle

var _pivot: Node3D = null          # décalage / rotation procédurale
var _ov: StandardMaterial3D = null
var _tint_alpha: float = 0.25
var _flash: float = 0.0
var _flash_col: Color = Color.WHITE
var _state: String = "idle"
var _t: float = 0.0
var _state_t: float = 0.0
var _speed: float = 1.0


func build(path: String, height: float, col: Color, tint_alpha: float = 0.25, p_hover: bool = false, p_yaw: float = 0.0) -> void:
	accent = col
	target_height = height
	hover = p_hover
	yaw_offset = p_yaw
	_tint_alpha = tint_alpha
	_pivot = Node3D.new()
	_pivot.name = "Pivot"
	add_child(_pivot)
	if ResourceLoader.exists(path):
		model = (load(path) as PackedScene).instantiate()
	else:
		model = _fallback_mesh()
	_pivot.add_child(model)
	model.rotation.y = yaw_offset
	_fit(height)
	_ov = Fx.glow_mat(col, tint_alpha)
	_ov.emission_enabled = true
	_ov.emission = col
	_ov.emission_energy_multiplier = 0.6
	for n in model.find_children("*", "MeshInstance3D", true, false):
		(n as MeshInstance3D).material_overlay = _ov


func _fallback_mesh() -> Node3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	mi.mesh = sm
	return mi


## Met le modèle à la hauteur voulue, pieds au sol, centré.
func _fit(height: float) -> void:
	var meshes: Array = model.find_children("*", "MeshInstance3D", true, false)
	if meshes.is_empty():
		return
	var have := false
	var box := AABB()
	for n in meshes:
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		var local: Transform3D = _rel_xform(mi)
		var a: AABB = local * mi.mesh.get_aabb()
		if not have:
			box = a
			have = true
		else:
			box = box.merge(a)
	if not have or box.size.y < 0.001:
		return
	var s := height / box.size.y
	model.scale = Vector3.ONE * s
	var c := box.get_center()
	model.position = Vector3(-c.x * s, -box.position.y * s, -c.z * s)
	if hover:
		model.position.y += 0.0


func _rel_xform(node: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var n: Node = node
	while n != null and n != model:
		if n is Node3D:
			t = (n as Node3D).transform * t
		n = n.get_parent()
	return t


func act(a: String, speed: float = 1.0) -> void:
	if a == _state and a != "attack" and a != "hit":
		_speed = speed
		return
	_state = a
	_state_t = 0.0
	_speed = speed
	current_anim = a


func play(anim_name: String, speed: float = 1.0, _blend: float = 0.0, _from: float = 0.0) -> float:
	act(anim_name, speed)
	return 0.5


func is_playing_anim(anim_name: String) -> bool:
	return current_anim == anim_name


func flash(col: Color = Color.WHITE, amount: float = 1.0) -> void:
	_flash = amount
	_flash_col = col


func _process(delta: float) -> void:
	_t += delta
	_state_t += delta
	if _pivot == null:
		return
	# voile de couleur / flash de dégâts
	if _ov != null:
		if _flash > 0.0:
			_flash = maxf(0.0, _flash - delta * 5.0)
			var c := accent.lerp(_flash_col, clampf(_flash, 0.0, 1.0))
			_ov.albedo_color = Color(c.r, c.g, c.b, _tint_alpha + _flash * 0.55)
			_ov.emission = c
			_ov.emission_energy_multiplier = 0.6 + _flash * 2.0
		else:
			_ov.albedo_color = Color(accent.r, accent.g, accent.b, _tint_alpha)
			_ov.emission = accent
			_ov.emission_energy_multiplier = 0.6 + 0.25 * sin(_t * 3.0)
	var p := Vector3.ZERO
	var r := Vector3.ZERO
	var sc := Vector3.ONE
	match _state:
		"walk":
			var w := _t * 9.0 * _speed
			p.y = absf(sin(w)) * 0.14 * target_height * 0.5
			r.z = sin(w) * 0.07
			r.x = 0.05
		"attack":
			var k := clampf(_state_t * _speed / 0.55, 0.0, 1.0)
			# recul puis fente vers l'avant
			if k < 0.6:
				r.x = -0.35 * (k / 0.6)
				p.z = -0.25 * (k / 0.6)
				sc = Vector3(1.0, 1.0 + 0.08 * k, 1.0)
			else:
				var u := (k - 0.6) / 0.4
				r.x = 0.55 * sin(u * PI)
				p.z = 0.7 * sin(u * PI)
		"hit":
			p.z = -0.22 * maxf(0.0, 1.0 - _state_t * 6.0)
			r.x = -0.25 * maxf(0.0, 1.0 - _state_t * 6.0)
		"death":
			var d := clampf(_state_t * _speed / 0.8, 0.0, 1.0)
			r.x = -1.45 * d
			p.y = -0.35 * d
			sc = Vector3.ONE * (1.0 - 0.15 * d)
		_:
			sc = Vector3(1.0, 1.0 + 0.025 * sin(_t * 2.4), 1.0)
	if hover and _state != "death":
		p.y += 0.9 + 0.18 * sin(_t * 2.6)
		r.z += 0.06 * sin(_t * 1.7)
	_pivot.position = p
	_pivot.rotation = r
	_pivot.scale = sc

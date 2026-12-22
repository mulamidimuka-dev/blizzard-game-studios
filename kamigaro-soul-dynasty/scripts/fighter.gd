extends Node3D
## Corps visuel d'un combattant : modèle riggé + animations UAL + armes en main.
## Avant = +Z local (le modèle glTF regarde vers +Z).

const HERO_M := "res://assets/chars/Superhero_Male_FullBody.gltf"
const HERO_F := "res://assets/chars/Superhero_Female_FullBody.gltf"
const MANNEQUIN := "res://assets/anim/UAL1_Standard.glb"
const HAIR_LONG := "res://assets/chars/Hair_Long.gltf"
const HAIR_BUNS := "res://assets/chars/Hair_Buns.gltf"
const KATANA := "res://assets/weapons/antique-katana.glb"
const BLASTER := "res://assets/weapons/blaster-a.glb"
const Fx = preload("res://scripts/fx.gd")

# Réglages de prise en main (repère local de l'os hand_r)
const KATANA_XFORM_ROT_X := 90.0
const KATANA_POS := Vector3(-0.02, 0.06, 0.15)
const GUN_POS := Vector3(-0.02, 0.13, 0.105)

var model: Node3D = null
var skeleton: Skeleton3D = null
var anim: AnimationPlayer = null
var weapon_holder: Node3D = null
var weapons: Array = []
var current_anim: String = ""
var accent: Color = Color.WHITE

var _mats: Array = []
var _base_emit: float = 0.0
var _flash: float = 0.0
var _flash_col: Color = Color.WHITE


## kind : "hero" (Superhero) ou "mannequin" (ennemis)
func build(kind: String, color: Color, female: bool = false, base_emit: float = 0.0) -> void:
	accent = color
	_base_emit = base_emit
	var path := MANNEQUIN
	if kind == "hero":
		path = HERO_F if female else HERO_M
	var ps: PackedScene = load(path)
	model = ps.instantiate()
	model.name = "Model"
	add_child(model)
	skeleton = Game.find_first(model, "Skeleton3D")
	if kind != "hero":
		var old = Game.find_first(model, "AnimationPlayer")
		if old != null:
			old.queue_free()
	anim = AnimationPlayer.new()
	anim.name = "Anim"
	add_child(anim)
	anim.root_node = anim.get_path_to(model)
	var skel_rel := NodePath("")
	if skeleton != null:
		skel_rel = model.get_path_to(skeleton)
	anim.add_animation_library("", Game.library_for(skel_rel))
	if kind == "hero":
		_tint_hero(color)
		_attach_hair(female)
		_make_weapons()
		_kpop_outfit()
	else:
		_tint_enemy(color)
	play("Idle_Loop")


func _tint_hero(col: Color) -> void:
	var mix := Color(0.55 + col.r * 0.55, 0.55 + col.g * 0.55, 0.55 + col.b * 0.55)
	for n in model.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var base = mi.get_active_material(i)
			if base is StandardMaterial3D:
				var m: StandardMaterial3D = base.duplicate()
				var nm := String(base.resource_name).to_lower()
				if nm.contains("superhero"):
					m.albedo_color = mix
				mi.set_surface_override_material(i, m)
				_mats.append(m)


func _tint_enemy(col: Color) -> void:
	for n in model.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var m := StandardMaterial3D.new()
			m.albedo_color = col
			m.roughness = 0.55
			m.emission_enabled = true
			m.emission = col.lightened(0.25)
			m.emission_energy_multiplier = _base_emit
			mi.set_surface_override_material(i, m)
			_mats.append(m)


func _attach_hair(female: bool) -> void:
	if skeleton == null:
		return
	var path := HAIR_BUNS if female else HAIR_LONG
	if not ResourceLoader.exists(path):
		return
	var hp: Node = (load(path) as PackedScene).instantiate()
	var mi = Game.find_first(hp, "MeshInstance3D")
	if mi != null:
		mi.get_parent().remove_child(mi)
		mi.owner = null
		skeleton.add_child(mi)
		mi.skeleton = NodePath("..")
		mi.transform = Transform3D.IDENTITY
		var hm = mi.get_active_material(0)
		if hm is StandardMaterial3D:
			var m2: StandardMaterial3D = hm.duplicate()
			# cheveux aux couleurs vives de l'idole (rose, cyan, violet...)
			m2.albedo_color = accent.lightened(0.2)
			m2.emission_enabled = true
			m2.emission = accent
			m2.emission_energy_multiplier = 0.35
			mi.set_surface_override_material(0, m2)
	hp.free()


func _make_weapons() -> void:
	if skeleton == null:
		return
	var ba := BoneAttachment3D.new()
	ba.name = "HandR"
	ba.bone_name = "hand_r"
	skeleton.add_child(ba)
	weapon_holder = Node3D.new()
	weapon_holder.name = "Weapons"
	ba.add_child(weapon_holder)
	weapons.clear()
	# 0 : katana Tsukikage
	var k := Node3D.new()
	_add_model(k, KATANA, 1.0)
	k.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(KATANA_XFORM_ROT_X)), KATANA_POS)
	_overlay(k, Color(0.55, 0.65, 1.0), 0.18)
	weapon_holder.add_child(k)
	weapons.append(k)
	# 1 : Kurohane (arme à feu)
	var g := Node3D.new()
	_add_model(g, BLASTER, 0.7)
	var gb := Basis(Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0))
	g.transform = Transform3D(gb, GUN_POS)
	weapon_holder.add_child(g)
	weapons.append(g)
	# 2 : Amatsuryū (ōkatana)
	var o := Node3D.new()
	_add_model(o, KATANA, 1.5)
	o.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(KATANA_XFORM_ROT_X)), KATANA_POS + Vector3(0, 0, 0.1))
	_overlay(o, Color(1.0, 0.8, 0.35), 0.28)
	weapon_holder.add_child(o)
	weapons.append(o)
	set_weapon(0)


## Tenue de scène K-POP : casque, épingle étoile, col / ceinture / bracelets néon, lightstick.
func _neon(col: Color, energy: float = 1.6) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col.darkened(0.35)
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = energy
	return m


func _bone_node(bone: String) -> BoneAttachment3D:
	if skeleton == null or skeleton.find_bone(bone) < 0:
		return null
	var ba := BoneAttachment3D.new()
	ba.name = "KP_" + bone
	ba.bone_name = bone
	skeleton.add_child(ba)
	return ba


func _ring(parent: Node3D, inner: float, outer: float, mat: Material, pos: Vector3 = Vector3.ZERO, rot: Vector3 = Vector3.ZERO) -> void:
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = inner
	tm.outer_radius = outer
	tm.rings = 20
	tm.ring_segments = 8
	mi.mesh = tm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


func _kpop_outfit() -> void:
	var c1 := accent
	var c2 := Color(1.0 - accent.r * 0.5, 1.0 - accent.g * 0.4, 1.0).lightened(0.1)
	var gold := Color(1.0, 0.92, 0.35)
	var m1 := _neon(c1)
	var m2 := _neon(c2)
	var mg := _neon(gold, 1.8)
	var neck := _bone_node("neck_01")
	if neck != null:
		_ring(neck, 0.055, 0.075, m2)
	var pel := _bone_node("pelvis")
	if pel != null:
		_ring(pel, 0.145, 0.175, mg, Vector3(0, 0.07, 0))
	for side in ["l", "r"]:
		var lo := _bone_node("lowerarm_" + side)
		if lo != null:
			_ring(lo, 0.040, 0.056, m1, Vector3(0, 0.12, 0))
			_ring(lo, 0.040, 0.056, m2, Vector3(0, 0.19, 0))
		var ca := _bone_node("calf_" + side)
		if ca != null:
			_ring(ca, 0.060, 0.078, m2, Vector3(0, 0.30, 0))
	# casque audio + épingle étoile
	var head := _bone_node("Head")
	if head != null:
		_ring(head, 0.100, 0.115, _neon(Color(0.12, 0.10, 0.20), 0.2), Vector3(0, 0.07, 0.0), Vector3(90, 0, 0))
		for sx in [-1.0, 1.0]:
			var cup := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.055
			cm.bottom_radius = 0.055
			cm.height = 0.045
			cup.mesh = cm
			cup.material_override = m1
			cup.position = Vector3(0.105 * sx, 0.09, 0.0)
			cup.rotation_degrees = Vector3(0, 0, 90)
			cup.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			head.add_child(cup)
		for rz in [0.0, 45.0]:
			var st := MeshInstance3D.new()
			var sb := BoxMesh.new()
			sb.size = Vector3(0.075, 0.016, 0.012)
			st.mesh = sb
			st.material_override = mg
			st.position = Vector3(-0.07, 0.19, 0.075)
			st.rotation_degrees = Vector3(0, 0, rz + 22.0)
			st.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			head.add_child(st)
			var st2 := MeshInstance3D.new()
			st2.mesh = sb
			st2.material_override = mg
			st2.position = st.position
			st2.rotation_degrees = Vector3(0, 0, rz + 112.0)
			st2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			head.add_child(st2)
	# lightstick (main gauche)
	var hl := _bone_node("hand_l")
	if hl != null:
		var stick := MeshInstance3D.new()
		var cy := CylinderMesh.new()
		cy.top_radius = 0.014
		cy.bottom_radius = 0.016
		cy.height = 0.30
		stick.mesh = cy
		stick.material_override = _neon(Color(0.9, 0.9, 1.0), 0.6)
		stick.position = Vector3(0.0, 0.10, 0.04)
		stick.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hl.add_child(stick)
		var bulb := MeshInstance3D.new()
		var sp := SphereMesh.new()
		sp.radius = 0.07
		sp.height = 0.14
		sp.radial_segments = 12
		sp.rings = 6
		bulb.mesh = sp
		bulb.material_override = _neon(c1.lightened(0.2), 3.0)
		bulb.position = Vector3(0.0, 0.29, 0.04)
		bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hl.add_child(bulb)


func _add_model(parent: Node3D, path: String, s: float) -> void:
	if not ResourceLoader.exists(path):
		# repli procédural : lame simple
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.05, 0.9, 0.02)
		mi.mesh = bm
		parent.add_child(mi)
		return
	var n: Node3D = (load(path) as PackedScene).instantiate()
	n.scale = Vector3.ONE * s
	parent.add_child(n)


func _overlay(node: Node, col: Color, alpha: float) -> void:
	var m := Fx.glow_mat(col, alpha)
	m.emission_enabled = true
	m.emission = col
	for n in node.find_children("*", "MeshInstance3D", true, false):
		(n as MeshInstance3D).material_overlay = m


func set_weapon(i: int) -> void:
	for j in weapons.size():
		(weapons[j] as Node3D).visible = (j == i)


func play(anim_name: String, speed: float = 1.0, blend: float = 0.12, from: float = 0.0) -> float:
	if anim == null or not anim.has_animation(anim_name):
		return 0.0
	anim.play(anim_name, blend, speed)
	if from > 0.0:
		anim.seek(from, true)
	current_anim = anim_name
	return anim.get_animation(anim_name).length / maxf(speed, 0.01)


func is_playing_anim(anim_name: String) -> bool:
	return current_anim == anim_name and anim != null and anim.is_playing()


func flash(col: Color = Color(1, 1, 1), amount: float = 1.0) -> void:
	_flash = amount
	_flash_col = col


func _process(delta: float) -> void:
	if _mats.is_empty():
		return
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta * 5.0)
		for m in _mats:
			var sm: StandardMaterial3D = m
			sm.emission_enabled = true
			sm.emission = _flash_col if _flash > 0.02 else accent.lightened(0.25)
			sm.emission_energy_multiplier = _base_emit + _flash * 2.2
	elif _base_emit <= 0.0:
		for m in _mats:
			(m as StandardMaterial3D).emission_enabled = false

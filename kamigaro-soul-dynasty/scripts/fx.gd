extends RefCounted
## Effets visuels procéduraux (arcs de lames, anneaux, étincelles, chiffres de dégâts).

static var _mesh_cache: Dictionary = {}


static func glow_mat(col: Color, alpha: float = 0.85) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(col.r, col.g, col.b, alpha)
	return m


static func arc_mesh(r_in: float, r_out: float, angle_rad: float, seg: int = 28) -> ArrayMesh:
	var key := "%s_%s_%s_%s" % [r_in, r_out, angle_rad, seg]
	if _mesh_cache.has(key):
		return _mesh_cache[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in seg:
		var a0 := -angle_rad * 0.5 + angle_rad * float(i) / float(seg)
		var a1 := -angle_rad * 0.5 + angle_rad * float(i + 1) / float(seg)
		var d0 := Vector3(sin(a0), 0.0, cos(a0))
		var d1 := Vector3(sin(a1), 0.0, cos(a1))
		st.add_vertex(d0 * r_in)
		st.add_vertex(d0 * r_out)
		st.add_vertex(d1 * r_out)
		st.add_vertex(d0 * r_in)
		st.add_vertex(d1 * r_out)
		st.add_vertex(d1 * r_in)
	var mesh: ArrayMesh = st.commit()
	_mesh_cache[key] = mesh
	return mesh


## Arc lumineux (lame, onde de choc). yaw : orientation (avant = +Z).
static func arc(parent: Node, pos: Vector3, yaw: float, r_in: float, r_out: float,
		angle_deg: float, col: Color, dur: float = 0.3, tilt_deg: float = 0.0, grow: float = 1.35) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = arc_mesh(r_in, r_out, deg_to_rad(angle_deg))
	var mat := glow_mat(col, 0.9)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	mi.global_position = pos
	mi.rotation = Vector3(deg_to_rad(tilt_deg), yaw, 0.0)
	mi.scale = Vector3(0.6, 1.0, 0.6)
	var tw := mi.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mi, "scale", Vector3(grow, 1.0, grow), dur).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, dur)
	tw.chain().tween_callback(mi.queue_free)


static func ring(parent: Node, pos: Vector3, radius: float, col: Color, dur: float = 0.55) -> void:
	arc(parent, pos, 0.0, radius * 0.86, radius, 360.0, col, dur, 0.0, 1.15)


static func orb(parent: Node, pos: Vector3, size: float, col: Color, dur: float = 0.25) -> void:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = size
	sm.height = size * 2.0
	sm.radial_segments = 12
	sm.rings = 6
	mi.mesh = sm
	var mat := glow_mat(col, 0.9)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	mi.global_position = pos
	var tw := mi.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mi, "scale", Vector3.ONE * 1.8, dur)
	tw.tween_property(mat, "albedo_color:a", 0.0, dur)
	tw.chain().tween_callback(mi.queue_free)


static func burst(parent: Node, pos: Vector3, col: Color, amount: int = 14, speed: float = 5.0, life: float = 0.5) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.amount = amount
	p.lifetime = life
	p.explosiveness = 1.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.15
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, -9.0, 0)
	var sm := SphereMesh.new()
	sm.radius = 0.05
	sm.height = 0.1
	sm.radial_segments = 6
	sm.rings = 3
	sm.material = glow_mat(col, 1.0)
	p.mesh = sm
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(p)
	p.global_position = pos
	p.emitting = true
	parent.get_tree().create_timer(life + 0.4).timeout.connect(p.queue_free)


static func text3d(parent: Node, pos: Vector3, text: String, col: Color, size: int = 56) -> void:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.pixel_size = 0.0055
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.modulate = col
	l.outline_size = 14
	l.outline_modulate = Color(0, 0, 0, 0.9)
	if Game.ui_font != null:
		l.font = Game.ui_font
	parent.add_child(l)
	l.global_position = pos
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y + 1.3, 0.7).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.7).set_delay(0.25)
	tw.chain().tween_callback(l.queue_free)


# ---------------------------------------------------------------- Binbun VFX --
const USE_BINBUN: bool = true
const BINBUN_DIR := "res://assets/BinbunVFX/magic_projectiles/effects/"
const BINBUN: Dictionary = {
	"basic": ["mprojectile_basic/mprojectile_basic_vfx_01.tscn", "mprojectile_basic/mprojectile_basic_vfx_02.tscn",
		"mprojectile_basic/mprojectile_basic_vfx_03.tscn", "mprojectile_basic/mprojectile_basic_vfx_04.tscn"],
	"wave": ["mprojectile_wave/mprojectile_wave_vfx_01.tscn", "mprojectile_wave/mprojectile_wave_vfx_02.tscn",
		"mprojectile_wave/mprojectile_wave_vfx_03.tscn", "mprojectile_wave/mprojectile_wave_vfx_04.tscn"],
	"javelin": ["mprojectile_javelin/mprojectile_javelin_vfx_01.tscn", "mprojectile_javelin/mprojectile_javelin_vfx_02.tscn",
		"mprojectile_javelin/mprojectile_javelin_vfx_03.tscn", "mprojectile_javelin/mprojectile_javelin_vfx_04.tscn"],
}


## Instancie un effet Binbun (projectile magique) coloré. Renvoie le noeud ou null.
## Le modèle regarde vers -Z par défaut : on le tourne pour qu'il suive "yaw" (avant = +Z).
static func binbun(parent: Node, family: String, variant: int, pos: Vector3, yaw: float,
		c1: Color, c2: Color, life: float = 0.6, scl: float = 1.0, move: Vector3 = Vector3.ZERO) -> Node3D:
	if not USE_BINBUN or not BINBUN.has(family):
		return null
	var list: Array = BINBUN[family]
	var path: String = BINBUN_DIR + String(list[variant % list.size()])
	if not ResourceLoader.exists(path):
		return null
	var n: Node3D = (load(path) as PackedScene).instantiate()
	parent.add_child(n)
	n.global_position = pos
	n.rotation = Vector3(0.0, yaw + PI, 0.0)
	n.scale = Vector3.ONE * scl
	if "primary_color" in n:
		n.primary_color = c1
		n.secondary_color = c2
		n.tertiary_color = c1.lightened(0.5)
	if "light_enable" in n:
		n.light_enable = false
	var tw := n.create_tween()
	if move != Vector3.ZERO:
		tw.set_parallel(true)
		tw.tween_property(n, "global_position", pos + move, life)
		tw.chain()
	tw.tween_interval(maxf(0.01, life if move == Vector3.ZERO else 0.01))
	tw.tween_callback(n.queue_free)
	return n


## Pluie de confettis K-pop / explosion de couleurs.
static func confetti(parent: Node, pos: Vector3, amount: int = 60) -> void:
	var cols: Array = [Color(1.0, 0.30, 0.68), Color(0.15, 0.92, 1.0), Color(0.70, 0.40, 1.0),
		Color(1.0, 0.90, 0.25), Color(0.55, 1.0, 0.25), Color(1.0, 0.55, 0.15)]
	var g := Gradient.new()
	var cs := PackedColorArray()
	var offs := PackedFloat32Array()
	for i in cols.size():
		cs.append(cols[i])
		offs.append(float(i) / float(cols.size() - 1))
	g.offsets = offs
	g.colors = cs
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.amount = amount
	p.lifetime = 2.2
	p.explosiveness = 0.95
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.4
	p.direction = Vector3.UP
	p.spread = 70.0
	p.initial_velocity_min = 5.0
	p.initial_velocity_max = 10.0
	p.gravity = Vector3(0, -7.0, 0)
	p.angular_velocity_min = -300.0
	p.angular_velocity_max = 300.0
	p.color_initial_ramp = g
	var q := QuadMesh.new()
	q.size = Vector2(0.2, 0.3)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	q.material = m
	p.mesh = q
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(p)
	p.global_position = pos
	p.emitting = true
	parent.get_tree().create_timer(3.0).timeout.connect(p.queue_free)

extends Node3D
## Scène K-POP : sol LED animé, faisceaux de projecteurs, pylônes néon, écrans d'égaliseur,
## confettis, arbres fluo. Le "royaume" (démon / monstre / alien) change la palette en fondu.

const ARENA_RADIUS: float = 22.0

const REALMS := {
	"kpop": {"a": Color(1.0, 0.22, 0.62), "b": Color(0.10, 0.90, 1.0), "c": Color(0.66, 0.32, 1.0),
		"sky_top": Color(0.12, 0.02, 0.34), "sky_hor": Color(1.0, 0.30, 0.78), "fog": Color(0.40, 0.10, 0.50), "amb": Color(0.75, 0.62, 1.0)},
	"demon": {"a": Color(1.0, 0.16, 0.36), "b": Color(1.0, 0.55, 0.08), "c": Color(0.85, 0.12, 0.95),
		"sky_top": Color(0.22, 0.0, 0.16), "sky_hor": Color(1.0, 0.22, 0.30), "fog": Color(0.50, 0.06, 0.22), "amb": Color(1.0, 0.55, 0.62)},
	"monster": {"a": Color(0.62, 0.28, 1.0), "b": Color(0.10, 0.92, 1.0), "c": Color(1.0, 0.88, 0.20),
		"sky_top": Color(0.05, 0.02, 0.30), "sky_hor": Color(0.45, 0.35, 1.0), "fog": Color(0.18, 0.10, 0.50), "amb": Color(0.62, 0.70, 1.0)},
	"alien": {"a": Color(0.50, 1.0, 0.18), "b": Color(0.10, 0.95, 0.85), "c": Color(1.0, 0.25, 0.75),
		"sky_top": Color(0.0, 0.10, 0.20), "sky_hor": Color(0.20, 0.95, 0.60), "fog": Color(0.04, 0.30, 0.30), "amb": Color(0.62, 1.0, 0.82)},
}

const TREES: Array = [
	"res://assets/env/tree_default.glb",
	"res://assets/env/tree_oak.glb",
	"res://assets/env/tree_fat.glb",
	"res://assets/env/tree_detailed.glb",
]
const ROCKS: Array = [
	"res://assets/env/rock_largeA.glb",
	"res://assets/env/rock_largeC.glb",
	"res://assets/env/rock_tallA.glb",
]
const SMALL: Array = [
	"res://assets/env/plant_bushLarge.glb",
	"res://assets/env/flower_redA.glb",
	"res://assets/env/flower_purpleA.glb",
	"res://assets/env/rock_smallA.glb",
	"res://assets/env/stump_round.glb",
]
const POP: Array = [
	Color(1.0, 0.30, 0.68), Color(0.15, 0.92, 1.0), Color(0.70, 0.40, 1.0),
	Color(1.0, 0.90, 0.25), Color(0.55, 1.0, 0.25), Color(1.0, 0.55, 0.15),
]

const FLOOR_SHADER := """
shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
uniform vec4 col_a : source_color = vec4(1.0, 0.2, 0.6, 1.0);
uniform vec4 col_b : source_color = vec4(0.1, 0.9, 1.0, 1.0);
uniform vec4 col_c : source_color = vec4(0.6, 0.3, 1.0, 1.0);
uniform float tile = 2.2;
uniform float arena_r = 22.0;
varying vec3 wpos;
void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 p = wpos.xz / tile;
	vec2 id = floor(p);
	vec2 f = fract(p);
	float inner = step(0.07, f.x) * step(0.07, f.y) * step(f.x, 0.93) * step(f.y, 0.93);
	float h = fract(sin(dot(id, vec2(12.9898, 78.233))) * 43758.5453);
	float d = length(wpos.xz);
	float wave = 0.5 + 0.5 * sin(TIME * 2.4 - d * 0.42 + h * 6.2831);
	float beat = pow(0.5 + 0.5 * sin(TIME * 13.2), 4.0) * 0.45;
	vec3 tc = mix(col_a.rgb, col_b.rgb, step(0.5, h));
	tc = mix(tc, col_c.rgb, step(0.78, fract(h * 7.3)));
	float inside = smoothstep(arena_r + 1.0, arena_r - 4.0, d);
	float glow = (0.10 + 0.9 * wave) * (0.22 + 0.95 * inside) + beat * inside;
	ALBEDO = vec3(0.025, 0.015, 0.06) + tc * 0.10;
	EMISSION = tc * glow * inner * 1.25 + (1.0 - inner) * col_b.rgb * (0.30 + 0.5 * inside);
	ROUGHNESS = 0.35;
}
"""

const SCREEN_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec4 col_a : source_color = vec4(1.0, 0.2, 0.6, 1.0);
uniform vec4 col_b : source_color = vec4(0.1, 0.9, 1.0, 1.0);
uniform vec4 col_c : source_color = vec4(0.6, 0.3, 1.0, 1.0);
void fragment() {
	float n = 26.0;
	float id = floor(UV.x * n);
	float f = fract(UV.x * n);
	float h = fract(sin(id * 91.7) * 437.5);
	float bar = 0.22 + 0.72 * abs(sin(TIME * (1.8 + h * 3.2) + h * 20.0));
	float on = step(1.0 - UV.y, bar) * step(0.12, f) * step(f, 0.88);
	float seg = step(0.22, fract(UV.y * 16.0));
	vec3 c = mix(col_a.rgb, col_b.rgb, UV.x);
	c = mix(c, col_c.rgb, UV.y * 0.8);
	ALBEDO = c * on * seg * 1.15 + vec3(0.03, 0.0, 0.07);
}
"""

var env: Environment = null
var sky_mat: ProceduralSkyMaterial = null
var floor_mat: ShaderMaterial = null
var screen_mats: Array = []
var key_light: DirectionalLight3D = null
var omni_lights: Array = []
var beams: Array = []       # {pivot, mat, phase}
var pillars: Array = []     # {mat, phase}
var ring_mat: StandardMaterial3D = null
var rich: bool = true

var ca: Color = REALMS["kpop"]["a"]
var cb: Color = REALMS["kpop"]["b"]
var cc: Color = REALMS["kpop"]["c"]
var _target: Dictionary = REALMS["kpop"]
var _sky_top: Color = REALMS["kpop"]["sky_top"]
var _sky_hor: Color = REALMS["kpop"]["sky_hor"]
var _fog: Color = REALMS["kpop"]["fog"]
var _amb: Color = REALMS["kpop"]["amb"]
var _t: float = 0.0


func build(shadows: bool = true, p_rich: bool = true) -> void:
	rich = p_rich
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261221
	_environment()
	_lights(shadows)
	_floor()
	_ring()
	_pillars()
	_screens()
	_beams()
	_torii(Vector3(0, 0, -29.0), 1.0)
	if rich:
		_trees(rng)
		_props(rng)
	add_child(_confetti())
	add_child(_sparkles())
	set_realm("kpop", true)


func set_realm(key: String, instant: bool = false) -> void:
	if not REALMS.has(key):
		return
	_target = REALMS[key]
	if instant:
		ca = _target["a"]
		cb = _target["b"]
		cc = _target["c"]
		_sky_top = _target["sky_top"]
		_sky_hor = _target["sky_hor"]
		_fog = _target["fog"]
		_amb = _target["amb"]
		_apply()


func _process(delta: float) -> void:
	_t += delta
	var k := minf(1.0, 1.8 * delta)
	ca = ca.lerp(_target["a"], k)
	cb = cb.lerp(_target["b"], k)
	cc = cc.lerp(_target["c"], k)
	_sky_top = _sky_top.lerp(_target["sky_top"], k)
	_sky_hor = _sky_hor.lerp(_target["sky_hor"], k)
	_fog = _fog.lerp(_target["fog"], k)
	_amb = _amb.lerp(_target["amb"], k)
	_apply()
	_animate()


func _apply() -> void:
	if floor_mat != null:
		floor_mat.set_shader_parameter("col_a", ca)
		floor_mat.set_shader_parameter("col_b", cb)
		floor_mat.set_shader_parameter("col_c", cc)
	for m in screen_mats:
		m.set_shader_parameter("col_a", ca)
		m.set_shader_parameter("col_b", cb)
		m.set_shader_parameter("col_c", cc)
	if sky_mat != null:
		sky_mat.sky_top_color = _sky_top
		sky_mat.sky_horizon_color = _sky_hor
		sky_mat.ground_horizon_color = _sky_hor.darkened(0.25)
		sky_mat.ground_bottom_color = _sky_top.darkened(0.4)
	if env != null:
		env.fog_light_color = _fog
		env.ambient_light_color = _amb
	if key_light != null:
		key_light.light_color = _amb.lerp(Color.WHITE, 0.45)
	for i in omni_lights.size():
		omni_lights[i].light_color = _pick(i)


func _pick(i: int) -> Color:
	match i % 3:
		0:
			return ca
		1:
			return cb
	return cc


func _animate() -> void:
	var beat := pow(0.5 + 0.5 * sin(_t * 13.2), 4.0)
	for b in beams:
		var pv: Node3D = b["pivot"]
		var ph: float = b["phase"]
		pv.rotation.x = 0.30 + 0.30 * sin(_t * 0.9 + ph)
		pv.rotation.y = b["yaw"] + 0.55 * sin(_t * 0.6 + ph * 1.7)
		var c := _pick(int(floor(_t * 0.5 + ph)) + int(ph))
		var cm: StandardMaterial3D = b["mat"]
		var col: Color = cm.albedo_color
		cm.albedo_color = Color(lerpf(col.r, c.r, 0.08), lerpf(col.g, c.g, 0.08), lerpf(col.b, c.b, 0.08), 0.15 + 0.07 * beat)
	for p in pillars:
		var pm: StandardMaterial3D = p["mat"]
		var c2 := _pick(int(floor(_t * 0.8 + p["phase"])))
		pm.emission = pm.emission.lerp(c2, 0.1)
		pm.emission_energy_multiplier = 1.6 + 1.8 * beat
	if ring_mat != null:
		ring_mat.emission = _pick(int(_t * 0.7)).lerp(Color.WHITE, 0.2 * beat)
		ring_mat.emission_energy_multiplier = 1.4 + 1.6 * beat


# ------------------------------------------------------------------ construction --
func _environment() -> void:
	var we := WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_curve = 0.3
	sky_mat.sun_angle_max = 0.0
	sky_mat.sun_curve = 0.0
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_energy = 0.9
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_density = 0.010
	if rich:
		env.glow_enabled = true
		env.glow_intensity = 0.85
		env.glow_bloom = 0.12
		env.glow_hdr_threshold = 0.95
		env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	we.environment = env
	add_child(we)


func _lights(shadows: bool) -> void:
	key_light = DirectionalLight3D.new()
	key_light.light_energy = 1.0
	key_light.rotation_degrees = Vector3(-55.0, 28.0, 0.0)
	key_light.shadow_enabled = shadows
	key_light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	key_light.directional_shadow_max_distance = 38.0
	key_light.shadow_bias = 0.06
	add_child(key_light)
	for i in 4:
		var a := TAU * float(i) / 4.0 + 0.78
		var ol := OmniLight3D.new()
		ol.light_energy = 1.7
		ol.omni_range = 18.0
		ol.position = Vector3(sin(a) * 15.0, 5.0, cos(a) * 15.0)
		add_child(ol)
		omni_lights.append(ol)


func _floor() -> void:
	var body := StaticBody3D.new()
	body.name = "Ground"
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(170, 170)
	mi.mesh = pm
	var sh := Shader.new()
	sh.code = FLOOR_SHADER
	floor_mat = ShaderMaterial.new()
	floor_mat.shader = sh
	floor_mat.set_shader_parameter("arena_r", ARENA_RADIUS)
	mi.material_override = floor_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(mi)
	add_child(body)


func _ring() -> void:
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = ARENA_RADIUS + 0.2
	tm.outer_radius = ARENA_RADIUS + 0.8
	tm.rings = 56
	tm.ring_segments = 6
	mi.mesh = tm
	mi.scale = Vector3(1, 0.14, 1)
	mi.position = Vector3(0, 0.06, 0)
	ring_mat = StandardMaterial3D.new()
	ring_mat.albedo_color = Color(1, 1, 1)
	ring_mat.emission_enabled = true
	ring_mat.emission = Color(1.0, 0.3, 0.7)
	ring_mat.emission_energy_multiplier = 1.5
	mi.material_override = ring_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _pillars() -> void:
	var count := 14
	for i in count:
		var a := TAU * float(i) / float(count)
		var pos := Vector3(sin(a), 0, cos(a)) * (ARENA_RADIUS + 2.4)
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.06, 0.04, 0.12)
		m.emission_enabled = true
		m.emission = POP[i % POP.size()]
		m.emission_energy_multiplier = 2.0
		var post := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.45, 6.5 + float(i % 3) * 1.6, 0.45)
		post.mesh = bm
		post.material_override = m
		post.position = pos + Vector3(0, bm.size.y * 0.5, 0)
		post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(post)
		var top := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.55
		sm.height = 1.1
		sm.radial_segments = 12
		sm.rings = 6
		top.mesh = sm
		top.material_override = m
		top.position = pos + Vector3(0, bm.size.y + 0.4, 0)
		top.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(top)
		pillars.append({"mat": m, "phase": float(i) * 0.7})


func _screens() -> void:
	var sh := Shader.new()
	sh.code = SCREEN_SHADER
	var specs: Array = [
		[Vector3(0, 10.5, -38.0), 0.0, Vector2(34, 14)],
		[Vector3(-30, 9.0, -26.0), 38.0, Vector2(20, 11)],
		[Vector3(30, 9.0, -26.0), -38.0, Vector2(20, 11)],
	]
	for s in specs:
		var mi := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = s[2]
		mi.mesh = q
		var sm := ShaderMaterial.new()
		sm.shader = sh
		mi.material_override = sm
		mi.position = s[0]
		mi.rotation_degrees = Vector3(0, s[1], 0)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		screen_mats.append(sm)


func _beams() -> void:
	var count := 8
	for i in count:
		var a := TAU * float(i) / float(count) + 0.2
		var pivot := Node3D.new()
		pivot.position = Vector3(sin(a), 0.2, cos(a)) * (ARENA_RADIUS + 3.5)
		add_child(pivot)
		var cm := CylinderMesh.new()
		cm.bottom_radius = 0.12
		cm.top_radius = 2.6
		cm.height = 30.0
		cm.radial_segments = 14
		cm.rings = 1
		var mat := Fx_glow()
		var mi := MeshInstance3D.new()
		mi.mesh = cm
		mi.material_override = mat
		mi.position = Vector3(0, 15.0, 0)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pivot.add_child(mi)
		beams.append({"pivot": pivot, "mat": mat, "phase": float(i) * 0.85, "yaw": a + PI})


func Fx_glow() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(1.0, 0.4, 0.8, 0.15)
	return m


func _neon_mat(col: Color, energy: float = 2.2) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col.darkened(0.5)
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = energy
	return m


func _torii(pos: Vector3, s: float) -> void:
	var pink := _neon_mat(Color(1.0, 0.25, 0.65), 1.6)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.10, 0.05, 0.18)
	var g := Node3D.new()
	g.position = pos
	g.scale = Vector3.ONE * s
	add_child(g)
	for sx in [-3.0, 3.0]:
		var pil := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.32
		cm.bottom_radius = 0.4
		cm.height = 7.0
		cm.radial_segments = 12
		pil.mesh = cm
		pil.material_override = pink
		pil.position = Vector3(sx, 3.5, 0)
		g.add_child(pil)
	var nuki := MeshInstance3D.new()
	var nb := BoxMesh.new()
	nb.size = Vector3(7.4, 0.36, 0.42)
	nuki.mesh = nb
	nuki.material_override = _neon_mat(Color(0.15, 0.9, 1.0), 1.8)
	nuki.position = Vector3(0, 5.3, 0)
	g.add_child(nuki)
	var kasa := MeshInstance3D.new()
	var kb := BoxMesh.new()
	kb.size = Vector3(10.2, 0.5, 0.9)
	kasa.mesh = kb
	kasa.material_override = dark
	kasa.position = Vector3(0, 7.2, 0)
	g.add_child(kasa)
	var cap := MeshInstance3D.new()
	var cb2 := BoxMesh.new()
	cb2.size = Vector3(9.4, 0.3, 0.6)
	cap.mesh = cb2
	cap.material_override = _neon_mat(Color(1.0, 0.9, 0.25), 1.8)
	cap.position = Vector3(0, 6.85, 0)
	g.add_child(cap)


func _tint(node: Node, vivid: Color, rock: bool) -> void:
	for n in node.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var mat = mi.get_active_material(i)
			if not (mat is StandardMaterial3D):
				continue
			var c: Color = mat.albedo_color
			var nm := String(mat.resource_name).to_lower()
			var greenish := c.g > c.r * 1.05 and c.g > c.b * 1.05
			var leaf := greenish or nm.contains("leaf") or nm.contains("leaves") or nm.contains("foliage")
			var m2: StandardMaterial3D = mat.duplicate()
			if leaf:
				m2.albedo_color = vivid
				m2.emission_enabled = true
				m2.emission = vivid
				m2.emission_energy_multiplier = 0.45
			elif rock:
				m2.albedo_color = Color(0.62, 0.50, 0.92)
			else:
				m2.albedo_color = c.lerp(Color(0.55, 0.3, 0.7), 0.35)
			mi.set_surface_override_material(i, m2)


func _scatter(list: Array, count: int, r0: float, r1: float, s0: float, s1: float, rng: RandomNumberGenerator, rock: bool) -> void:
	for i in count:
		var path: String = list[rng.randi() % list.size()]
		if not ResourceLoader.exists(path):
			continue
		var n: Node3D = (load(path) as PackedScene).instantiate()
		var a := rng.randf() * TAU
		var r := rng.randf_range(r0, r1)
		n.position = Vector3(sin(a) * r, 0, cos(a) * r)
		if n.position.z < -24.0 and absf(n.position.x) < 8.0:
			n.position.x += 12.0
		n.rotation.y = rng.randf() * TAU
		n.scale = Vector3.ONE * rng.randf_range(s0, s1)
		add_child(n)
		_tint(n, POP[rng.randi() % POP.size()], rock)


func _trees(rng: RandomNumberGenerator) -> void:
	_scatter(TREES, 22, ARENA_RADIUS + 6.0, ARENA_RADIUS + 22.0, 3.2, 5.0, rng, false)


func _props(rng: RandomNumberGenerator) -> void:
	_scatter(ROCKS, 12, ARENA_RADIUS + 4.0, ARENA_RADIUS + 18.0, 2.0, 3.4, rng, true)
	_scatter(SMALL, 36, ARENA_RADIUS - 2.0, ARENA_RADIUS + 12.0, 1.5, 2.8, rng, false)


func _vivid_ramp() -> Gradient:
	var g := Gradient.new()
	var cols := PackedColorArray()
	for c in POP:
		cols.append(c)
	var offs := PackedFloat32Array()
	for i in cols.size():
		offs.append(float(i) / float(cols.size() - 1))
	g.offsets = offs
	g.colors = cols
	return g


func _confetti() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "Confetti"
	p.amount = 180
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(32, 0.5, 32)
	p.direction = Vector3(0.2, -1.0, 0.1)
	p.spread = 20.0
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 2.2
	p.gravity = Vector3(0.3, -0.8, 0.1)
	p.angular_velocity_min = -240.0
	p.angular_velocity_max = 240.0
	p.color_initial_ramp = _vivid_ramp()
	var q := QuadMesh.new()
	q.size = Vector2(0.2, 0.3)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	q.material = m
	p.mesh = q
	p.position = Vector3(0, 14, 0)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p


func _sparkles() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "Sparkles"
	p.amount = 90
	p.lifetime = 4.0
	p.preprocess = 4.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(24, 0.2, 24)
	p.direction = Vector3.UP
	p.spread = 12.0
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 2.6
	p.gravity = Vector3(0, 0.3, 0)
	p.color_initial_ramp = _vivid_ramp()
	var sm := SphereMesh.new()
	sm.radius = 0.06
	sm.height = 0.12
	sm.radial_segments = 6
	sm.rings = 3
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.material = m
	p.mesh = sm
	p.position = Vector3(0, 0.1, 0)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p

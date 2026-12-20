extends Node3D

const TILE_SIZE := 2200.0
const SAVE_PATH := "user://demons_profile.cfg"

var player: CharacterBody3D
var enemy: CharacterBody3D
var hp_label: Label
var state_label: Label
var objective_label: Label
var transform_button: Button
var move := {"forward": false, "back": false, "left": false, "right": false}
var health := 100.0
var energy := 100.0
var enemy_hp := 100.0
var awakened := false
var speed := 7.0
var attack_lock := 0.0
var ability_lock := 0.0
var defeated := false

func _ready() -> void:
	environment_setup()
	world_setup()
	player_setup()
	enemy_setup()
	hud_setup()
	load_save()
	refresh_hud()

func material(color: Color, metal := 0.0, rough := 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metal
	m.roughness = rough
	return m

func environment_setup() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.025, 0.07, 0.14)
	sky_mat.sky_horizon_color = Color(0.45, 0.24, 0.18)
	sky_mat.ground_bottom_color = Color(0.025, 0.02, 0.035)
	sky_mat.ground_horizon_color = Color(0.18, 0.11, 0.12)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.42, 0.48, 0.62)
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.3
	add_child(sun)

func world_setup() -> void:
	var floor := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(TILE_SIZE, TILE_SIZE)
	plane.subdivide_width = 48
	plane.subdivide_depth = 48
	floor.mesh = plane
	floor.material_override = material(Color(0.19, 0.23, 0.17))
	floor.position.y = -0.2
	add_child(floor)
	var body := StaticBody3D.new()
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(TILE_SIZE, 1, TILE_SIZE)
	shape_node.shape = shape
	shape_node.position.y = -0.7
	body.add_child(shape_node)
	add_child(body)
	var rng := RandomNumberGenerator.new()
	rng.seed = 731942
	for i in range(150):
		var p := Vector3(rng.randf_range(-950, 950), 0, rng.randf_range(-950, 950))
		if Vector2(p.x, p.z).length() > 20:
			spawn_rock(p, rng.randf_range(0.8, 3.0), rng)
	for i in range(190):
		var p := Vector3(rng.randf_range(-1000, 1000), 0, rng.randf_range(-1000, 1000))
		if Vector2(p.x, p.z).length() > 22:
			spawn_plant(p, rng)
	spawn_ruin(Vector3(-32, 0, -45))
	spawn_ruin(Vector3(48, 0, -105))
	spawn_beacon(Vector3(0, 0, -75))

func spawn_rock(pos: Vector3, s: float, rng: RandomNumberGenerator) -> void:
	var rock := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 1
	mesh.height = 1.7
	rock.mesh = mesh
	rock.position = pos + Vector3(0, s * 0.35, 0)
	rock.scale = Vector3(s * 1.2, s * 0.7, s)
	rock.rotation_degrees = Vector3(rng.randf_range(-20,20), rng.randf_range(0,360), rng.randf_range(-15,15))
	rock.material_override = material(Color(0.18,0.2,0.23),0.12,0.92)
	add_child(rock)

func spawn_plant(pos: Vector3, rng: RandomNumberGenerator) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rng.randf_range(0, TAU)
	var stem := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 0.06
	sm.bottom_radius = 0.18
	sm.height = rng.randf_range(1.3, 3.0)
	stem.mesh = sm
	stem.position.y = sm.height * 0.5
	stem.material_override = material(Color(0.16,0.25,0.18))
	root.add_child(stem)
	for j in range(3):
		var leaf := MeshInstance3D.new()
		var lm := SphereMesh.new()
		lm.radius = 0.42
		lm.height = 0.28
		leaf.mesh = lm
		leaf.scale = Vector3(1,0.5,1.7)
		leaf.position = Vector3(0, sm.height * (0.45 + j * 0.17), 0.35)
		leaf.rotation_degrees.z = -22 - j * 12
		leaf.material_override = material(Color(0.28,0.42 + rng.randf_range(-0.08,0.08),0.24))
		root.add_child(leaf)
	add_child(root)

func spawn_ruin(pos: Vector3) -> void:
	var base := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 5
	bm.bottom_radius = 6
	bm.height = 5
	base.mesh = bm
	base.position = pos + Vector3(0,2.5,0)
	base.material_override = material(Color(0.16,0.17,0.2),0.25,0.76)
	add_child(base)
	for i in range(4):
		var pillar := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.55
		pm.bottom_radius = 0.8
		pm.height = 8
		pillar.mesh = pm
		var a := TAU * float(i) / 4.0
		pillar.position = pos + Vector3(cos(a)*5,4,sin(a)*5)
		pillar.material_override = material(Color(0.25,0.24,0.26),0.3,0.7)
		add_child(pillar)

func spawn_beacon(pos: Vector3) -> void:
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 2.2
	tm.outer_radius = 2.55
	ring.mesh = tm
	ring.position = pos + Vector3(0,4,0)
	ring.rotation_degrees.x = 90
	ring.material_override = material(Color(0.85,0.15,0.2),0.55,0.25)
	add_child(ring)
	var glow := OmniLight3D.new()
	glow.position = pos + Vector3(0,5,0)
	glow.light_color = Color(1,0.12,0.18)
	glow.light_energy = 3
	glow.omni_range = 18
	add_child(glow)

func player_setup() -> void:
	player = CharacterBody3D.new()
	player.name = "Sovereign"
	player.position = Vector3(0,2,12)
	var col := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.55
	capsule.height = 2.4
	col.shape = capsule
	col.position.y = 1.2
	player.add_child(col)
	var visual := Node3D.new()
	visual.name = "Visual"
	player.add_child(visual)
	build_hero_mesh(visual)
	add_child(player)
	var pivot := Node3D.new()
	pivot.position = Vector3(0,2.1,0)
	player.add_child(pivot)
	var cam := Camera3D.new()
	cam.position = Vector3(0,3.5,8.5)
	cam.rotation_degrees.x = -17
	cam.current = true
	pivot.add_child(cam)

func build_hero_mesh(parent: Node3D) -> void:
	var dark := material(Color(0.12,0.13,0.17),0.62,0.35)
	var steel := material(Color(0.32,0.34,0.4),0.72,0.28)
	var red := material(Color(0.55,0.045,0.08),0.25,0.35)
	var skin := material(Color(0.32,0.22,0.2))
	add_capsule(parent,Vector3(0,1.38,0),Vector3(0.72,0.95,0.42),dark)
	add_sphere(parent,Vector3(0,1.55,-0.28),Vector3(0.62,0.58,0.18),steel)
	add_sphere(parent,Vector3(0,2.35,0),Vector3(0.38,0.46,0.36),skin)
	add_sphere(parent,Vector3(0,2.55,-0.04),Vector3(0.48,0.34,0.43),dark)
	for side in [-1.0,1.0]:
		add_capsule(parent,Vector3(side*0.57,1.5,0),Vector3(0.22,0.72,0.22),steel)
		add_capsule(parent,Vector3(side*0.23,0.55,0),Vector3(0.25,0.72,0.28),dark)
		add_cone(parent,Vector3(side*0.29,2.82,0.02),Vector3(0.12,0.52,0.12),red,Vector3(0,0,side*-26))
		add_sphere(parent,Vector3(side*0.16,2.37,-0.32),Vector3(0.07,0.045,0.04),red)
	add_capsule(parent,Vector3(0,1.15,0.28),Vector3(0.75,1.0,0.12),dark)

func add_capsule(p: Node3D, pos: Vector3, size: Vector3, mat: Material) -> void:
	var node := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.8
	node.mesh = mesh
	node.position = pos
	node.scale = size
	node.material_override = mat
	p.add_child(node)

func add_sphere(p: Node3D, pos: Vector3, size: Vector3, mat: Material) -> void:
	var node := MeshInstance3D.new()
	node.mesh = SphereMesh.new()
	node.position = pos
	node.scale = size
	node.material_override = mat
	p.add_child(node)

func add_cone(p: Node3D, pos: Vector3, size: Vector3, mat: Material, rot: Vector3) -> void:
	var node := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0
	mesh.bottom_radius = 0.5
	mesh.height = 1.8
	node.mesh = mesh
	node.position = pos
	node.scale = size
	node.rotation_degrees = rot
	node.material_override = mat
	p.add_child(node)

func enemy_setup() -> void:
	enemy = CharacterBody3D.new()
	enemy.name = "VoidStalker"
	enemy.position = Vector3(0,0,-28)
	var col := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.8
	shape.height = 2.8
	col.shape = shape
	col.position.y = 1.4
	enemy.add_child(col)
	var body := MeshInstance3D.new()
	var bm := SphereMesh.new()
	bm.radius = 1
	bm.height = 2.5
	body.mesh = bm
	body.position.y = 1.4
	body.scale = Vector3(0.9,1.35,0.8)
	body.material_override = material(Color(0.055,0.045,0.09),0.55,0.28)
	enemy.add_child(body)
	for i in range(3):
		var spike := MeshInstance3D.new()
		var sm := CylinderMesh.new()
		sm.top_radius = 0
		sm.bottom_radius = 0.25
		sm.height = 1
		spike.mesh = sm
		spike.position = Vector3((i-1)*0.45,2.55,0.1)
		spike.rotation_degrees.z = (i-1)*18
		spike.material_override = material(Color(0.32,0.045,0.1),0.3,0.3)
		enemy.add_child(spike)
	add_child(enemy)

func hud_setup() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18,16)
	panel.custom_minimum_size = Vector2(330,100)
	layer.add_child(panel)
	var vbox := VBoxContainer.new()
	panel.add_child(vbox)
	hp_label = Label.new()
	hp_label.add_theme_font_size_override("font_size",19)
	vbox.add_child(hp_label)
	state_label = Label.new()
	state_label.add_theme_font_size_override("font_size",16)
	vbox.add_child(state_label)
	objective_label = Label.new()
	objective_label.text = "OBJECTIF • Approche le signal rouge"
	objective_label.add_theme_font_size_override("font_size",18)
	objective_label.position = Vector2(18,128)
	layer.add_child(objective_label)
	var row := HBoxContainer.new()
	row.anchor_left = 0.5
	row.anchor_right = 0.5
	row.anchor_top = 1.0
	row.anchor_bottom = 1.0
	row.offset_left = -350
	row.offset_right = 350
	row.offset_top = -92
	row.offset_bottom = -14
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation",7)
	layer.add_child(row)
	add_move_button(row,"◀","left")
	add_move_button(row,"▲","forward")
	add_move_button(row,"▼","back")
	add_move_button(row,"▶","right")
	add_action_button(row,"ATTAQUE",attack)
	add_action_button(row,"ÉCLAT",ability)
	transform_button = add_action_button(row,"ÉVEIL",toggle_awaken)

func add_move_button(parent: HBoxContainer, text_value: String, key: String) -> void:
	var b := Button.new()
	b.text = text_value
	b.custom_minimum_size = Vector2(52,58)
	b.button_down.connect(func(): move[key] = true)
	b.button_up.connect(func(): move[key] = false)
	parent.add_child(b)

func add_action_button(parent: HBoxContainer, caption: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = caption
	b.custom_minimum_size = Vector2(82,58)
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func _physics_process(delta: float) -> void:
	if defeated:
		return
	attack_lock = maxf(0,attack_lock-delta)
	ability_lock = maxf(0,ability_lock-delta)
	energy = minf(100,energy+delta*(5 if awakened else 8))
	var direction := Vector3.ZERO
	if move.forward: direction.z -= 1
	if move.back: direction.z += 1
	if move.left: direction.x -= 1
	if move.right: direction.x += 1
	if direction.length() > 0:
		direction = direction.normalized()
		var world_dir := player.global_transform.basis * direction
		player.velocity.x = world_dir.x * speed
		player.velocity.z = world_dir.z * speed
		player.rotation.y = lerp_angle(player.rotation.y,atan2(-world_dir.x,-world_dir.z),delta*9)
	else:
		player.velocity.x = move_toward(player.velocity.x,0,speed*5*delta)
		player.velocity.z = move_toward(player.velocity.z,0,speed*5*delta)
	player.velocity.y -= 18*delta
	player.move_and_slide()
	update_enemy(delta)
	refresh_hud()

func update_enemy(delta: float) -> void:
	if enemy_hp <= 0: return
	var offset := player.global_position-enemy.global_position
	var distance := offset.length()
	if distance > 3.2 and distance < 34:
		var d := offset.normalized()
		enemy.velocity.x = d.x*2.7
		enemy.velocity.z = d.z*2.7
		enemy.rotation.y = atan2(-d.x,-d.z)
	else:
		enemy.velocity.x = move_toward(enemy.velocity.x,0,5*delta)
		enemy.velocity.z = move_toward(enemy.velocity.z,0,5*delta)
	enemy.velocity.y -= 18*delta
	enemy.move_and_slide()
	if distance < 2.8 and randf() < delta*0.45:
		health = maxf(0,health-(7 if not awakened else 4))
		if health <= 0:
			defeated = true
			objective_label.text = "SIGNAL PERDU • Relance l'application"

func attack() -> void:
	if attack_lock > 0: return
	attack_lock = 0.55
	if enemy_hp > 0 and player.global_position.distance_to(enemy.global_position) < (5.2 if awakened else 4.2):
		enemy_hp = maxf(0,enemy_hp-(24 if awakened else 15))
		if enemy_hp <= 0: objective_label.text = "OBJECTIF TERMINÉ • Gardien vaincu"

func ability() -> void:
	if ability_lock > 0 or energy < 25: return
	ability_lock = 4
	energy -= 25
	if enemy_hp > 0 and player.global_position.distance_to(enemy.global_position) < 14:
		enemy_hp = maxf(0,enemy_hp-(38 if awakened else 27))
		if enemy_hp <= 0: objective_label.text = "OBJECTIF TERMINÉ • Gardien vaincu"

func toggle_awaken() -> void:
	if awakened:
		awakened = false
		speed = 7
	else:
		if energy < 35: return
		awakened = true
		energy -= 35
		speed = 9.5
		var visual := player.get_node("Visual")
		for part in visual.get_children():
			if part is MeshInstance3D:
				var mat := part.material_override as StandardMaterial3D
				if mat:
					mat.emission_enabled = true
					mat.emission = Color(0.35,0.015,0.045)
					mat.emission_energy_multiplier = 0.45
	transform_button.text = "SCELLER" if awakened else "ÉVEIL"
	refresh_hud()

func refresh_hud() -> void:
	if hp_label == null: return
	hp_label.text = "VITALITÉ %d  •  ÉNERGIE %d" % [int(health),int(energy)]
	state_label.text = "FORME %s  •  GARDIEN %d%%" % ["SOUVERAIN" if awakened else "HUMAINE",int(enemy_hp)]
	if enemy_hp <= 0: objective_label.text = "SIGNAL SÉCURISÉ • Exploration libre"

func load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		awakened = bool(cfg.get_value("profile","awakening_seen",false))

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		var cfg := ConfigFile.new()
		cfg.set_value("profile","awakening_seen",awakened)
		cfg.save(SAVE_PATH)

extends Node3D
## Projectile (balle, orbe ténébreux, pluie d'éclipse). Avant = vitesse.

const Fx = preload("res://scripts/fx.gd")

var vel: Vector3 = Vector3.ZERO
var damage: float = 8.0
var team: String = "player"   # "player" ou "enemy"
var life: float = 2.0
var radius: float = 0.35
var aoe: float = 0.0           # >0 : explosion de zone au contact / au sol
var pierce: int = 0
var col: Color = Color.WHITE
var arena = null
var source = null
var _hit_ids: Dictionary = {}


func setup(p_arena, p_team: String, pos: Vector3, p_vel: Vector3, p_damage: float, p_col: Color, size: float = 0.13) -> void:
	arena = p_arena
	team = p_team
	vel = p_vel
	damage = p_damage
	col = p_col
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = size
	sm.height = size * 2.0
	sm.radial_segments = 8
	sm.rings = 4
	mi.mesh = sm
	mi.scale = Vector3(1, 1, 3.2)
	mi.material_override = Fx.glow_mat(col, 1.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	arena.add_child(self)
	global_position = pos
	if vel.length() > 0.1:
		var tgt := pos + vel
		if absf(vel.normalized().dot(Vector3.UP)) < 0.98:
			look_at(tgt, Vector3.UP)


func _physics_process(delta: float) -> void:
	global_position += vel * delta
	life -= delta
	if life <= 0.0:
		queue_free()
		return
	if aoe > 0.0 and global_position.y <= 0.25:
		_explode()
		return
	if global_position.y < -1.0:
		queue_free()
		return
	if team == "player":
		for e in get_tree().get_nodes_in_group("enemy"):
			if e.dead or _hit_ids.has(e.get_instance_id()):
				continue
			var d: float = Vector2(e.global_position.x - global_position.x, e.global_position.z - global_position.z).length()
			if d < e.radius + radius:
				var y_rel: float = global_position.y - e.global_position.y
				if y_rel < -0.2 or y_rel > e.height + 0.3:
					continue
				if aoe > 0.0:
					_explode()
					return
				_hit_ids[e.get_instance_id()] = true
				source.hit_enemy(e, damage, 2.0)
				Fx.burst(arena, global_position, col, 8, 4.0, 0.3)
				if pierce <= 0:
					queue_free()
					return
				pierce -= 1
	else:
		var p = arena.player
		if p != null and not p.dead:
			var d2: float = Vector2(p.global_position.x - global_position.x, p.global_position.z - global_position.z).length()
			if d2 < 0.55 + radius and global_position.y < 2.2:
				p.take_damage(damage, global_position - vel.normalized())
				Fx.burst(arena, global_position, col, 8, 4.0, 0.3)
				queue_free()


func _explode() -> void:
	var pos := Vector3(global_position.x, 0.1, global_position.z)
	Fx.ring(arena, pos + Vector3(0, 0.05, 0), aoe, col, 0.35)
	Fx.orb(arena, pos + Vector3(0, 0.6, 0), aoe * 0.35, col, 0.25)
	Sfx.play("explosion_02", -10.0, randf_range(1.0, 1.3))
	if team == "player" and source != null:
		for e in get_tree().get_nodes_in_group("enemy"):
			if e.dead:
				continue
			var d: float = Vector2(e.global_position.x - pos.x, e.global_position.z - pos.z).length()
			if d < aoe + e.radius:
				source.hit_enemy(e, damage, 3.0)
	queue_free()

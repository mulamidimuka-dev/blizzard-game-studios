extends Node
## Captures d'écran (CI avec rendu logiciel) pour vérifier les armes, la tenue K-pop, les boss et les décors.

const EnemyScript = preload("res://scripts/enemy.gd")
var out_dir: String = "previews"
var shots: int = 0


func _ready() -> void:
	var d := OS.get_environment("PREVIEW_DIR")
	if d != "":
		out_dir = d
	DirAccess.make_dir_recursive_absolute(out_dir)
	call_deferred("_run")


func _wait_s(t: float) -> void:
	await get_tree().create_timer(t).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := "%s/%02d_%s.png" % [out_dir, shots, name]
	shots += 1
	var err := img.save_png(path)
	print("PREVIEW: ", path, " err=", err, " size=", img.get_size())


func _cam(arena, pos: Vector3, look: Vector3) -> void:
	arena.cam_free = true
	arena.cam.position = pos
	arena.cam.look_at(look, Vector3.UP)


func _run() -> void:
	# 1) menu
	var menu: Node = (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	add_child(menu)
	await _wait_s(2.5)
	await _shot("menu")
	menu._show("roster")
	await _wait_s(0.6)
	await _shot("roster")
	menu.queue_free()
	await _wait_s(0.3)
	# 2) arène
	var arena: Node3D = (load("res://scenes/arena.tscn") as PackedScene).instantiate()
	add_child(arena)
	await _wait_s(1.0)
	var p = arena.player
	p.max_hp = 1.0e9
	p.hp = 1.0e9
	p.enabled_input = false
	arena.hud.enabled = false
	arena._queue.clear()
	arena.phase = "between"
	arena._phase_t = 9999.0
	# gros plans armes
	for w in 3:
		p.weapon = w
		p.fighter.set_weapon(w)
		await _wait_s(0.5)
		_cam(arena, p.global_position + Vector3(1.4, 1.5, 2.2), p.global_position + Vector3(0.0, 1.2, 0.0))
		await _wait_s(0.5)
		await _shot("hero_close_weapon%d" % w)
	_cam(arena, p.global_position + Vector3(-1.5, 1.6, 2.4), p.global_position + Vector3(0.0, 1.5, 0.0))
	await _wait_s(0.3)
	await _shot("hero_kpop_head")
	# vue de jeu avec ennemis de chaque royaume
	var realms := {"demon": ["shade", "imp", "demon_girl", "red_demon", "oni"],
		"monster": ["skeleton", "skel_mage", "eyeball", "ratman", "fire_elem", "vampire", "golem"],
		"alien": ["grey", "drone", "racer", "pod", "mech"]}
	for r in realms.keys():
		for e in get_tree().get_nodes_in_group("enemy"):
			e.queue_free()
		await _wait_s(0.2)
		arena.stage.set_realm(r)
		var list: Array = realms[r]
		for i in list.size():
			var a := -0.9 + 1.8 * float(i) / float(maxi(1, list.size() - 1))
			var e = arena.spawn_enemy(list[i], Vector3(sin(a) * 8.0, 0, -4.0 - cos(a) * 6.0))
			e.state = "stagger"
			e.state_t = 9999.0
		arena.cam_free = false
		p.global_position = Vector3(0, 0, 6)
		await _wait_s(2.5)
		await _shot("game_" + r)
	# boss
	for b in ["demon_lord", "lich", "dragon", "mothership"]:
		for e in get_tree().get_nodes_in_group("enemy"):
			e.queue_free()
		await _wait_s(0.2)
		var def: Dictionary = EnemyScript.KINDS[b]
		var e = arena.spawn_enemy(b, Vector3(0, 0, -4))
		e.state = "stagger"
		e.state_t = 9999.0
		arena.stage.set_realm("demon" if b == "demon_lord" else ("monster" if b == "lich" else ("kpop" if b == "dragon" else "alien")))
		_cam(arena, Vector3(0, 6.0, 12.0), Vector3(0, float(def["h"]) * 0.5, -4.0))
		await _wait_s(1.8)
		await _shot("boss_" + b)
	# effets : ultime + Binbun
	for e in get_tree().get_nodes_in_group("enemy"):
		e.queue_free()
	arena.cam_free = false
	p.global_position = Vector3(0, 0, 4)
	p.soul = 100.0
	p.do_swap(0)
	await _wait_s(0.3)
	p.do_ult()
	await _wait_s(0.9)
	await _shot("ult_moonfall")
	print("PREVIEW_DONE")
	get_tree().quit()

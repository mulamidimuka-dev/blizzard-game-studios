extends Node
## Test de fumée (CI, sans rendu) : charge l'arène, fait apparaître tous les ennemis,
## exerce toutes les armes / techniques, construit les 45 personnages, vérifie les animations.

const EnemyScript = preload("res://scripts/enemy.gd")
const FighterScript = preload("res://scripts/fighter.gd")
const NEEDED_ANIMS: Array = ["Idle_Loop", "Walk_Loop", "Jog_Fwd_Loop", "Sprint_Loop", "Roll", "Hit_Chest", "Death01",
	"Zombie_Walk_Fwd_Loop", "Zombie_Scratch", "Punch_Jab", "Melee_Hook", "Dance_Loop", "Sword_Regular_A", "Sword_Regular_B",
	"Sword_Regular_C", "Sword_Regular_Combo", "Sword_Heavy_Combo", "Sword_Dash", "Pistol_Idle_Loop", "Pistol_Shoot",
	"Pistol_Reload", "Spell_Simple_Shoot", "Sword_Idle"]
var failures: int = 0


func _ready() -> void:
	call_deferred("_run")


func _wait(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _check(cond: bool, msg: String) -> void:
	if not cond:
		failures += 1
		print("SMOKE_FAIL: ", msg)


func _run() -> void:
	var lib: AnimationLibrary = Game.base_library()
	for a in NEEDED_ANIMS:
		_check(lib.has_animation(a), "animation manquante " + a)
	print("SMOKE: %d animations en bibliothèque" % lib.get_animation_list().size())
	# 45 personnages
	for id in range(1, Game.character_count() + 1):
		var cd: Dictionary = Game.character(id)
		var f = FighterScript.new()
		add_child(f)
		f.build("hero", Color.html(cd["color"]), cd["gender"] == "f")
		_check(f.skeleton != null, "squelette absent pour %d" % id)
		f.queue_free()
		if id % 9 == 0:
			await _wait(1)
	print("SMOKE: 45 personnages construits")
	# arène
	var arena: Node3D = (load("res://scenes/arena.tscn") as PackedScene).instantiate()
	add_child(arena)
	await _wait(10)
	var p = arena.player
	_check(p != null, "joueur absent")
	p.max_hp = 1.0e9
	p.hp = 1.0e9
	# tous les ennemis
	var i := 0
	for k in EnemyScript.KINDS.keys():
		var a := TAU * float(i) / float(EnemyScript.KINDS.size())
		var e = arena.spawn_enemy(k, Vector3(sin(a), 0, cos(a)) * 12.0)
		_check(e != null, "ennemi " + k)
		i += 1
	await _wait(30)
	# armes, techniques, éveil, ultime, esquive
	p.soul = 100.0
	for w in 3:
		p.do_swap(w)
		await _wait(5)
		for n in 4:
			p.do_attack()
			await _wait(14)
		p.do_skill()
		await _wait(30)
		p.soul = 100.0
		p.do_awaken()
		await _wait(40)
		p.soul = 100.0
		p.do_ult()
		await _wait(70)
		p.do_dodge()
		await _wait(20)
	await _wait(120)
	_check(arena.enemies_alive() >= 0, "boucle ennemis")
	# toutes les vagues : on tue tout et on avance
	for n in arena.WAVES.size():
		for e in get_tree().get_nodes_in_group("enemy"):
			if not e.dead:
				e.take_damage(1.0e7, p.global_position, 1.0, true)
		arena._queue.clear()
		await _wait(8)
	await _wait(60)
	print("SMOKE: vague atteinte %d, score %d" % [arena.wave, arena.score])
	if failures == 0:
		print("SMOKE_OK")
	else:
		print("SMOKE_FAILED %d" % failures)
	get_tree().quit(0 if failures == 0 else 1)

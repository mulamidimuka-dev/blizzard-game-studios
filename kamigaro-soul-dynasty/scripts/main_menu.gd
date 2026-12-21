extends Node3D
## Menu principal : idole qui danse, choix parmi 45 personnages, arme de départ, crédits.

const FighterScript = preload("res://scripts/fighter.gd")
const StageScript = preload("res://scripts/stage.gd")
const UI = preload("res://scripts/ui.gd")

const WEAPON_NAMES: Array = ["KATANA", "KUROHANE", "ŌKATANA"]
const REALM_CYCLE: Array = ["kpop", "demon", "monster", "alien"]
const CREDITS := """MOTEUR
Godot Engine 4 (licence MIT) — godotengine.org

PERSONNAGES & ANIMATIONS (CC0)
Quaternius — Universal Base Characters, Superhero Characters, Universal Animation Library 1 & 2 — quaternius.com

DÉCORS, ARMES & INTERFACE (CC0)
Kenney — Nature Kit, Blaster Kit, Game UI, Fonts — kenney.nl

ICÔNES (CC BY 3.0)
game-icons.net — Lorc, Delapouite, John Colburn, Felbrigg, Sbed et contributeurs

EFFETS SPÉCIAUX
Binbun VFX — Magic Projectiles

MONSTRES, DÉMONS & EXTRATERRESTRES
Packs de créatures fournis par Blizzard Game Studio (bibliothèque BGS Assets)

MUSIQUES & SONS
Bibliothèque audio de Blizzard Game Studio — Game Jam Audio Kit (CC0)

KAMIGARØ: SOUL DYNASTY
Un jeu Blizzard Game Studio
ONE SOUL. THREE WEAPONS. INFINITE AWAKENINGS."""

var stage = null
var cam: Camera3D = null
var hero = null
var ui: CanvasLayer = null
var main_box: Control = null
var roster_box: Control = null
var credits_box: Control = null
var title_label: Label = null
var char_btn: Button = null
var weapon_btn: Button = null
var quality_btn: Button = null
var info_name: Label = null
var info_body: Label = null
var info_weapons: Label = null
var record_label: Label = null

var _t: float = 0.0
var _realm_i: int = 0
var _realm_t: float = 0.0


func _ready() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	stage = StageScript.new()
	stage.name = "Stage"
	add_child(stage)
	stage.build(Game.shadows_on, Game.shadows_on)
	cam = Camera3D.new()
	cam.fov = 48.0
	add_child(cam)
	cam.current = true
	cam.position = Vector3(0.3, 1.55, 4.6)
	cam.look_at(Vector3(-1.4, 1.1, 0.0), Vector3.UP)
	_build_hero()
	_build_ui()
	_show("main")
	Sfx.play_music("menu_crown_from_ash", -6.0)


func _build_hero() -> void:
	if hero != null:
		hero.queue_free()
	var cd: Dictionary = Game.character(Game.selected_id)
	hero = FighterScript.new()
	hero.name = "Hero"
	add_child(hero)
	hero.build("hero", Color.html(cd["color"]), cd["gender"] == "f")
	hero.set_weapon(Game.start_weapon)
	hero.play("Dance_Loop", 1.0, 0.0)


func _process(delta: float) -> void:
	_t += delta
	if hero != null:
		hero.rotation.y += delta * 0.55
	_realm_t += delta
	if _realm_t > 6.0:
		_realm_t = 0.0
		_realm_i = (_realm_i + 1) % REALM_CYCLE.size()
		stage.set_realm(REALM_CYCLE[_realm_i])
	if title_label != null:
		var c := Color.from_hsv(fmod(_t * 0.12, 1.0), 0.55, 1.0)
		title_label.add_theme_color_override("font_color", c)


# ------------------------------------------------------------------ interface --
func _build_ui() -> void:
	ui = CanvasLayer.new()
	ui.layer = 5
	add_child(ui)
	_build_main()
	_build_roster()
	_build_credits()


func _show(which: String) -> void:
	main_box.visible = which == "main"
	roster_box.visible = which == "roster"
	credits_box.visible = which == "credits"
	hero.visible = which != "credits"
	if which == "main":
		_refresh_main()


func _build_main() -> void:
	main_box = Control.new()
	UI.full_rect(main_box)
	ui.add_child(main_box)
	var v := VBoxContainer.new()
	v.position = Vector2(54, 26)
	v.custom_minimum_size = Vector2(500, 0)
	v.add_theme_constant_override("separation", 10)
	main_box.add_child(v)
	title_label = UI.label("KAMIGARØ", 104, Color(1.0, 0.4, 0.8))
	v.add_child(title_label)
	v.add_child(UI.label("SOUL DYNASTY", 46, Color(0.2, 0.95, 1.0)))
	v.add_child(UI.label("ONE SOUL. THREE WEAPONS. INFINITE AWAKENINGS.", 17, Color(1.0, 0.9, 0.5)))
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 8)
	v.add_child(sp)
	var play := UI.button("▶  JOUER", 36, Color(1.0, 0.25, 0.65))
	play.custom_minimum_size = Vector2(460, 76)
	play.pressed.connect(func(): Game.go("res://scenes/arena.tscn"))
	v.add_child(play)
	char_btn = UI.button("", 26, Color(0.15, 0.9, 1.0))
	char_btn.pressed.connect(func(): _show("roster"))
	v.add_child(char_btn)
	weapon_btn = UI.button("", 26, Color(0.7, 0.4, 1.0))
	weapon_btn.pressed.connect(_cycle_weapon)
	v.add_child(weapon_btn)
	quality_btn = UI.button("", 24, Color(1.0, 0.85, 0.3))
	quality_btn.pressed.connect(_toggle_quality)
	v.add_child(quality_btn)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	var cr := UI.button("CRÉDITS", 22, Color(0.6, 0.6, 0.9))
	cr.custom_minimum_size = Vector2(225, 56)
	cr.pressed.connect(func(): _show("credits"))
	row.add_child(cr)
	var qt := UI.button("QUITTER", 22, Color(0.6, 0.6, 0.9))
	qt.custom_minimum_size = Vector2(225, 56)
	qt.pressed.connect(func(): get_tree().quit())
	row.add_child(qt)
	record_label = UI.label("", 20, Color(1, 1, 1, 0.85))
	record_label.position = Vector2(54, 672)
	main_box.add_child(record_label)
	var hint := UI.label("12 vagues · démons, monstres, aliens · 4 boss", 18, Color(1, 1, 1, 0.8), HORIZONTAL_ALIGNMENT_RIGHT)
	hint.position = Vector2(700, 676)
	hint.custom_minimum_size = Vector2(540, 0)
	main_box.add_child(hint)


func _refresh_main() -> void:
	var cd: Dictionary = Game.character(Game.selected_id)
	char_btn.text = "PERSONNAGE : %s" % String(cd["name"]).to_upper()
	weapon_btn.text = "ARME : %s" % WEAPON_NAMES[Game.start_weapon]
	quality_btn.text = "QUALITÉ : %s" % ("HAUTE" if Game.shadows_on else "ÉCONOMIE")
	record_label.text = "Record : %d   ·   Meilleure vague : %d" % [Game.best_score, Game.best_wave]


func _cycle_weapon() -> void:
	Game.start_weapon = (Game.start_weapon + 1) % 3
	hero.set_weapon(Game.start_weapon)
	Sfx.play("unlock", -8.0)
	_refresh_main()


func _toggle_quality() -> void:
	Game.shadows_on = not Game.shadows_on
	Game.save_game()
	Game.go("res://scenes/main_menu.tscn")


func _build_roster() -> void:
	roster_box = Control.new()
	UI.full_rect(roster_box)
	ui.add_child(roster_box)
	var pan := UI.panel(Color(0.15, 0.9, 1.0))
	pan.position = Vector2(24, 24)
	pan.custom_minimum_size = Vector2(560, 672)
	pan.size = Vector2(560, 672)
	roster_box.add_child(pan)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	pan.add_child(v)
	v.add_child(UI.label("45 GUERRIERS — CHOISIS TON ÂME", 24, Color(1.0, 0.85, 0.35)))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(520, 540)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	list.custom_minimum_size = Vector2(500, 0)
	sc.add_child(list)
	for grp in ["BGS", "SAMURAI", "DIMENSION"]:
		list.add_child(UI.label(String(Game.GROUP_LABEL[grp]), 22, Color(1.0, 0.4, 0.8)))
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		list.add_child(grid)
		for i in range(1, Game.character_count() + 1):
			var cd: Dictionary = Game.character(i)
			if cd["group"] != grp:
				continue
			var b := UI.button("%s" % cd["name"], 20, Color.html(cd["color"]).lightened(0.15))
			b.custom_minimum_size = Vector2(240, 52)
			b.clip_text = true
			var id := i
			b.pressed.connect(func(): _select(id))
			grid.add_child(b)
	var back := UI.button("◀ RETOUR", 24, Color(1.0, 0.3, 0.7))
	back.pressed.connect(func(): _show("main"))
	v.add_child(back)
	# fiche
	var info := UI.panel(Color(1.0, 0.3, 0.7))
	info.position = Vector2(620, 340)
	info.size = Vector2(636, 356)
	roster_box.add_child(info)
	var iv := VBoxContainer.new()
	iv.add_theme_constant_override("separation", 6)
	info.add_child(iv)
	info_name = UI.label("", 34, Color(1.0, 0.9, 0.4))
	iv.add_child(info_name)
	info_body = UI.label("", 19, UI.IVORY)
	info_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_body.custom_minimum_size = Vector2(590, 0)
	iv.add_child(info_body)
	info_weapons = UI.label("", 17, Color(0.7, 0.95, 1.0))
	info_weapons.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_weapons.custom_minimum_size = Vector2(590, 0)
	iv.add_child(info_weapons)
	_fill_info()


func _select(id: int) -> void:
	Game.selected_id = id
	Game.save_game()
	Sfx.play("pickup_01", -6.0)
	_build_hero()
	_fill_info()


func _fill_info() -> void:
	var cd: Dictionary = Game.character(Game.selected_id)
	info_name.text = "%s — %s" % [String(cd["name"]).to_upper(), cd["title"]]
	info_body.text = "%s · Élément %s · %s\nPV x%.2f   ATQ x%.2f   VIT x%.2f\n%s" % [
		Game.GROUP_LABEL[cd["group"]], cd["element"], cd["arch_fr"], cd["hp"], cd["atk"], cd["spd"], cd["lore"]]
	var lines: Array = []
	var icons: Array = ["1.", "2.", "3."]
	for i in 3:
		var w: Dictionary = cd["weapons"][i]
		lines.append("%s %s — %s / %s / %s" % [icons[i], w["name"], w["s"], w["e"], w["u"]])
	info_weapons.text = "\n".join(lines)


func _build_credits() -> void:
	credits_box = Control.new()
	UI.full_rect(credits_box)
	ui.add_child(credits_box)
	var pan := UI.panel(Color(0.7, 0.4, 1.0))
	pan.position = Vector2(200, 30)
	pan.size = Vector2(880, 660)
	credits_box.add_child(pan)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	pan.add_child(v)
	v.add_child(UI.label("CRÉDITS & LICENCES", 32, Color(1.0, 0.85, 0.35)))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(840, 500)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var l := UI.label(CREDITS, 20, UI.IVORY)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(800, 0)
	sc.add_child(l)
	var back := UI.button("◀ RETOUR", 24, Color(1.0, 0.3, 0.7))
	back.pressed.connect(func(): _show("main"))
	v.add_child(back)

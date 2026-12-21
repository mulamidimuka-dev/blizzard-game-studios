extends CanvasLayer
## HUD tactile : joystick flottant + boutons multi-touch + barres de vie / âme.
## Clavier (PC) : WASD, J attaque, K technique S, L éveil E, I ultime U, Espace esquive, 1-2-3 armes.

signal pause_pressed

const UI = preload("res://scripts/ui.gd")
const WEAPON_ICONS: Array = [
	"res://assets/ui/ic_katana.png",
	"res://assets/ui/ic_pistol.png",
	"res://assets/ui/ic_okatana.png",
]
const WEAPON_LABELS: Array = ["KATANA", "KUROHANE", "ŌKATANA"]
const JOY_R: float = 100.0

var player = null
var arena = null
var enabled: bool = true
var canvas: Control = null
var font: Font = null

var _joy_id: int = -1
var _joy_origin: Vector2 = Vector2.ZERO
var _joy_pos: Vector2 = Vector2.ZERO
var _touch_btn: Dictionary = {}
var _icons: Dictionary = {}
var _banner_text: String = ""
var _banner_sub: String = ""
var _banner_col: Color = Color.WHITE
var _banner_t: float = 0.0
var _flash_col: Color = Color.WHITE
var _flash_a: float = 0.0
var _size: Vector2 = Vector2(1280, 720)


func setup(p_arena, p_player) -> void:
	arena = p_arena
	player = p_player
	layer = 10
	font = Game.ui_font
	canvas = Control.new()
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI.full_rect(canvas)
	add_child(canvas)
	canvas.draw.connect(_on_draw)
	for n in ["katana", "pistol", "okatana", "dodge", "ult", "awaken", "skill", "attack"]:
		var path := "res://assets/ui/ic_%s.png" % n
		if ResourceLoader.exists(path):
			_icons[n] = load(path)


func show_banner(text: String, col: Color, sub: String = "") -> void:
	_banner_text = text
	_banner_sub = sub
	_banner_col = col
	_banner_t = 2.2


func flash(col: Color, a: float) -> void:
	_flash_col = col
	_flash_a = a


func _buttons() -> Dictionary:
	var W := _size.x
	var H := _size.y
	var d := {
		"attack": {"p": Vector2(W - 140, H - 140), "r": 82.0},
		"skill": {"p": Vector2(W - 305, H - 95), "r": 52.0},
		"dodge": {"p": Vector2(W - 268, H - 228), "r": 46.0},
		"awaken": {"p": Vector2(W - 118, H - 302), "r": 46.0},
		"ult": {"p": Vector2(W - 250, H - 350), "r": 54.0},
		"w0": {"p": Vector2(W - 62, 200), "r": 32.0},
		"w1": {"p": Vector2(W - 62, 272), "r": 32.0},
		"w2": {"p": Vector2(W - 62, 344), "r": 32.0},
		"pause": {"p": Vector2(W - 52, 52), "r": 30.0},
	}
	return d


func _input(event: InputEvent) -> void:
	if not enabled or player == null:
		return
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed:
			_press(t.index, t.position)
		else:
			_release(t.index)
	elif event is InputEventScreenDrag:
		var dr := event as InputEventScreenDrag
		if dr.index == _joy_id:
			_update_joy(dr.position)


func _press(idx: int, pos: Vector2) -> void:
	var btns := _buttons()
	for k in btns:
		var b: Dictionary = btns[k]
		if pos.distance_to(b["p"]) <= float(b["r"]) * 1.2:
			_touch_btn[idx] = k
			_activate(k, true)
			return
	if pos.x < _size.x * 0.58 and _joy_id == -1:
		_joy_id = idx
		_joy_origin = pos
		_joy_pos = pos
		player.move_input = Vector2.ZERO


func _release(idx: int) -> void:
	if idx == _joy_id:
		_joy_id = -1
		player.move_input = Vector2.ZERO
	if _touch_btn.has(idx):
		var k: String = _touch_btn[idx]
		_touch_btn.erase(idx)
		if k == "attack":
			player.attack_held = false


func _update_joy(pos: Vector2) -> void:
	var v := pos - _joy_origin
	if v.length() > JOY_R:
		v = v.normalized() * JOY_R
	_joy_pos = _joy_origin + v
	var n := v / JOY_R
	if n.length() < 0.12:
		n = Vector2.ZERO
	player.move_input = n


func _activate(k: String, _down: bool) -> void:
	match k:
		"attack":
			player.attack_held = true
			player.do_attack()
		"skill":
			player.do_skill()
		"awaken":
			player.do_awaken()
		"ult":
			player.do_ult()
		"dodge":
			player.do_dodge()
		"w0":
			player.do_swap(0)
		"w1":
			player.do_swap(1)
		"w2":
			player.do_swap(2)
		"pause":
			pause_pressed.emit()


func _process(delta: float) -> void:
	_size = get_viewport().get_visible_rect().size
	_banner_t = maxf(0.0, _banner_t - delta)
	_flash_a = maxf(0.0, _flash_a - delta * 1.6)
	if canvas != null:
		canvas.queue_redraw()


# ------------------------------------------------------------------- dessin --
func _txt(text: String, pos: Vector2, size: int, col: Color, align: int = HORIZONTAL_ALIGNMENT_LEFT, width: float = -1.0) -> void:
	var f: Font = font if font != null else ThemeDB.fallback_font
	canvas.draw_string_outline(f, pos, text, align, width, size, maxi(3, size / 8), Color(0, 0, 0, 0.9))
	canvas.draw_string(f, pos, text, align, width, size, col)


func _bar(pos: Vector2, size: Vector2, ratio: float, col: Color, bg: Color = Color(0, 0, 0, 0.6)) -> void:
	canvas.draw_rect(Rect2(pos - Vector2(3, 3), size + Vector2(6, 6)), Color(0, 0, 0, 0.55))
	canvas.draw_rect(Rect2(pos, size), bg)
	canvas.draw_rect(Rect2(pos, Vector2(size.x * clampf(ratio, 0.0, 1.0), size.y)), col)
	canvas.draw_rect(Rect2(pos, Vector2(size.x * clampf(ratio, 0.0, 1.0), size.y * 0.4)), Color(1, 1, 1, 0.18))


func _pie(center: Vector2, r: float, ratio: float, col: Color) -> void:
	# secteur de cooldown (ratio restant 0..1) depuis le haut, sens horaire
	if ratio <= 0.001:
		return
	var pts := PackedVector2Array([center])
	var steps := 28
	var a0 := -PI * 0.5
	for i in steps + 1:
		var a := a0 + TAU * ratio * float(i) / float(steps)
		pts.append(center + Vector2(cos(a), sin(a)) * r)
	canvas.draw_colored_polygon(pts, col)


func _round_btn(key: String, icon: String, label_txt: String, col: Color, cd_ratio: float, active: bool, dim: bool = false) -> void:
	var b: Dictionary = _buttons()[key]
	var c: Vector2 = b["p"]
	var r: float = b["r"]
	var pressed := _touch_btn.values().has(key)
	var bg := Color(0.04, 0.03, 0.12, 0.62)
	if pressed:
		bg = col.darkened(0.5)
		bg.a = 0.85
	canvas.draw_circle(c, r, bg)
	if active:
		canvas.draw_circle(c, r, Color(col.r, col.g, col.b, 0.22))
	canvas.draw_arc(c, r, 0.0, TAU, 40, col if not dim else col.darkened(0.5), 4.0 if active else 3.0, true)
	if _icons.has(icon):
		var s := r * 1.15
		canvas.draw_texture_rect(_icons[icon], Rect2(c - Vector2(s, s) * 0.5, Vector2(s, s)), false, Color(1, 1, 1, 0.55 if dim else 0.95))
	_pie(c, r - 2.0, cd_ratio, Color(0, 0, 0, 0.62))
	if label_txt != "":
		_txt(label_txt, c + Vector2(-r, r * 0.9), int(r * 0.42), Color(1, 1, 1, 0.9), HORIZONTAL_ALIGNMENT_CENTER, r * 2.0)


func _on_draw() -> void:
	if player == null or arena == null:
		return
	var W := _size.x
	var H := _size.y
	var cd: Dictionary = player.cdata
	var col: Color = player.col
	# ---- joystick
	var hint_pos := Vector2(170, H - 170)
	if _joy_id != -1:
		canvas.draw_circle(_joy_origin, JOY_R, Color(1, 1, 1, 0.10))
		canvas.draw_arc(_joy_origin, JOY_R, 0.0, TAU, 40, Color(1, 1, 1, 0.45), 3.0, true)
		canvas.draw_circle(_joy_pos, 44.0, Color(col.r, col.g, col.b, 0.55))
		canvas.draw_arc(_joy_pos, 44.0, 0.0, TAU, 28, Color(1, 1, 1, 0.8), 3.0, true)
	else:
		canvas.draw_arc(hint_pos, JOY_R, 0.0, TAU, 40, Color(1, 1, 1, 0.16), 3.0, true)
		canvas.draw_circle(hint_pos, 36.0, Color(1, 1, 1, 0.07))
	# ---- boutons d'action
	var wd: Dictionary = player.weapon_data()
	var s_cd: float = player.cd_skill[player.weapon] / player.SKILL_CD
	_round_btn("attack", "attack", "", col, 0.0, player.attack_held)
	_round_btn("skill", "skill", "S", Color(0.45, 0.75, 1.0), s_cd, false)
	_round_btn("dodge", "dodge", "", Color(0.7, 0.9, 0.7), player.cd_dodge / 0.7, false)
	var aw_dim: bool = player.soul < player.AWAKEN_COST or player.level >= 3
	_round_btn("awaken", "awaken", "E", Color(1.0, 0.6, 0.3), 0.0, player.level > 0, aw_dim)
	var ult_ready: bool = player.soul >= player.SOUL_MAX
	_round_btn("ult", "ult", "U", Color(1.0, 0.85, 0.35), 0.0, ult_ready, not ult_ready)
	for i in 3:
		var icons := ["katana", "pistol", "okatana"]
		_round_btn("w%d" % i, icons[i], "", Color(0.95, 0.5, 0.55) if player.weapon == i else Color(0.6, 0.6, 0.7), 0.0, player.weapon == i, player.weapon != i)
	# pause
	var pb: Dictionary = _buttons()["pause"]
	canvas.draw_circle(pb["p"], pb["r"], Color(0.04, 0.03, 0.12, 0.62))
	canvas.draw_arc(pb["p"], pb["r"], 0.0, TAU, 28, Color(1, 1, 1, 0.7), 3.0, true)
	canvas.draw_rect(Rect2(pb["p"] + Vector2(-9, -11), Vector2(6, 22)), Color(1, 1, 1, 0.9))
	canvas.draw_rect(Rect2(pb["p"] + Vector2(3, -11), Vector2(6, 22)), Color(1, 1, 1, 0.9))
	# ---- panneau joueur
	var px := 24.0
	var py := 20.0
	canvas.draw_circle(Vector2(px + 34, py + 40), 34.0, Color(col.r, col.g, col.b, 0.9))
	canvas.draw_arc(Vector2(px + 34, py + 40), 34.0, 0.0, TAU, 32, Color(1, 1, 1, 0.9), 3.0, true)
	_txt(str(cd["id"]), Vector2(px + 4, py + 52), 30, Color(0.05, 0.04, 0.1), HORIZONTAL_ALIGNMENT_CENTER, 60.0)
	_txt(String(cd["name"]).to_upper(), Vector2(px + 84, py + 26), 24, UI.IVORY)
	_bar(Vector2(px + 84, py + 36), Vector2(330, 20), player.hp / player.max_hp, Color(0.85, 0.15, 0.25))
	_txt("%d / %d" % [int(player.hp), int(player.max_hp)], Vector2(px + 90, py + 53), 15, Color.WHITE)
	_bar(Vector2(px + 84, py + 66), Vector2(330, 14), player.soul / player.SOUL_MAX, Color(0.45, 0.6, 1.0) if player.soul < player.SOUL_MAX else Color(1.0, 0.85, 0.35))
	_txt("ÂME", Vector2(px + 90, py + 79), 12, Color.WHITE)
	_txt(player.LEVEL_NAMES[player.level], Vector2(px + 84, py + 106), 20, Color(1.0, 0.8, 0.4) if player.level > 0 else Color(0.7, 0.7, 0.8))
	# triple soul link
	for i in 3:
		var lit: bool = (player._time - float(player.link_times[i])) <= player.LINK_WINDOW
		var cc := Vector2(px + 330 + i * 28, py + 100)
		canvas.draw_circle(cc, 10.0, Color(1.0, 0.85, 0.4, 0.95) if lit else Color(1, 1, 1, 0.12))
		canvas.draw_arc(cc, 10.0, 0.0, TAU, 16, Color(1, 1, 1, 0.6), 2.0, true)
	_txt("LINK", Vector2(px + 300, py + 124), 12, Color(1, 1, 1, 0.7))
	# arme courante
	var wtxt: String = "%s · %s" % [WEAPON_LABELS[player.weapon], wd["name"]]
	_txt(wtxt, Vector2(px, py + 150), 18, Color(0.9, 0.9, 1.0))
	if player.weapon == 1:
		var ammo_txt := "∞" if player.level > 0 else "%d/%d" % [player.ammo, player.MAG_SIZE]
		if player.reloading:
			ammo_txt = "RECHARGE…"
		_txt("MUNITIONS " + ammo_txt, Vector2(px, py + 174), 18, Color(1.0, 0.85, 0.5))
	# ---- haut centre : vague / score
	_txt("VAGUE %d / %d" % [arena.wave, arena.WAVES.size()], Vector2(0, 40), 30, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER, W)
	_txt("Score %d   ·   Ennemis %d" % [arena.score, arena.enemies_alive() + arena.queued_enemies()], Vector2(0, 70), 18, Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_CENTER, W)
	# barre boss
	var boss = arena.boss
	if boss != null and not boss.dead:
		var bw := 560.0
		var bx := (W - bw) * 0.5
		_txt(String(boss.display_name), Vector2(0, 108), 22, boss.col.lightened(0.3), HORIZONTAL_ALIGNMENT_CENTER, W)
		_bar(Vector2(bx, 116), Vector2(bw, 18), boss.hp / boss.max_hp, boss.col)
	# ---- bannière
	if _banner_t > 0.0:
		var a := clampf(_banner_t / 0.5, 0.0, 1.0) * clampf((2.2 - _banner_t) / 0.15, 0.0, 1.0)
		var bc := Color(_banner_col.r, _banner_col.g, _banner_col.b, a)
		_txt(_banner_text, Vector2(0, H * 0.33), 54, bc, HORIZONTAL_ALIGNMENT_CENTER, W)
		if _banner_sub != "":
			_txt(_banner_sub, Vector2(0, H * 0.33 + 44), 24, Color(1, 1, 1, a), HORIZONTAL_ALIGNMENT_CENTER, W)
	if _flash_a > 0.0:
		canvas.draw_rect(Rect2(0, 0, W, H), Color(_flash_col.r, _flash_col.g, _flash_col.b, _flash_a))

extends Node
## Akwaba Mahjong, créé par @realsergealain.
## Enchaîne la page de lancement, la partie et les fenêtres.

const UI := preload("res://scripts/ui.gd")
const Board := preload("res://scripts/board_view.gd")
const Tile := preload("res://scripts/tile_view.gd")
const Config := preload("res://scripts/config.gd")
const Ads := preload("res://scripts/ads.gd")
const SAVE_PATH := "user://akwaba_save.cfg"
const CREDIT := "Créé par @realsergealain"
const CHEERS := ["Bien joué !", "On est ensemble !", "C'est propre !", "Trop fort !", "Quelle paire !", "Continue comme ça !"]
const PROVERBS := [
	"Petit à petit, l'oiseau fait son nid.",
	"Un seul doigt ne ramasse pas la farine.",
	"La patience est un chemin d'or.",
	"C'est au bout de l'ancienne corde\nqu'on tisse la nouvelle.",
	"L'eau chaude n'oublie pas\nqu'elle a été froide.",
]

var level := 1
var total_stars := 0
var settings := {"sound": true, "music": true, "vibration": true}
var score := 0
var pairs := 0
var combo := 0
var helps := 0
var stock := {"shuffle": Config.FREE_HELPS, "hint": Config.FREE_HELPS, "undo": Config.FREE_HELPS}
var ads := Ads.new()
var panel_closable := false
var last_match := -99.0
var playing := false

var size := Vector2(1080, 1920)
var safe_top := 0.0
var safe_bottom := 0.0

var home := Control.new()
var game := Control.new()
var overlay := Control.new()
var fade := ColorRect.new()
var board: Board
var n := {}   # éléments d'interface nommés
var sounds := {}
var music := AudioStreamPlayer.new()


func _ready() -> void:
	randomize()
	_load()
	for s: String in ["select", "match", "error", "shuffle", "hint", "button", "win"]:
		var p := AudioStreamPlayer.new()
		p.stream = load("res://assets/audio/%s.wav" % s)
		p.max_polyphony = 3
		add_child(p)
		sounds[s] = p
	music.stream = load("res://assets/audio/music.ogg")
	music.stream.loop = true
	music.volume_db = -13.0
	add_child(music)
	for c: Control in [game, home, overlay]:
		var cl := CanvasLayer.new()
		add_child(cl)
		cl.add_child(c)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ads)
	_build_game()
	_build_home()
	var top := CanvasLayer.new()
	top.layer = 10
	add_child(top)
	fade.color = Color(0.02, 0.1, 0.07, 0.0)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(fade)
	get_viewport().size_changed.connect(_layout)
	_layout()
	_show_home()
	_apply_music()


# ---------- Sauvegarde et sons ----------

func _load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	level = maxi(1, int(cfg.get_value("game", "level", 1)))
	total_stars = int(cfg.get_value("game", "stars", 0))
	for k: String in stock:
		stock[k] = maxi(0, int(cfg.get_value("helps", k, Config.FREE_HELPS)))
	for k: String in settings:
		settings[k] = bool(cfg.get_value("settings", k, true))


func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("game", "level", level)
	cfg.set_value("game", "stars", total_stars)
	for k: String in stock:
		cfg.set_value("helps", k, stock[k])
	for k: String in settings:
		cfg.set_value("settings", k, settings[k])
	cfg.save(SAVE_PATH)


func play(sound: String) -> void:
	if settings["sound"]:
		sounds[sound].pitch_scale = randf_range(0.97, 1.04) if sound in ["select", "button"] else 1.0
		sounds[sound].play()
	if settings["vibration"] and sound in ["match", "error"]:
		Input.vibrate_handheld(25 if sound == "match" else 45)


func _apply_music() -> void:
	if settings["music"] and not music.playing:
		music.play()
	elif not settings["music"]:
		music.stop()


# ---------- Construction ----------

func _add(parent: Control, key: String, c: Control) -> Control:
	n[key] = c
	parent.add_child(c)
	return c


func _build_home() -> void:
	_add(home, "bg", UI.image("bg_home", Vector2(1440, 2400)))
	n["bg"].mouse_filter = Control.MOUSE_FILTER_STOP
	var dust := CPUParticles2D.new()
	dust.texture = load("res://assets/spark.png")
	dust.amount = 26
	dust.lifetime = 7.0
	dust.preprocess = 7.0
	dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	dust.emission_rect_extents = Vector2(620, 700)
	dust.gravity = Vector2(4, -9)
	dust.initial_velocity_max = 16.0
	dust.spread = 180.0
	dust.scale_amount_min = 0.12
	dust.scale_amount_max = 0.5
	var g := Gradient.new()
	g.offsets = [0.0, 0.5, 1.0]
	g.colors = [Color("fff0b000"), Color("fff0b0cc"), Color("fff0b000")]
	dust.color_ramp = g
	home.add_child(dust)
	n["dust"] = dust
	_add(home, "halo", UI.image("halo", Vector2(1500, 900))).modulate.a = 0.45
	_add(home, "logo", UI.image("logo", Vector2(980, 415)))
	var trio := Node2D.new()
	home.add_child(trio)
	n["trio"] = trio
	for d: Array in [[0, Vector2(-265, 26), -9.0, 0.92], [2, Vector2(265, 26), 9.0, 0.92], [1, Vector2(0, 0), 0.0, 1.12]]:
		var t := Tile.new()
		t.set_symbol(load("res://assets/sym_%02d.png" % d[0]))
		t.position = d[1]
		t.rotation_degrees = d[2]
		t.scale = Vector2.ONE * d[3]
		t.shadow.position = Vector2(18, 30)
		t.add_child(t.shadow)
		t.move_child(t.shadow, 0)
		trio.add_child(t)
		var tw := t.create_tween().set_loops()
		tw.tween_property(t, "position:y", d[1].y - 14.0, 1.6 + randf() * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(t, "position:y", d[1].y, 1.6 + randf() * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_add(home, "play", UI.button("pill_orange", Vector2(680, 197), _on_play, "Jouer", 72))
	_add(home, "credit", UI.label(CREDIT, 32, Color("ffe9bd"), 6))
	_add(home, "home_gear", UI.button("btn_gear", Vector2(136, 142), _open_settings))
	_add(home, "stars_plaque", _plaque("home_stars", "Étoiles"))


func _plaque(key: String, title: String) -> Control:
	var p := UI.image("plaque", Vector2(310, 113))
	var a := UI.label(title, 27, Color("cfe9d8"))
	UI.put(a, Vector2(0, 10), Vector2(310, 36))
	p.add_child(a)
	var b := UI.label("0", 44, UI.GOLD, 6)
	UI.put(b, Vector2(0, 40), Vector2(310, 58))
	p.add_child(b)
	n[key] = b
	return p


func _build_game() -> void:
	_add(game, "game_bg", UI.image("bg_game", Vector2(1440, 2400)))
	n["game_bg"].mouse_filter = Control.MOUSE_FILTER_STOP
	n["game_bg"].gui_input.connect(_on_board_input)
	board = Board.new()
	game.add_child(board)
	board.clicked.connect(play)
	board.matched.connect(_on_matched)
	board.cleared.connect(_on_cleared)
	board.stuck.connect(_open_stuck)
	board.spreading.connect(func() -> void: toast("Les dernières tuiles !"))
	_add(game, "top", UI.image("bar_top", Vector2(1600, 480)))
	_add(game, "back", UI.button("btn_home", Vector2(136, 142), _on_back))
	_add(game, "gear", UI.button("btn_gear", Vector2(136, 142), _open_settings))
	_add(game, "title", UI.label("Niveau 1", 62, UI.GOLD, 14))
	_add(game, "difficulty", UI.label("Facile", 34, Color.WHITE, 8))
	_add(game, "p_score", _plaque("v_score", "Score"))
	_add(game, "p_pairs", _plaque("v_pairs", "Paires restantes"))
	_add(game, "p_combo", _plaque("v_combo", "Combo"))
	_add(game, "bottom", UI.image("bar_bottom", Vector2(1600, 440)))
	var defs := [["shuffle", "Mélanger", _on_shuffle], ["hint", "Indice", _on_hint], ["undo", "Annuler", _on_undo]]
	for d: Array in defs:
		_add(game, "b_" + d[0], UI.button("btn_" + d[0], Vector2(168, 175), d[2]))
		_add(game, "l_" + d[0], UI.label(d[1], 34, UI.CREAM, 6))
		var badge := UI.image("badge", Vector2(74, 74))
		badge.position = Vector2(112, -12)
		n["b_" + d[0]].add_child(badge)
		n["badge_" + d[0]] = badge
		var count := UI.label("3", 40, Color.WHITE, 8)
		UI.put(count, Vector2(0, -1), Vector2(74, 74))
		badge.add_child(count)
		n["count_" + d[0]] = count
	var toast := UI.image("pill_green", Vector2(720, 150))
	toast.modulate.a = 0.0
	_add(game, "toast", toast)
	var tl := UI.label("", 42, Color.WHITE, 8)
	UI.put(tl, Vector2(0, -12), Vector2(720, 150))
	toast.add_child(tl)
	n["toast_text"] = tl


# ---------- Mise en page (tous écrans, encoche comprise) ----------

func _layout() -> void:
	size = get_viewport().get_visible_rect().size
	safe_top = 0.0
	safe_bottom = 0.0
	if OS.has_feature("mobile"):
		var win := Vector2(DisplayServer.window_get_size())
		var safe := DisplayServer.get_display_safe_area()
		var k := size.y / maxf(win.y, 1.0)
		safe_top = maxf(0.0, safe.position.y * k)
		safe_bottom = maxf(0.0, (win.y - safe.end.y) * k)
	var w := size.x
	var h := size.y
	for c: Control in [home, game, overlay, fade]:
		c.position = Vector2.ZERO
		c.size = size
	for key: String in ["bg", "game_bg"]:
		var s := maxf(w / 1440.0, h / 2400.0)
		UI.put(n[key], Vector2((w - 1440.0 * s) / 2.0, h - 2400.0 * s), Vector2(1440, 2400) * s)
	# Accueil
	var table := h - 478.0 * maxf(w / 1440.0, h / 2400.0)
	var y0 := safe_top + 24.0
	n["stars_plaque"].position = Vector2(34, y0 + 12)
	n["home_gear"].position = Vector2(w - 170, y0)
	var logo_y := y0 + 150.0 + maxf(0.0, (h - 1920.0) * 0.12)
	n["logo"].position = Vector2(w / 2.0 - 490, logo_y)
	n["halo"].position = Vector2(w / 2.0 - 750, logo_y - 240)
	n["trio"].position = Vector2(w / 2.0, table - 165)
	n["dust"].position = Vector2(w / 2.0, h * 0.45)
	n["credit"].size = Vector2(w, 50)
	n["credit"].position = Vector2(0, h - safe_bottom - 72)
	n["play"].position = Vector2(w / 2.0 - 340, lerpf(table + 60.0, h - safe_bottom - 72.0 - 197.0, 0.45))
	# Partie
	var bar_y := clampf(safe_top - 162.0, -120.0, 0.0)
	n["top"].position = Vector2(w / 2.0 - 800, bar_y)
	var cy := (safe_top + bar_y + 342.0) / 2.0
	n["back"].position = Vector2(30, cy - 68)
	n["gear"].position = Vector2(w - 166, cy - 68)
	UI.put(n["title"], Vector2(w / 2.0 - 350, cy - 74), Vector2(700, 88))
	UI.put(n["difficulty"], Vector2(w / 2.0 - 350, cy + 10), Vector2(700, 48))
	var py := bar_y + 426.0
	for i in 3:
		n[["p_score", "p_pairs", "p_combo"][i]].position = Vector2(w / 2.0 - 155 + (i - 1) * 340, py)
	var by := h - safe_bottom - 366.0
	n["bottom"].size = Vector2(1600, 440 + safe_bottom)
	n["bottom"].position = Vector2(w / 2.0 - 800, by)
	for i in 3:
		var k2: String = ["shuffle", "hint", "undo"][i]
		var cx := w / 2.0 + (i - 1) * 300
		n["b_" + k2].position = Vector2(cx - 84, by + 122)
		UI.put(n["l_" + k2], Vector2(cx - 150, by + 298), Vector2(300, 46))
	n["toast"].position = Vector2(w / 2.0 - 360, by - 130)
	board.fit(Rect2(22, py + 135, w - 44, by - py - 135 - 20))
	if overlay.get_child_count() > 0:
		overlay.get_child(0).size = size
		overlay.get_child(1).position = size / 2.0 - Vector2(470, 580)


# ---------- Navigation ----------

func _transition(action: Callable) -> void:
	fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var t := create_tween()
	t.tween_property(fade, "color:a", 1.0, 0.22)
	t.tween_callback(action)
	t.tween_property(fade, "color:a", 0.0, 0.3)
	t.tween_callback(func() -> void: fade.mouse_filter = Control.MOUSE_FILTER_IGNORE)


func _show_home() -> void:
	playing = false
	board.enabled = false
	home.visible = true
	game.visible = false
	n["home_stars"].text = str(total_stars)
	n["play"].get_node("Text").text = "Niveau %d" % level
	for d: Array in [["logo", 0.0], ["play", 0.25]]:
		var c: Control = n[d[0]]
		c.scale = Vector2.ONE * 0.6
		c.modulate.a = 0.0
		var t := c.create_tween().set_parallel()
		t.tween_property(c, "modulate:a", 1.0, 0.25).set_delay(d[1])
		t.tween_property(c, "scale", Vector2.ONE, 0.6).set_delay(d[1]).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_play() -> void:
	play("button")
	_transition(start_level)


func _on_back() -> void:
	play("button")
	_transition(_show_home)


func start_level() -> void:
	home.visible = false
	game.visible = true
	playing = true
	score = 0
	combo = 0
	helps = 0
	last_match = -99.0
	var setup := Config.level_setup(level)
	board.start(setup[0], setup[1])
	pairs = board.logic.size() / 2
	n["title"].text = "Niveau %d" % level
	var diff := Config.difficulty(level)
	n["difficulty"].text = diff[0]
	n["difficulty"].add_theme_color_override("font_color", diff[1])
	_update_stock()
	_update_values()
	if level == 1:
		toast("Touche 2 tuiles identiques", 3.5)


func _update_values() -> void:
	n["v_score"].text = str(score)
	n["v_pairs"].text = str(pairs)
	n["v_combo"].text = "x%d" % maxi(1, combo)


# ---------- Partie ----------

func _on_board_input(event: InputEvent) -> void:
	if playing and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		board.tap(n["game_bg"].get_global_transform() * event.position)


func _on_matched(at: Vector2) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	combo = combo + 1 if now - last_match < 6.0 else 1
	last_match = now
	var gain := 50 + 10 * (combo - 1)
	score += gain
	pairs -= 1
	_update_values()
	var v: Label = n["v_score"]
	v.pivot_offset = v.size / 2.0
	v.scale = Vector2.ONE * 1.35
	v.create_tween().tween_property(v, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var l := UI.label("+%d" % gain, 72, UI.GOLD, 16)
	UI.put(l, Vector2(clampf(at.x - 150, 0, size.x - 300), at.y - 150), Vector2(300, 100))
	l.modulate.a = 0.0
	game.add_child(l)
	var t := l.create_tween()
	t.tween_property(l, "modulate:a", 1.0, 0.1).set_delay(0.37)
	t.tween_property(l, "position:y", l.position.y - 120, 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t.parallel().tween_property(l, "modulate:a", 0.0, 0.3).set_delay(0.4)
	t.tween_callback(l.queue_free)
	if combo >= 3 and combo % 3 == 0:
		toast(CHEERS.pick_random())


func toast(text: String, duration := 1.2) -> void:
	n["toast_text"].text = text
	var c: Control = n["toast"]
	if n.has("toast_tween"):
		n["toast_tween"].kill()
	c.scale = Vector2.ONE * 0.7
	var t := c.create_tween()
	n["toast_tween"] = t
	t.tween_property(c, "modulate:a", 1.0, 0.12)
	t.parallel().tween_property(c, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(duration)
	t.tween_property(c, "modulate:a", 0.0, 0.3)


const HELPS := {
	"shuffle": ["Plus de mélange !", "mélanges"],
	"hint": ["Plus d'indice !", "indices"],
	"undo": ["Plus de retour !", "retours en arrière"],
}


func _on_shuffle() -> void:
	if board.enabled and _can_use("shuffle"):
		_use("shuffle")
		board.shuffle()


func _on_hint() -> void:
	# Un indice déjà affiché n'est pas décompté une seconde fois.
	if board.enabled and not board.hint_visible() and _can_use("hint") and board.hint():
		_use("hint")


func _on_undo() -> void:
	if not board.enabled:
		return
	if board.history.is_empty():
		toast("Rien à annuler")
	elif _can_use("undo") and board.undo():
		stock["undo"] -= 1
		_update_stock()
		_save()
		pairs += 1
		combo = 0
		score = maxi(0, score - 50)
		_update_values()


## Vrai s'il reste cette aide ; sinon propose une publicité.
func _can_use(help: String) -> bool:
	if stock[help] > 0:
		return true
	_open_offer(help, _close_panel, _close_panel)
	return false


func _use(help: String) -> void:
	stock[help] -= 1
	helps += 1
	_update_stock()
	_save()


func _update_stock() -> void:
	for k: String in stock:
		var left: int = stock[k]
		n["count_" + k].text = str(left) if left > 0 else ""
		n["badge_" + k].texture = load("res://assets/%s.png" % ("badge" if left > 0 else "badge_ad"))


func _open_offer(help: String, on_reward: Callable, on_refuse: Callable) -> void:
	play("error")
	var p := _open_panel(HELPS[help][0], true)
	panel_closable = on_refuse == _close_panel
	var icon := UI.image("btn_" + help, Vector2(230, 240))
	icon.position = Vector2(355, 272)
	p.add_child(icon)
	_text(p, "Regarde une courte publicité\net gagne %d %s." % [Config.AD_REWARD, HELPS[help][1]], 535, 40).size.y = 120
	_panel_button(p, "pill_green", "Voir la publicité", 690, func() -> void:
		if await _watch_ad(help):
			on_reward.call())
	_panel_button(p, "pill_orange", "Non merci", 872, on_refuse)


func _watch_ad(help: String) -> bool:
	music.stream_paused = true
	var rewarded := await ads.show_rewarded()
	music.stream_paused = false
	if rewarded:
		stock[help] += Config.AD_REWARD
		_update_stock()
		_save()
		play("hint")
		toast("+%d %s !" % [Config.AD_REWARD, HELPS[help][1]])
	return rewarded


# ---------- Fenêtres ----------

func _open_panel(title: String, closable := false) -> Control:
	_close_panel()
	panel_closable = closable
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.0)
	shade.size = size
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(shade)
	shade.create_tween().tween_property(shade, "color:a", 0.68, 0.25)
	var p := UI.image("panel", Vector2(940, 1160))
	p.position = size / 2.0 - Vector2(470, 580)
	overlay.add_child(p)
	_text(p, title, 150, 76, Color("b04a00"))
	p.scale = Vector2.ONE * 0.5
	p.modulate.a = 0.0
	var t := p.create_tween().set_parallel()
	t.tween_property(p, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(p, "modulate:a", 1.0, 0.15)
	return p


func _text(p: Control, text: String, y: float, font_size: int, color := UI.BROWN) -> Label:
	var l := UI.label(text, font_size, color)
	UI.put(l, Vector2(110, y), Vector2(720, font_size * 1.4))
	p.add_child(l)
	return l


func _close_panel() -> void:
	for c in overlay.get_children():
		overlay.remove_child(c)
		c.queue_free()


func _panel_button(p: Control, tex: String, text: String, y: float, action: Callable, height := 174.0) -> void:
	var b := UI.button(tex, Vector2(600, height), func() -> void:
		play("button")
		action.call(), text, 56 if height > 160.0 else (44 if text.length() < 18 else 37))
	b.position = Vector2(170, y)
	p.add_child(b)


func _open_settings() -> void:
	play("button")
	var p := _open_panel("Réglages", true)
	var names := {"sound": "Sons", "music": "Musique", "vibration": "Vibrations"}
	var y := 262.0
	for k: String in names:
		var l := _text(p, names[k], y + 22, 52)
		l.position.x = 160
		l.size.x = 340
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var b := UI.button("pill_green" if settings[k] else "pill_orange", Vector2(290, 116), func() -> void: pass, "Oui" if settings[k] else "Non", 44)
		b.position = Vector2(500, y)
		b.modulate = Color.WHITE if settings[k] else Color(0.72, 0.66, 0.62)
		b.pressed.connect(func() -> void:
			settings[k] = not settings[k]
			b.texture_normal = load("res://assets/%s.png" % ("pill_green" if settings[k] else "pill_orange"))
			b.modulate = Color.WHITE if settings[k] else Color(0.72, 0.66, 0.62)
			b.get_node("Text").text = "Oui" if settings[k] else "Non"
			_apply_music()
			play("button")
			_save())
		p.add_child(b)
		y += 122.0
	if ads.needs_privacy_button():
		_panel_button(p, "pill_green", "Choix de confidentialité", 626, ads.open_privacy_options, 142)
	else:
		_text(p, "Retire les paires identiques.\nUne tuile est libre si rien ne la couvre\net si un de ses côtés est dégagé.", 626, 30, UI.BROWN).size.y = 140
	_panel_button(p, "pill_green", "Contacter le développeur", 766, _open_contact, 142)
	_panel_button(p, "pill_orange", "Fermer", 904, _close_panel, 142)


func _open_stuck() -> void:
	play("error")
	var p := _open_panel("Plus de coup !")
	_text(p, "Aucune paire libre pour l'instant.\nMélange les tuiles : il y a\ntoujours une solution.", 380, 40).size.y = 200
	_panel_button(p, "pill_green", "Mélanger", 660, func() -> void:
		if stock["shuffle"] > 0:
			_shuffle_from_stuck()
		else:
			_open_offer("shuffle", _shuffle_from_stuck, _open_stuck))
	_panel_button(p, "pill_orange", "Recommencer", 850, func() -> void:
		_close_panel()
		_transition(start_level))


func _shuffle_from_stuck() -> void:
	_close_panel()
	_use("shuffle")
	board.shuffle()


func _open_contact() -> void:
	var p := _open_panel("Contact", true)
	var photo := UI.image("dev", Vector2(300, 300))
	photo.position = Vector2(320, 236)
	p.add_child(photo)
	_text(p, Config.DEVELOPER, 532, 52)
	_text(p, "Une idée, un problème ? Écris-moi !", 598, 33, Color("8a5a24"))
	var c := Config.CONTACT
	var subject := ("Akwaba Mahjong %s" % ProjectSettings.get_setting("application/config/version", "")).uri_encode()
	var links := {
		"WhatsApp": "https://wa.me/%s?text=%s" % [c["whatsapp"], subject] if c["whatsapp"] else "",
		"E-mail": "mailto:%s?subject=%s" % [c["email"], subject] if c["email"] else "",
		"Instagram": "https://instagram.com/%s" % c["instagram"] if c["instagram"] else "",
		"TikTok": "https://tiktok.com/@%s" % c["tiktok"] if c["tiktok"] else "",
		"Facebook": c["facebook"],
	}
	var y := 654.0
	for title: String in links:
		if links[title] != "" and y < 800.0:
			_panel_button(p, "pill_green", title, y, OS.shell_open.bind(links[title]), 132)
			y += 124.0
	if y == 654.0:
		_text(p, "Coordonnées bientôt disponibles.", 720, 36, Color("8a5a24"))
	_panel_button(p, "pill_orange", "Retour", 904, _open_settings, 142)


func _on_cleared() -> void:
	playing = false
	var stars := 3 if helps == 0 else (2 if helps <= 3 else 1)
	total_stars += stars
	level += 1
	for k: String in stock:
		stock[k] = maxi(stock[k], Config.FREE_HELPS)
	_save()
	play("win")
	var p := _open_panel("Niveau réussi !")
	for i in 3:
		var big := 250.0 if i == 1 else 200.0
		var at := Vector2(470 + (i - 1) * 215 - big / 2.0, 385 - big / 2.0 - (22.0 if i == 1 else 0.0))
		var off := UI.image("star_off", Vector2(big, big))
		off.position = at
		p.add_child(off)
		if i < stars:
			var s := UI.image("star_on", Vector2(big, big))
			s.position = at
			s.scale = Vector2.ZERO
			p.add_child(s)
			s.create_tween().tween_property(s, "scale", Vector2.ONE, 0.45).set_delay(0.35 + i * 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_text(p, "Score", 522, 38, Color("8a5a24"))
	_text(p, str(score), 566, 84, Color("0b7a46"))
	var proverb := _text(p, "« %s »" % PROVERBS.pick_random(), 706, 31, UI.BROWN)
	proverb.size.y = 110
	_panel_button(p, "pill_green", "Niveau %d" % level, 840, func() -> void:
		_close_panel()
		_transition(start_level))
	_confetti()


func _confetti() -> void:
	for c: Color in [Color("f77f00"), Color.WHITE, Color("12a865"), Color("ffd257")]:
		var p := CPUParticles2D.new()
		p.position = Vector2(size.x / 2.0, -40)
		p.amount = 34
		p.lifetime = 4.5
		p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		p.emission_rect_extents = Vector2(size.x / 2.0, 20)
		p.direction = Vector2.DOWN
		p.spread = 25.0
		p.initial_velocity_min = 180.0
		p.initial_velocity_max = 520.0
		p.gravity = Vector2(0, 160)
		p.angle_max = 360.0
		p.angular_velocity_min = -260.0
		p.angular_velocity_max = 260.0
		p.scale_amount_min = 10.0
		p.scale_amount_max = 22.0
		p.color = c
		overlay.add_child(p)


func _notification(what: int) -> void:
	# Bouton retour Android
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if ads.showing:
			return
		if overlay.get_child_count() > 0:
			if panel_closable:
				_close_panel()
		elif game.visible:
			_on_back()

extends Node2D
## Plateau : place les tuiles, gère le toucher et les animations de paires.

signal matched(at: Vector2)
signal cleared
signal stuck
signal spreading
signal clicked(sound: String)

const Logic := preload("res://scripts/board_logic.gd")
const Tile := preload("res://scripts/tile_view.gd")
const SPARK := preload("res://assets/spark.png")
const HALO := preload("res://assets/halo.png")
const SYMBOL_COUNT := 16
const PITCH := Vector2(259, 323)
const LIFT := Vector2(-15, -32)

var logic := Logic.new()
var tiles: Array = []
var selected := -1
var enabled := false
var area := Rect2()
var symbols: Array[Texture2D] = []
var history: Array = []

var _shadows: Array[Node2D] = []
var _layers: Array[Node2D] = []
var _fx := Node2D.new()
var _hinted: Array = []


func _init() -> void:
	for i in SYMBOL_COUNT:
		symbols.append(load("res://assets/sym_%02d.png" % i))
	for l in 5:
		var s := Node2D.new()
		var t := Node2D.new()
		add_child(s)
		add_child(t)
		_shadows.append(s)
		_layers.append(t)
	add_child(_fx)


func start(board: int, used: int) -> void:
	enabled = false
	for c in _fx.get_children():
		c.queue_free()
	logic.build(board, used, SYMBOL_COUNT)
	history.clear()
	selected = -1
	_hinted.clear()
	_create_tiles()
	fit(area)
	_refresh(false)
	_intro()


func _create_tiles() -> void:
	for t in tiles:
		t.shadow.queue_free()
		t.queue_free()
	tiles.clear()
	for i in logic.size():
		var t := Tile.new()
		t.index = i
		t.set_symbol(symbols[logic.kind[i]])
		tiles.append(t)
	# Ordre de dessin : couche, puis ligne, puis colonne.
	var order := range(logic.size())
	order.sort_custom(func(a: int, b: int) -> bool:
		if logic.y[a] != logic.y[b]:
			return logic.y[a] < logic.y[b]
		return logic.x[a] < logic.x[b])
	for i: int in order:
		_layers[logic.layer[i]].add_child(tiles[i])
		_shadows[logic.layer[i]].add_child(tiles[i].shadow)
		_place(i)


func _spot(i: int) -> Vector2:
	return Vector2(logic.x[i], logic.y[i]) * PITCH + LIFT * logic.layer[i]


func _place(i: int) -> void:
	tiles[i].position = _spot(i)
	tiles[i].shadow.position = _spot(i) + Vector2(22, 34)


## Met le plateau à l'échelle de la zone disponible.
func fit(rect: Rect2) -> void:
	area = rect
	if tiles.is_empty():
		return
	var box := Rect2(_spot(0), Vector2.ZERO)
	for i in tiles.size():
		box = box.expand(_spot(i) - Tile.FACE / 2.0).expand(_spot(i) + Tile.FACE / 2.0 + Tile.DEPTH)
	var s := minf(minf(rect.size.x / box.size.x, rect.size.y / box.size.y), 0.72)
	scale = Vector2(s, s)
	position = rect.get_center() - box.get_center() * s


func _intro() -> void:
	for i in tiles.size():
		var t: Node2D = tiles[i]
		var d := 0.05 + logic.layer[i] * 0.16 + logic.y[i] * 0.035 + randf() * 0.05
		t.modulate.a = 0.0
		t.shadow.modulate.a = 0.0
		t.position = _spot(i) + Vector2(0, -260)
		var tw := t.create_tween().set_parallel()
		tw.tween_property(t, "modulate:a", 1.0, 0.12).set_delay(d)
		tw.tween_property(t, "position", _spot(i), 0.34).set_delay(d).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		tw.tween_property(t.shadow, "modulate:a", 1.0, 0.2).set_delay(d + 0.12)
	clicked.emit("shuffle")
	get_tree().create_timer(0.75).timeout.connect(func() -> void: enabled = true)


func _refresh(animated := true) -> void:
	for i in tiles.size():
		if logic.alive[i]:
			tiles[i].set_blocked(not logic.is_free(i), animated)


func tile_at(point: Vector2) -> int:
	var p := to_local(point)
	var best := -1
	for i in tiles.size():
		if logic.alive[i] and Rect2(_spot(i) - Tile.FACE / 2.0, Tile.FACE + Tile.DEPTH * 0.6).has_point(p):
			if best < 0 or logic.layer[i] > logic.layer[best] or (logic.layer[i] == logic.layer[best] and Rect2(_spot(i) - Tile.FACE / 2.0, Tile.FACE).has_point(p)):
				best = i
	return best


func tap(point: Vector2) -> void:
	if not enabled:
		return
	var i := tile_at(point)
	if i >= 0:
		choose(i)


func choose(i: int) -> void:
	clear_hint()
	if not logic.is_free(i):
		tiles[i].shake()
		clicked.emit("error")
	elif selected == i:
		_deselect()
		clicked.emit("select")
	elif selected >= 0 and logic.kind[selected] == logic.kind[i]:
		var a := selected
		selected = -1
		_match(a, i)
	else:
		_deselect()
		selected = i
		tiles[i].set_selected(true)
		clicked.emit("select")


func _deselect() -> void:
	if selected >= 0:
		tiles[selected].set_selected(false)
	selected = -1


func _match(a: int, b: int) -> void:
	logic.alive[a] = false
	logic.alive[b] = false
	history.append([a, b])
	_refresh()
	var mid := (_spot(a) + _spot(b)) / 2.0
	var left := a if _spot(a).x <= _spot(b).x else b
	for i: int in [a, b]:
		# Une copie s'envole : la vraie tuile reste disponible pour « Annuler ».
		tiles[i].visible = false
		tiles[i].shadow.visible = false
		var ghost := Tile.new()
		ghost.set_symbol(symbols[logic.kind[i]])
		ghost.position = _spot(i)
		_fx.add_child(ghost)
		var side := -1.0 if i == left else 1.0
		var tw := ghost.create_tween()
		tw.tween_property(ghost, "scale", Vector2.ONE * 1.18, 0.1)
		tw.tween_property(ghost, "position", mid + Vector2(side * 215, -50), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(ghost, "position", mid + Vector2(side * 132, 0), 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_interval(0.08)
		tw.tween_property(ghost, "scale", Vector2.ONE * 0.2, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(ghost, "modulate:a", 0.0, 0.2)
		tw.tween_callback(ghost.queue_free)
	var hit := create_tween()
	hit.tween_interval(0.37)
	hit.tween_callback(_burst.bind(mid))
	hit.tween_callback(clicked.emit.bind("match"))
	matched.emit(to_global(mid))
	if logic.remaining() == 0:
		enabled = false
		var done := create_tween()
		done.tween_interval(0.95)
		done.tween_callback(cleared.emit)
	elif logic.find_pair().is_empty():
		enabled = false
		var no_move := create_tween()
		no_move.tween_interval(0.8)
		if logic.needs_spread():
			no_move.tween_callback(func() -> void:
				spreading.emit()
				shuffle(true))
		else:
			no_move.tween_callback(stuck.emit)


func _burst(at: Vector2) -> void:
	var halo := Sprite2D.new()
	halo.texture = HALO
	halo.position = at
	halo.scale = Vector2.ONE * 0.5
	_fx.add_child(halo)
	var tw := halo.create_tween().set_parallel()
	tw.tween_property(halo, "scale", Vector2.ONE * 2.6, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(halo, "modulate:a", 0.0, 0.4)
	tw.chain().tween_callback(halo.queue_free)
	var p := CPUParticles2D.new()
	p.position = at
	p.texture = SPARK
	p.amount = 26
	p.one_shot = true
	p.explosiveness = 1.0
	p.lifetime = 0.75
	p.spread = 180.0
	p.initial_velocity_min = 260.0
	p.initial_velocity_max = 900.0
	p.damping_min = 700.0
	p.damping_max = 1100.0
	p.gravity = Vector2(0, 500)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.5
	p.angular_velocity_max = 300.0
	var g := Gradient.new()
	g.set_color(0, Color("fff3b0"))
	g.set_color(1, Color("ff8a0000"))
	p.color_ramp = g
	p.finished.connect(p.queue_free)
	_fx.add_child(p)
	p.emitting = true


func clear_hint() -> void:
	for i: int in _hinted:
		tiles[i].set_glow(i == selected)
	_hinted.clear()


func hint_visible() -> bool:
	return not _hinted.is_empty()


func hint() -> bool:
	var pair := logic.find_pair()
	if not enabled or pair.is_empty():
		return false
	clear_hint()
	_deselect()
	_hinted = pair
	for i: int in pair:
		tiles[i].set_glow(true, true)
	clicked.emit("hint")
	return true


func undo() -> bool:
	if not enabled or history.is_empty():
		return false
	clear_hint()
	_deselect()
	for i: int in history.pop_back():
		logic.alive[i] = true
		var t: Node2D = tiles[i]
		t.visible = true
		t.shadow.visible = true
		t.body.position = Vector2.ZERO
		t.body.scale = Vector2.ONE * 0.4
		t.set_glow(false)
		t.create_tween().tween_property(t.body, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_refresh()
	clicked.emit("select")
	return true


func shuffle(spread := false) -> void:
	clear_hint()
	_deselect()
	enabled = false
	history.clear()   # les symboles changent : revenir en arrière n'aurait plus de sens
	clicked.emit("shuffle")
	logic.shuffle_remaining(spread)
	var center := Vector2.ZERO
	var live: Array = range(tiles.size()).filter(func(i: int) -> bool: return logic.alive[i])
	for i: int in live:
		center += tiles[i].position / live.size()
	for i: int in live:
		var t: Node2D = tiles[i]
		t.shadow.visible = false
		var tw := t.create_tween()
		tw.tween_property(t, "position", center + Vector2(randf_range(-60, 60), randf_range(-60, 60)), 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(t.set_symbol.bind(symbols[logic.kind[i]]))
		tw.tween_property(t, "position", _spot(i), 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func() -> void:
			_place(i)
			t.shadow.visible = true)
	var done := create_tween()
	done.tween_interval(0.66)
	done.tween_callback(func() -> void:
		_refresh()
		enabled = true)

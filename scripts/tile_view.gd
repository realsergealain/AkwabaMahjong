extends Node2D
## Affichage d'une tuile. L'origine est le centre de la face.

const FACE := Vector2(256, 320)
const DEPTH := Vector2(16, 34)
const TEX := preload("res://assets/tile.png")
const TEX_GLOW := preload("res://assets/tile_glow.png")
const TEX_SHADOW := preload("res://assets/tile_shadow.png")
const BLOCKED := Color(0.70, 0.73, 0.70)

var index := 0
var body := Node2D.new()
var symbol := Sprite2D.new()
var glow := Sprite2D.new()
var shadow := Sprite2D.new()   # placé par le plateau sous toute la couche
var _tween: Tween
var _glow_tween: Tween


func _init() -> void:
	add_child(body)
	glow.texture = TEX_GLOW
	glow.position = Vector2(12, 20)
	glow.visible = false
	body.add_child(glow)
	var base := Sprite2D.new()
	base.texture = TEX
	base.position = Vector2(10, 20)
	body.add_child(base)
	symbol.scale = Vector2(1.08, 1.08)
	body.add_child(symbol)
	shadow.texture = TEX_SHADOW


func set_symbol(tex: Texture2D) -> void:
	symbol.texture = tex


func set_blocked(blocked: bool, animated := true) -> void:
	var target := BLOCKED if blocked else Color.WHITE
	if body.modulate == target:
		return
	if animated:
		create_tween().tween_property(body, "modulate", target, 0.25)
	else:
		body.modulate = target


func _restart() -> Tween:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	return _tween


func set_selected(on: bool) -> void:
	set_glow(on)
	var t := _restart().set_parallel()
	t.tween_property(body, "position", Vector2(-10, -26) if on else Vector2.ZERO, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(body, "scale", Vector2.ONE * (1.07 if on else 1.0), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func set_glow(on: bool, pulses := false) -> void:
	if _glow_tween:
		_glow_tween.kill()
	glow.visible = on
	glow.modulate.a = 1.0
	if on and pulses:
		_glow_tween = create_tween().set_loops()
		_glow_tween.tween_property(glow, "modulate:a", 0.25, 0.4)
		_glow_tween.tween_property(glow, "modulate:a", 1.0, 0.4)


func shake() -> void:
	body.position = Vector2.ZERO
	var t := _restart()
	for dx: float in [14, -12, 9, -6, 0]:
		t.tween_property(body, "position:x", dx, 0.045)

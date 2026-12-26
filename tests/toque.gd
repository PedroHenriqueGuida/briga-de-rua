extends Node
## simula toques no botao de soco: na borda, fora do desenho e dois toques no mesmo quadro
var main: Node
var tc
var f := 0
var just := 0
func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _ev(pos: Vector2, idx: int, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.position = pos; e.index = idx; e.pressed = down
	tc._input(e)
func _physics_process(_d: float) -> void:
	f += 1
	if f == 2:
		for c in main.get_children():
			if c is CanvasLayer:
				for k in c.get_children():
					if k.get_script() == preload("res://scripts/touch_controls.gd"): tc = k
		tc.visible = true
	if Ctl.atk_just: just += 1
	var c: Vector2 = tc.buttons["atk"]["center"] if tc else Vector2.ZERO
	if f == 10: _ev(c + Vector2(120, 0), 1, true); _ev(c + Vector2(120, 0), 1, false)       # borda
	if f == 20: _ev(c + Vector2(0, 175), 1, true); _ev(c + Vector2(0, 175), 1, false)       # fora do desenho, perto
	if f == 30:   # dois toques no mesmo quadro
		_ev(c, 1, true); _ev(c, 1, false); _ev(c, 2, true); _ev(c, 2, false)
	if f == 40: _ev(c, 3, true)          # aperta...
	if f == 41: _ev(c, 3, true)          # ...e aperta de novo sem o soltar chegar
	if f == 60: print("socos detectados: ", just, " (esperado 6)")

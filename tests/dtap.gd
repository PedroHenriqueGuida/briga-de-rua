extends Node
var main: Node
var tc
var f := 0
var log := []
func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _ev(pos: Vector2, idx: int, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.position = pos; e.index = idx; e.pressed = down
	tc._input(e)
func _physics_process(_d: float) -> void:
	f += 1
	var p = main.player
	Ctl.touch_dir = Vector2.ZERO
	main.scooter_t = 99.0
	if f == 2:
		for c in main.get_children():
			if c is CanvasLayer:
				for k in c.get_children():
					if k.get_script() == preload("res://scripts/touch_controls.gd"): tc = k
		tc.visible = true
	var rest := Vector2(270, tc.get_viewport_rect().size.y - 270) if tc else Vector2.ZERO
	# dois toquinhos a direita do joystick e soco
	if f == 10: _ev(rest + Vector2(90, 0), 0, true)
	if f == 13: _ev(rest + Vector2(90, 0), 0, false)
	if f == 18: _ev(rest + Vector2(95, 5), 0, true)
	if f == 21: _ev(rest + Vector2(95, 5), 0, false)
	if f == 26: Ctl.tap("atk")
	if f == 30: log.append("toque duplo + soco: %s energia %.0f" % [p.sprite.animation, p.energia])
	# camera: anda para a direita e para a esquerda e ve a camera mexer
	if f == 100: log.append("cam x %.0f" % main.cam.position.x)
	if f > 100 and f < 160: Ctl.touch_dir = Vector2(1, 0)
	if f == 160: log.append("cam x depois de andar %.0f (jogador %.0f)" % [main.cam.position.x, p.position.x])
	if f > 160 and f < 200: Ctl.touch_dir = Vector2(-1, 0)
	if f == 200: log.append("cam x depois de virar %.0f" % main.cam.position.x)
	if f > 200 and f < 330: Ctl.touch_dir = Vector2(1, -0.2)
	if f == 330: log.append("na onda? %s cam %.0f jogador %.0f" % [main.in_wave, main.cam.position.x, p.position.x])
	if f > 330 and f < 380: Ctl.touch_dir = Vector2(1, 0)
	if f == 380: log.append("durante a onda, andando: cam %.0f jogador %.0f estado %s lock %.0f-%.0f" % [main.cam.position.x, p.position.x, Fighter.S.keys()[p.state], main.lock_l, main.lock_r])
	if f == 381: print("\n".join(log))

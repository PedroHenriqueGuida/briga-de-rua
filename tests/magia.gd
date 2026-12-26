extends Node
## 1) meia-lua bem rapida (1 quadro por direcao). 2) combo de 2 socos + meia-lua + soco.
var main: Node
var f := 0
var casts := []
func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	var p = main.player
	Ctl.touch_dir = Vector2.ZERO
	# teste 1: baixo, frente, soco em 3 quadros seguidos (sem baixo-frente)
	if f == 20: Ctl.touch_dir = Vector2(0, 1)
	if f == 21: Ctl.touch_dir = Vector2(1, 0)
	if f == 22: Ctl.touch_dir = Vector2(1, 0); Ctl.tap("atk")
	# teste 2: combo e no fim meia-lua + soco
	if f in [80, 86]: Ctl.tap("atk")
	if f == 88: Ctl.touch_dir = Vector2(0, 1)
	if f == 89: Ctl.touch_dir = Vector2(0.7, 0.7)
	if f == 90: Ctl.touch_dir = Vector2(1, 0); Ctl.tap("atk")
	var st: String = Fighter.S.keys()[p.state] + "/" + String(p.sprite.animation)
	if casts.is_empty() or casts[-1] != st:
		casts.append(st)
	if f == 130:
		print(casts)

extends Node
## faz 4 magias seguidas: as 2 primeiras saem, depois falta energia
var main: Node
var f := 0
var n := 0
var log := []
func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	var p = main.player
	Ctl.touch_dir = Vector2.ZERO
	for base in [10, 80, 150, 220]:
		if f == base: Ctl.touch_dir = Vector2(0, 1)
		if f == base + 1: Ctl.touch_dir = Vector2(1, 0)
		if f == base + 2: Ctl.touch_dir = Vector2(1, 0); Ctl.tap("atk")
		if f == base + 6: log.append("tentativa em %d: %s energia=%.0f" % [base, Fighter.S.keys()[p.state] + "/" + String(p.sprite.animation), p.energia])
	if f == 260: print("\n".join(log))

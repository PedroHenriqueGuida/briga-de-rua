extends Node
var main: Node
var f := 0
var e
func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	var p = main.player
	Ctl.touch_dir = Vector2.ZERO
	if f == 5:
		e = load("res://scripts/enemy.gd").new()
		e.level = main
		e.position = p.position + Vector2(25, 0)   # bem colado
		main.enemies.append(e)
		main.actors.add_child(e)
	if e and is_instance_valid(e): e.cooldown = 99.0; e.position.x = p.position.x + 25
	if f == 10: Ctl.touch_dir = Vector2(0, 1)
	if f == 11: Ctl.touch_dir = Vector2(1, 0)
	if f == 12: Ctl.touch_dir = Vector2(1, 0); Ctl.tap("atk")
	if f == 60: print("hp do inimigo colado: ", e.hp, " estado: ", Fighter.S.keys()[e.state])

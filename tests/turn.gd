extends Node
var main: Node
var f := 0
func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	var p = main.player
	Ctl.touch_dir = Vector2.ZERO
	if f == 10: Ctl.tap("atk")
	if f >= 16 and f <= 20: Ctl.touch_dir = Vector2(-1, 0)
	if f == 17: Ctl.tap("atk")
	if f == 24: Ctl.touch_dir = Vector2(1, 0)
	if f == 24: Ctl.tap("atk")
	if f >= 9 and f <= 34:
		print(f, " facing=", p.facing, " anim=", p.sprite.animation, " fr=", p.sprite.frame, " st=", Fighter.S.keys()[p.state])

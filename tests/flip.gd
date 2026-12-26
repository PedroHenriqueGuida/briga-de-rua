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
	if f == 10: Ctl.tap("jump")
	if f >= 8 and f < 60: Ctl.touch_dir = Vector2(1, 0)
	if f >= 10 and f < 50 and f % 2 == 0:
		print(f, " ", Fighter.S.keys()[p.state], " ", p.sprite.animation, " fr=", p.sprite.frame, " z=%.0f spd=%.1f" % [p.z, p.anim_speed])

extends Node
var main: Node
var f := 0
func _ready() -> void:
	Ctl.fase = 2
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	if f in [60, 200]:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("/home/claude/porto_%d.jpg" % f, 0.85)
	if f > 210: get_tree().quit()

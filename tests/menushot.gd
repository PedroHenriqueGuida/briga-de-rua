extends Node
var f := 0
func _ready() -> void:
	Ctl.fase = 1
	add_child(load("res://scenes/menu.tscn").instantiate())
func _physics_process(_d: float) -> void:
	f += 1
	if f == 40:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("/home/claude/menu_%s.jpg" % OS.get_environment("TAG"), 0.85)
		get_tree().quit()

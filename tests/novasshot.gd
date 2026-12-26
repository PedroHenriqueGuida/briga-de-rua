extends "res://tests/novas.gd"
func _physics_process(delta: float) -> void:
	super(delta)
	if f in [40, 46, 150, 158]:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("/home/claude/nv_%d.jpg" % f, 0.85)

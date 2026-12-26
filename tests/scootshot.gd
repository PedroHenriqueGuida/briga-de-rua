extends "res://tests/scoot.gd"
func _physics_process(delta: float) -> void:
	super(delta)
	if f in [50, 92, 366, 380]:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("/home/claude/sc_%d.jpg" % f, 0.85)

extends "res://tests/magia2.gd"
func _physics_process(delta: float) -> void:
	super(delta)
	if f >= 50 and f <= 95 and f % 3 == 0:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("/home/claude/mg_%d.jpg" % f, 0.85)

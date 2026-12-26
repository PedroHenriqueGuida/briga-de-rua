extends "res://tests/bot.gd"
func _physics_process(delta: float) -> void:
	super(delta)
	if f == 2:
		for c in main.get_children():
			if c is CanvasLayer:
				for k in c.get_children():
					if k.get_script() == preload("res://scripts/touch_controls.gd"):
						k.visible = true
	if f in [150, 260, 330, 420, 900]:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("/home/claude/shot_%d.jpg" % f, 0.85)

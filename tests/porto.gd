extends "res://tests/bot.gd"
func _ready() -> void:
	Ctl.fase = 2
	if OS.get_environment("LEVE") != "": Ctl._set_leve(true)
	super()
func _physics_process(delta: float) -> void:
	super(delta)
	if f == 40: main.chuva.comecar()
	if f in [30, 330]:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("/home/claude/porto_%d.jpg" % f, 0.85)

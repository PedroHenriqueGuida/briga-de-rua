extends Node
## anda para o fundo e para a frente e tira fotos do giro
var main: Node
var f := 0
func _ready() -> void:
	Ctl.fase = 0
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	main.scooter_t = 99.0; main.bebada_t = 99.0
	var p = main.player
	Ctl.touch_dir = Vector2.ZERO
	if f > 40 and f < 75: Ctl.touch_dir = Vector2(0, 1)      # desce (vem para a camera)
	if f > 110 and f < 150: Ctl.touch_dir = Vector2(0, -1)   # sobe (vai para o fundo)
	if f > 185 and f < 220: Ctl.touch_dir = Vector2(-0.3, -1)
	if f in [30, 70, 145, 215]:
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.save_jpg("/home/claude/giro_%d.jpg" % f, 0.9)
		print("f", f, " giro=", p.giro, " facing=", p.facing)
	if f > 225: get_tree().quit()

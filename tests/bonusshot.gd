extends Node
var b: Node
var f := 0
func _ready() -> void:
	Ctl.fase = 1
	if OS.get_environment("CH") != "": Ctl.personagem = OS.get_environment("CH")
	b = load("res://scenes/bonus.tscn").instantiate()
	add_child(b)
func _physics_process(_d: float) -> void:
	f += 1
	b.invul_t = 99.0
	if f in [140, 330, 600] or f in [141, 331, 601]:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("/home/claude/bn_%s_%d.jpg" % [OS.get_environment("TAG"), f], 0.85)
	if f > 610: get_tree().quit()

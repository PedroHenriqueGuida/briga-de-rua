extends Node
var m: Node
var f := 0
func _ready() -> void:
	m = load("res://scenes/menu.tscn").instantiate()
	add_child(m)
func _physics_process(_d: float) -> void:
	f += 1
	if f == 20:
		m._tap(m.cards[1]["centro"])
	if f == 30:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("/home/claude/menu.jpg", 0.85)
		print("escolhido=", Ctl.personagem)

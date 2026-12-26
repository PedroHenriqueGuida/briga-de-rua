extends Node
## luta com inimigos e itens perto, para ver o volume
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
	if f == 10:
		for i in 2:
			var e = load("res://scripts/enemy.gd").new(); e.level = main
			main.enemies.append(e); main.actors.add_child(e)
			e.position = p.position + Vector2(260 + i * 180, -40 + i * 70)
		var i := 0
		for k in main.ITEMS.keys().slice(0, 3):
			var it = load("res://scripts/item.gd").new()
			it.kind = k; it.level = main
			it.position = p.position + Vector2(-120 + 130 * i, 70)
			main.actors.add_child(it)
			i += 1
	for e in main.enemies:
		if is_instance_valid(e): e.cooldown = 99.0; e.token_cd = 99.0
	if f == 60:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("/home/claude/volshot.jpg", 0.9)
		get_tree().quit()

extends Node
var f := 0
var a: AnimatedSprite2D
func _ready() -> void:
	var bg := ColorRect.new(); bg.color = Color(0.3,0.3,0.3); bg.size = Vector2(4000,2000); add_child(bg)
	var x := 200
	for nome in ["hundalto", "pedro"]:
		for anim in ["walk", "flip"]:
			var s := AnimatedSprite2D.new()
			s.sprite_frames = Sprites.frames_for(nome)
			s.position = Vector2(x, 300); x += 330
			s.play(anim)
			add_child(s)
	var b := AnimatedSprite2D.new(); b.sprite_frames = Sprites.frames_for("bebada1"); b.position = Vector2(x, 300); b.play("walk"); add_child(b)
func _process(_d: float) -> void:
	f += 1
	if f in [12, 25]:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("/home/claude/ws_%d.jpg" % f, 0.85)

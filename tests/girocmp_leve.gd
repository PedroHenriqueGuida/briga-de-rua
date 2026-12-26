extends Node2D
var f := 0
func _ready() -> void:
	Ctl._set_leve(true)
	var bg := ColorRect.new(); bg.color = Color(0.75, 0.78, 0.8); bg.size = Vector2(1920, 1080); add_child(bg)
	var row := 0
	for ch in ["hundalto", "pedro"]:
		var i := 0
		for g in [-1.0, 0.0, 1.0, 2.0]:
			var a := AnimatedSprite2D.new()
			a.sprite_frames = Sprites.frames_for(ch)
			a.animation = "walk"; a.frame = 1; a.pause()
			a.centered = false; a.offset = -Sprites.foot()
			a.scale = Vector2(1.5, 1.5)
			a.position = Vector2(250 + i * 470, 500 + row * 500)
			if g > 1.5:
				a.flip_h = true
				g = 1.0 * -1.0   # virado para a esquerda, indo para o fundo: giro = g * facing
			
			var m := ShaderMaterial.new(); m.shader = load("res://shaders/giro.gdshader")
			m.set_shader_parameter("giro", g)
			m.set_shader_parameter("espelho", -1.0 if a.flip_h else 1.0)
			a.material = m
			add_child(a)
			i += 1
		row += 1
func _process(_d: float) -> void:
	f += 1
	if f == 5:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("/home/claude/girocmp_leve.jpg", 0.9)
		get_tree().quit()

extends Node
## Chuva: a tela escurece, duas camadas de pingos caem na diagonal (longe e perto),
## respingos no chao, pocas aparecendo e relampago de vez em quando. Tudo imagem pronta;
## os pingos sao uma textura que repete e so desliza (nada e desenhado na hora).

var level: Node
var forca := 0.0          # 0 = sem chuva, 1 = chuva forte (vai subindo devagar)
var alvo := 0.0
var camada: CanvasLayer
var escuro: ColorRect
var longe: TextureRect
var perto: TextureRect
var t := 0.0
var respingo_t := 0.0
var raio_t := 6.0
var respingo_frames: SpriteFrames
var pocas: Array = []
var chao_fx: Node2D       # fica entre o cenario e os lutadores (as pocas ficam por baixo deles)
var nuvens: Array = []    # camadas de nuvem/ceu para escurecer


func _ready() -> void:
	camada = CanvasLayer.new()
	camada.layer = 5       # por cima do mundo, por baixo do HUD (10) e dos controles (20)
	add_child(camada)
	escuro = ColorRect.new()
	escuro.color = Color(0.08, 0.1, 0.18, 0.0)
	escuro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camada.add_child(escuro)
	longe = _pingos("chuva_longe.png")
	perto = _pingos("chuva_perto.png")
	respingo_frames = SpriteFrames.new()
	respingo_frames.set_animation_speed("default", 16.0)
	respingo_frames.set_animation_loop("default", false)
	var tex: Texture2D = load("res://assets/sprites/respingo.png")
	for i in 4:
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(i * 80, 0, 80, 50)
		respingo_frames.add_frame("default", at)


func _pingos(file: String) -> TextureRect:
	var r := TextureRect.new()
	r.texture = load("res://assets/sprites/" + file)
	r.stretch_mode = TextureRect.STRETCH_TILE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.modulate.a = 0.0
	camada.add_child(r)
	return r


func comecar() -> void:
	alvo = 1.0
	level.show_msg("COMEÇOU A CHOVER!", 1.8)
	# pocas espalhadas pelo chao da arena
	var x0: float = level.cam.position.x - 900.0
	for i in 14:
		var p := Sprite2D.new()
		p.texture = load("res://assets/sprites/poca%d.png" % (i % 3 + 1))
		p.position = Vector2(x0 + i * randf_range(260.0, 420.0), randf_range(level.walk_top(0) + 20.0, level.walk_bottom(0) - 10.0))
		p.modulate.a = 0.0
		chao_fx.add_child(p)
		pocas.append(p)


func _process(delta: float) -> void:
	forca = move_toward(forca, alvo, delta * 0.25)     # leva uns 4 s para engrossar
	if forca <= 0.0:
		return
	t += delta
	var vs: Vector2 = level.get_viewport_rect().size
	escuro.size = vs
	escuro.color.a = 0.32 * forca
	# os pingos deslizam na diagonal (a textura repete); a de perto mais rapida
	longe.visible = not Ctl.leve        # modo leve: uma camada de pingos so
	for par in [[longe, 900.0, 0.55], [perto, 1500.0, 0.75]]:
		if not par[0].visible:
			continue
		var r: TextureRect = par[0]
		r.size = vs + Vector2(1024, 1024)
		var d := fmod(t * float(par[1]), 512.0)
		r.position = Vector2(-512.0 + fmod(d * 0.28, 512.0), -512.0 + d)
		r.modulate.a = float(par[2]) * forca
	for p in pocas:
		p.modulate.a = minf(1.0, forca * 1.2)
	for n in nuvens:
		var k := 1.0 - 0.45 * forca
		n.modulate = Color(k, k, k * 1.05)
	# respingos no chao, perto da camera
	respingo_t -= delta
	while respingo_t <= 0.0:
		respingo_t += (0.07 if Ctl.leve else 0.035) / maxf(forca, 0.1)
		var s := _respingo_livre()
		var half: float = level._vis().x * 0.5
		s.position = Vector2(level.cam.position.x + randf_range(-half, half),
			randf_range(level.walk_top(0) - 140.0, level.walk_bottom(0) + 20.0))
		s.modulate.a = 0.85
		s.visible = true
		s.frame = 0
		s.play("default")
	# relampago de vez em quando
	raio_t -= delta
	if raio_t <= 0.0 and forca > 0.8:
		raio_t = randf_range(7.0, 14.0)
		_relampago()


# respingos: reserva reaproveitada (nao cria e apaga 30 por segundo)
var _respingos: Array = []


func _respingo_livre() -> AnimatedSprite2D:
	for r in _respingos:
		if not r.visible:
			return r
	var s := AnimatedSprite2D.new()
	s.sprite_frames = respingo_frames
	s.animation_finished.connect(s.hide)
	chao_fx.add_child(s)
	_respingos.append(s)
	return s


func _relampago() -> void:
	var f: ColorRect = level.flash
	var tw := create_tween()
	tw.tween_property(f, "color", Color(1, 1, 1, 0.75), 0.04)
	tw.tween_property(f, "color", Color(1, 1, 1, 0.05), 0.08)
	tw.tween_property(f, "color", Color(1, 1, 1, 0.55), 0.04)
	tw.tween_property(f, "color", Color(1, 1, 1, 0.0), 0.35)
	level.shake(5.0)

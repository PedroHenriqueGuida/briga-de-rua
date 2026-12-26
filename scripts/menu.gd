extends Node2D
## Menu de escolha de personagem: cartoes grandes para tocar com o dedo.
## Toque num cartao para escolher e em JOGAR para comecar (teclado: setas + J/Enter).

var ids: Array = []
var cards: Array = []       # [{fundo, sprite, nome, centro}]
var sel := 0
var jogar: Sprite2D
var tex_card: Texture2D
var tex_sel: Texture2D
var fundo: Node2D
var titulo: Label
var sub: Label
var started := false


func _ready() -> void:
	Ctl.trocou_cena(false)
	ids = Ctl.PERSONAGENS.keys()
	sel = maxi(0, ids.find(Ctl.personagem))
	tex_card = load("res://assets/sprites/cartao.png")
	tex_sel = load("res://assets/sprites/cartao_sel.png")
	fundo = Node2D.new()
	add_child(fundo)
	for f in ["1_ceu.png", "2b_predios_longe.png", "2c_predios_meio.png", "3_predios.png", "4_chao.png", "4b_chao_extra.png"]:
		var s := Sprite2D.new()
		s.texture = load("res://assets/cenario/" + f)
		s.centered = false
		if f == "4b_chao_extra.png":
			s.position.y = 1080.0
		fundo.add_child(s)
		if f == "1_ceu.png":
			# ceu pequeno (512) esticado para 2048; nuvens por cima no tamanho normal
			s.position.y = 1080.0 - 2048.0
			s.scale = Vector2.ONE * (2048.0 / s.texture.get_width())
			for n in [["1b_nuvens_longe.png", -750.0], ["1c_nuvens_perto.png", -640.0]]:
				var nv := Sprite2D.new()
				nv.texture = load("res://assets/cenario/" + n[0])
				nv.centered = false
				nv.position.y = n[1]
				fundo.add_child(nv)
	for c in preload("res://scripts/frente_dados.gd").CAMADAS:
		var fs := Sprite2D.new()
		fs.texture = load("res://assets/cenario/" + c[0])
		fs.centered = false
		fs.position.y = 1075.0 + float(c[1])
		fundo.add_child(fs)
	var escuro := ColorRect.new()
	escuro.color = Color(0, 0, 0, 0.45)
	escuro.size = Vector2(6000, 8000)
	add_child(escuro)
	titulo = _label(110, Color(1, 0.85, 0.2))
	titulo.text = "BRIGA DE RUA"
	sub = _label(52, Color.WHITE)
	sub.text = "ESCOLHA SEU LUTADOR"
	for id in ids:
		var c := {}
		c["fundo"] = Sprite2D.new()
		c["fundo"].texture = tex_card
		add_child(c["fundo"])
		var a := AnimatedSprite2D.new()
		a.sprite_frames = Sprites.frames_for(id)
		a.scale = Vector2(1.7, 1.7)
		a.play("idle")
		add_child(a)
		c["sprite"] = a
		var l := _label(64, Color.WHITE)
		l.text = Ctl.PERSONAGENS[id]["nome"]
		c["nome"] = l
		cards.append(c)
	jogar = Sprite2D.new()
	jogar.texture = load("res://assets/sprites/btn_jogar.png")
	add_child(jogar)
	_cria_fases()
	_layout()
	get_viewport().size_changed.connect(_layout)
	_select(sel)


func _label(size: int, cor: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 14)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(l)
	return l


func _vs() -> Vector2:
	return get_viewport_rect().size


func _layout() -> void:
	var vs := _vs()
	# cenario cobrindo a tela
	var k := maxf(vs.x / 2048.0, vs.y / 1080.0)
	if vs.y > vs.x:
		k = vs.x / 1300.0                     # em pe: recorta e centraliza a rua
	fundo.scale = Vector2(k, k)
	fundo.position = Vector2(0, maxf(0.0, vs.y / 2.0 - 760.0 * k))
	var em_pe := vs.y > vs.x
	var u := 1.5 if em_pe else 1.0
	for l in [titulo, sub]:
		l.scale = Vector2(u, u)
		l.size = Vector2(vs.x / u, l.size.y)
	var n := cards.size()
	var centros := []
	if em_pe:
		# em pe: cartoes um embaixo do outro, tudo maior
		var y0 := vs.y / 2.0 - (n - 1) * 600.0 * u / 2.0 + 40.0
		titulo.position = Vector2(0, y0 - 560.0 * u)
		sub.position = Vector2(0, y0 - 440.0 * u)
		for i in n:
			centros.append(Vector2(vs.x / 2.0, y0 + i * 600.0 * u))
		_fases_y = centros[-1].y + 360.0 * u
		jogar.position = Vector2(vs.x / 2.0, centros[-1].y + 520.0 * u)
	else:
		var oy := maxf(0.0, (vs.y - 1080.0) / 2.0)
		titulo.position = Vector2(0, 20 + oy)
		sub.position = Vector2(0, 140 + oy)
		for i in n:
			centros.append(Vector2(vs.x / 2.0 + (i - (n - 1) / 2.0) * 700.0, 515 + oy))
		_fases_y = 850 + oy
		jogar.position = Vector2(vs.x / 2.0, 1080 - 88 + oy)
	jogar.scale = Vector2(u, u)
	# botoes de fase, lado a lado, entre os lutadores e o JOGAR
	var kf := 0.8 * u
	var nf := fase_btns.size()
	for i in nf:
		var b: Dictionary = fase_btns[i]
		var c := Vector2(vs.x / 2.0 + (i - (nf - 1) / 2.0) * 360.0 * u, _fases_y)
		b["centro"] = c
		b["k"] = kf
		b["fundo"].position = c
		b["fundo"].scale = Vector2(kf, kf)
		b["nome"].scale = Vector2(kf, kf)
		b["nome"].size = Vector2(400, 70)
		b["nome"].position = c - Vector2(200, 34) * kf
	for i in n:
		var center: Vector2 = centros[i]
		var c: Dictionary = cards[i]
		c["centro"] = center
		c["u"] = u
		c["fundo"].position = center
		c["fundo"].scale = Vector2(1, 0.72) * u
		c["sprite"].position = center + Vector2(0, -75) * u
		c["sprite"].scale = Vector2(1.7, 1.7) * u
		c["nome"].scale = Vector2(u, u)
		c["nome"].size = Vector2(600, 80)
		c["nome"].position = center + Vector2(-300, 172) * u


func _cria_fases() -> void:
	var lista: Array = preload("res://scripts/fases.gd").lista()
	for i in lista.size():
		var f := Sprite2D.new()
		add_child(f)
		var l := _label(52, Color.WHITE)
		l.text = lista[i]["nome"]
		fase_btns.append({"fundo": f, "nome": l})
	_fase_select(Ctl.fase)


func _fase_select(i: int) -> void:
	Ctl.fase = clampi(i, 0, fase_btns.size() - 1)
	for j in fase_btns.size():
		fase_btns[j]["fundo"].texture = load("res://assets/sprites/pill_on.png" if j == Ctl.fase else "res://assets/sprites/pill_off.png")


func _select(i: int) -> void:
	sel = clampi(i, 0, cards.size() - 1)
	for j in cards.size():
		var c: Dictionary = cards[j]
		var on := j == sel
		c["fundo"].texture = tex_sel if on else tex_card
		c["sprite"].play("walk" if on else "idle")
		c["sprite"].modulate = Color.WHITE if on else Color(0.7, 0.7, 0.7)
	Ctl.personagem = ids[sel]


func _start() -> void:
	if started:
		return
	started = true
	Ctl.personagem = ids[sel]
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _tap(p: Vector2) -> void:
	var u: float = jogar.scale.x
	if absf(p.x - jogar.position.x) < 240.0 * u and absf(p.y - jogar.position.y) < 85.0 * u:
		_start()
		return
	for i in fase_btns.size():
		var fb: Dictionary = fase_btns[i]
		if absf(p.x - fb["centro"].x) < 200.0 * fb["k"] and absf(p.y - fb["centro"].y) < 75.0 * fb["k"]:
			_fase_select(i)
			return
	for i in cards.size():
		var c: Vector2 = cards[i]["centro"]
		if absf(p.x - c.x) < 320.0 * u and absf(p.y - c.y) < 260.0 * u:
			if i == sel:
				_start()          # tocar de novo no escolhido tambem comeca
			else:
				_select(i)
			return


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_tap(event.position)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_tap(event.position)


func _physics_process(_d: float) -> void:
	if Ctl.dir.x < -0.5 and not _held:
		_select(sel - 1)
	elif Ctl.dir.x > 0.5 and not _held:
		_select(sel + 1)
	_held = absf(Ctl.dir.x) > 0.5
	if Ctl.atk_just or Input.is_physical_key_pressed(KEY_ENTER):
		_start()
	if Ctl.jump_just:          # teclado: PULO troca a fase
		_fase_select((Ctl.fase + 1) % fase_btns.size())


var _held := false
var fase_btns: Array = []    # [{fundo, nome, centro, k}]
var _fases_y := 850.0

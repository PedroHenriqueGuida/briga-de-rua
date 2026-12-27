extends Node2D
## Fase bonus de trotinete, estilo Turbo Tunnel do Battletoads, em vista diagonal.
## Mundo: u = avanco na pista, v = lado (faixas), z = altura do pulo.
## Tela = FWD*u + LAT*v + (0, -z). Tudo e imagem pronta (assets/bonus/), nada e desenhado por quadro.
## Comandos: esquerda/direita (ou cima/baixo) troca de faixa, PULO ou SOCO pula.
## Segurar PULO na hora de pisar no doidao da um quique bem alto, que passa por cima de carro.
## Pular em cima dos doidoes de trotinete derruba eles; bater de lado derruba voce.

const D = preload("res://scripts/bonus_dados.gd")
const TouchScript = preload("res://scripts/touch_controls.gd")
const DIR := "res://assets/bonus/"

const FIM := 52000.0                 # comprimento da corrida
const VEL_INICIO := 680.0
const VEL_FIM := 1080.0
const VEL_LADO := 980.0           # troca de faixa rapida
const LADO_SENSIB := 2.2           # pouco arrasto no direcional ja da a velocidade toda de lado
const TROT_K := 0.66               # tamanho da trotinete em relacao ao piloto
const FAIXAS := [-126.0, 0.0, 126.0]
const V_MAX := 158.0
const GRAV := 2800.0
const PULO := 980.0
const PULO_RAMPA := 1350.0
const PISAO_QUIQUE := 1080.0       # quique depois de pisar no doidao: passa uma barreira logo em seguida
const PISAO_SUPER := 1420.0        # segurando (ou apertou) PULO na pisada: quica bem alto, passa por cima de carro
const ALTURA_CARRO := 130.0        # acima disso passa por cima do carro
const PULO_EXTRA := 950.0          # pulo extra no ar que a pisada da
const ESCALA := 1.05                 # tamanho da trotinete + piloto
const PUNHO := {"pedro": Vector2(82, -152), "hundalto": Vector2(92, -216)}

# jogador
var pu := 0.0
var pv := 0.0
var z := 0.0
var vz := 0.0
var vel := 0.0
var caido_t := 0.0
var invul_t := 0.0
var pulo_buf := 0.0
var pulo_extra := false       # ganho ao pisar num inimigo: um pulo no ar
var quique_alto := false      # subindo do quique da pisada: segurando PULO a gravidade e menor (vai mais longe)
var comecou := false
var terminou := false
var inicio_t := 2.2

var moedas := 0
var moedas_total := 0
var pisoes := 0
var batidas := 0
var pontos := 0
var combo := 0              # pisadas seguidas sem encostar no chao
var melhor_combo := 0
const COMBO_PREMIO := 4     # a partir daqui ganha premio

var objs: Array = []        # pista inteira: {u, v, tipo, ...}
var prox_obj := 0           # proximo objeto ainda nao criado
var vivos: Array = []       # objetos na tela
var blocos := {}            # k -> Sprite2D do bloco de rua

var pista: Node2D
var chao_fx: Node2D
var sombras: Node2D
var atores: Node2D
var textos: Node2D
var cam: Camera2D
var jogador: Node2D
var corpo: Node2D
var piloto: AnimatedSprite2D
var sombra_j: Sprite2D
var moeda_sf: SpriteFrames
var respingo_sf: SpriteFrames
var tremor := 0.0
# ilusao de giro ao trocar de faixa (shaders/giro.gdshader)
const GIRO_SHADER := preload("res://shaders/giro.gdshader")
var giro := 0.0
var pv_ant := 0.0
var giro_mats: Array = []

var hud_root: Control
var lbl_moedas: Label
var lbl_pontos: Label
var barra_fundo: ColorRect
var barra: ColorRect
var msg: Label
var msg_t := 0.0
var _hud_moedas := -1
var _hud_pontos := -1
var _voando: Array = []     # reserva de textos voando reaproveitados


static func proj(u: float, v: float, zz := 0.0) -> Vector2:
	return D.FWD * u + D.LAT * v + Vector2(0.0, -zz)


func _ready() -> void:
	Ctl.trocou_cena(true)
	randomize()
	var fundo := CanvasLayer.new()
	fundo.layer = -10
	add_child(fundo)
	var ceu := TextureRect.new()
	ceu.texture = load("res://assets/cenario/1_ceu.png")
	ceu.set_anchors_preset(Control.PRESET_FULL_RECT)
	ceu.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ceu.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	fundo.add_child(ceu)

	pista = _camada(-1000)
	chao_fx = _camada(-60)
	sombras = _camada(-50)
	atores = _camada(0)
	atores.y_sort_enabled = true
	textos = _camada(60)
	cam = Camera2D.new()
	add_child(cam)
	cam.make_current()

	moeda_sf = _tira("moeda.png", 6, 64, 64, 12.0, true)
	respingo_sf = _tira_de("res://assets/sprites/respingo.png", 4, 80, 50, 18.0, false)
	_cria_jogador()
	_gera_pista()
	_hud()
	var cl := CanvasLayer.new()
	cl.layer = 20
	add_child(cl)
	cl.add_child(TouchScript.new())
	get_viewport().size_changed.connect(_ajusta_tela)
	_ajusta_tela()
	vel = 0.0
	_msg("BÔNUS: TROTINETE!\nPULE OS OBSTÁCULOS\nPISE NOS DOIDÕES", 2.4)
	_atualiza_mundo(0.0)


func _camada(zi: int) -> Node2D:
	var n := Node2D.new()
	n.z_index = zi
	add_child(n)
	return n


func _spr(nome: String, pai: Node) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(DIR + nome)
	s.centered = false
	s.offset = -D.ANCORAS[nome]
	pai.add_child(s)
	return s


func _tira(arq: String, n: int, w: int, h: int, fps: float, loop: bool) -> SpriteFrames:
	return _tira_de(DIR + arq, n, w, h, fps, loop)


func _tira_de(caminho: String, n: int, w: int, h: int, fps: float, loop: bool) -> SpriteFrames:
	var sf := SpriteFrames.new()
	var tex: Texture2D = load(caminho)
	sf.set_animation_speed("default", fps)
	sf.set_animation_loop("default", loop)
	for i in n:
		var a := AtlasTexture.new()
		a.atlas = tex
		a.region = Rect2(i * w, 0, w, h)
		sf.add_frame("default", a)
	return sf


# ------------------------------------------------------------------ jogador
func _cria_jogador() -> void:
	sombra_j = _spr("sombra.png", sombras)
	sombra_j.modulate = Color(1, 1, 1, 0.8)        # sombra forte: mostra bem onde ele esta
	jogador = Node2D.new()
	atores.add_child(jogador)
	corpo = Node2D.new()
	corpo.scale = Vector2(ESCALA, ESCALA)
	jogador.add_child(corpo)
	var ch := Ctl.personagem
	var rs := 0.78
	var tk := TROT_K
	var pe := Vector2(-14.0, -35.0) * tk
	var garfo := Vector2(76.0, -37.0) * tk
	var punho: Vector2 = pe + PUNHO.get(ch, Vector2(82, -152)) * rs
	# guidao: a haste vai do garfo ate a mao do piloto
	var haste := _spr("trot_haste.png", corpo)
	haste.position = garfo
	var d := punho - garfo
	haste.rotation = atan2(d.x, -d.y)
	haste.scale = Vector2(tk, d.length() / 200.0)
	Volume.aplicar(haste, 10.0, 4)
	var base := _spr("trot_base.png", corpo)
	base.material = _giro_mat(72.0)
	base.material.set_shader_parameter("camadas", 0)     # a tabua usa copias (a imagem e justa)
	Volume.aplicar(base, 14.0, 5)
	base.material.set_shader_parameter("quadro_min", Vector2(-90, -4))
	base.material.set_shader_parameter("quadro_max", Vector2(90, 46))
	base.position = Vector2(0.0, -31.0) * tk
	base.scale = Vector2(tk, tk)
	piloto = AnimatedSprite2D.new()
	piloto.sprite_frames = Sprites.frames_for(ch)
	piloto.centered = false
	piloto.offset = -Sprites.foot()
	piloto.scale = Vector2(rs, rs)
	piloto.position = pe
	piloto.material = _giro_mat(70.0)
	corpo.add_child(piloto)
	_pose_pilotando()


func _giro_mat(meia: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = GIRO_SHADER
	m.set_shader_parameter("meia", meia)
	m.set_shader_parameter("forca", 0.15)
	giro_mats.append(m)
	return m


func _pose_pilotando() -> void:
	# o quadro do soco tem o braco esticado para frente: segura o guidao
	piloto.animation = "atk1"
	piloto.frame = 2
	piloto.pause()


func _hud() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 10
	add_child(hud)
	hud_root = Control.new()
	hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(hud_root)
	lbl_moedas = _label(54)
	hud_root.add_child(lbl_moedas)
	lbl_pontos = _label(54)
	lbl_pontos.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hud_root.add_child(lbl_pontos)
	barra_fundo = ColorRect.new()
	barra_fundo.color = Color(0, 0, 0, 0.45)
	hud_root.add_child(barra_fundo)
	barra = ColorRect.new()
	barra.color = Color(1.0, 0.78, 0.15)
	hud_root.add_child(barra)
	msg = _label(84)
	msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hud_root.add_child(msg)


func _label(size: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 14)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _em_pe() -> bool:
	var vs := get_viewport_rect().size
	return vs.y > vs.x


func _ajusta_tela() -> void:
	var vs := get_viewport_rect().size
	var zz := vs.x / 900.0 if _em_pe() else vs.y / 850.0
	cam.zoom = Vector2(zz, zz)
	var k := 2.4 if _em_pe() else 1.0
	for l in [lbl_moedas, lbl_pontos]:
		l.add_theme_font_size_override("font_size", int(54 * k))
	msg.add_theme_font_size_override("font_size", int(84 * k))
	var topo := 30.0 * k + (60.0 if _em_pe() else 0.0)
	lbl_moedas.position = Vector2(40, topo)
	lbl_moedas.size = Vector2(vs.x * 0.5, 80 * k)
	lbl_pontos.position = Vector2(vs.x * 0.5 - 40, topo)
	lbl_pontos.size = Vector2(vs.x * 0.5, 80 * k)
	barra_fundo.position = Vector2(40, topo + 85 * k)
	barra_fundo.size = Vector2(vs.x - 80, 18 * k)
	barra.position = barra_fundo.position
	barra.size = Vector2(0, 18 * k)
	msg.position = Vector2(0, vs.y * 0.18)
	msg.size = Vector2(vs.x, vs.y * 0.4)


func _msg(t: String, dur: float) -> void:
	msg.text = t
	msg.visible = true
	msg_t = dur


func _texto_voando(t: String, u: float, v: float, zz: float, cor: Color) -> void:
	var l: Label = null
	for x in _voando:
		if not x.visible:
			l = x
			break
	if l == null:
		if _voando.size() < 8:
			l = _label(60)
			l.size = Vector2(280, 80)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			textos.add_child(l)
		else:
			l = _voando.pop_front()
		_voando.append(l)
	if l.has_meta("tw"):
		var antigo: Tween = l.get_meta("tw")
		if antigo and antigo.is_valid():
			antigo.kill()
	l.text = t
	l.add_theme_color_override("font_color", cor)
	l.position = proj(u, v, zz) - Vector2(140, 40)
	l.modulate.a = 1.0
	l.visible = true
	var tw := create_tween()
	tw.tween_property(l, "position:y", l.position.y - 120.0, 0.8)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.8).set_delay(0.3)
	tw.tween_callback(l.hide)
	l.set_meta("tw", tw)


# ------------------------------------------------------------------ pista
func _gera_pista() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 2026
	var u := 2000.0
	while u < FIM - 1500.0:
		var dif := u / FIM
		var vel_aqui := lerpf(VEL_INICIO, VEL_FIM, dif)
		var lane := r.randi_range(0, 2)
		var outra := (lane + r.randi_range(1, 2)) % 3
		var p := r.randf()
		if p < 0.13:
			_obj(u, FAIXAS[lane], "cone")
		elif p < 0.24:
			_obj(u, FAIXAS[lane], "cone")
			_obj(u, FAIXAS[outra], "cone")
		elif p < 0.36:
			_obj(u, FAIXAS[lane], "barreira")
			_fila_moedas(u - 250.0, FAIXAS[outra], 4, 40.0)
		elif p < 0.44 and dif > 0.12:
			for f in FAIXAS:
				_obj(u, f, "barreira")         # barreira na rua inteira: tem que pular
		elif p < 0.56:
			_obj(u, FAIXAS[lane], "carro")
			_fila_moedas(u - 300.0, FAIXAS[outra], 6, 40.0)
			u += 260.0
		elif p < 0.63 and dif > 0.2:
			_obj(u, FAIXAS[lane], "carro")
			_obj(u, FAIXAS[outra], "cone")
			u += 260.0
		elif p < 0.70:
			_obj(u, FAIXAS[lane], "poca")
			if r.randf() < 0.5:
				_obj(u + 120.0, FAIXAS[outra], "poca")
		elif p < 0.80:
			_obj(u, FAIXAS[lane], "rampa", {"id": u})
			# moedas no arco do pulo da rampa (na hora do pulo elas se encaixam no arco de verdade)
			for i in 9:
				var t := (i + 1) * 0.11
				_obj(u + 70.0 + vel_aqui * t, FAIXAS[lane], "moeda", {"z": 48.0 + PULO_RAMPA * t - 0.5 * GRAV * t * t, "rampa": u, "t": t})
			u += vel_aqui * 0.6
		elif p < 0.88:
			_fila_moedas(u, FAIXAS[lane], 6, 40.0)
		elif dif > 0.15 and r.randf() < 0.4:
			# fila de doidoes na mesma faixa, andando juntos: da para pisar um atras do outro (combo)
			# espaco = quanto o jogador alcanca a fila durante o quique normal (eles andam a 330)
			var n := r.randi_range(4, 6)
			var esp := clampf((vel_aqui - 330.0) * 0.74, 240.0, 560.0)
			for i in n:
				_obj(u + i * esp, FAIXAS[lane], "inimigo", {"fila": u})
			u += n * esp
		else:
			_obj(u, FAIXAS[lane], "inimigo")
			if dif > 0.35 and r.randf() < 0.5:
				_obj(u + 500.0, FAIXAS[outra], "inimigo")
		u += lerpf(1050.0, 600.0, dif) + r.randf_range(0.0, 200.0)
	_obj(FIM, 0.0, "chegada")
	objs.sort_custom(func(a, b): return a["u"] < b["u"])
	for o in objs:
		if o["tipo"] == "moeda":
			moedas_total += 1


func _obj(u: float, v: float, tipo: String, extra := {}) -> void:
	var o := {"u": u, "v": v, "tipo": tipo, "z": 0.0, "no": null, "sombra": null, "vivo": true}
	o.merge(extra, true)
	objs.append(o)


func _fila_moedas(u: float, v: float, n: int, zz: float) -> void:
	for i in n:
		_obj(u + i * 95.0, v, "moeda", {"z": zz})


func _cria_no(o: Dictionary) -> void:
	var tipo: String = o["tipo"]
	var no: Node2D
	match tipo:
		"cone", "barreira", "rampa":
			no = _spr(tipo + ".png", atores)
		"carro":
			no = _spr("carro1.png" if int(o["u"]) % 2 == 0 else "carro2.png", atores)
		"poca":
			no = _spr("poca.png", chao_fx)
		"chegada":
			no = _spr("chegada.png", chao_fx)
		"moeda":
			var m := AnimatedSprite2D.new()
			m.sprite_frames = moeda_sf
			m.offset = Vector2(0, -o["z"])
			m.play()
			m.frame = int(o["u"] / 95.0) % 6
			atores.add_child(m)
			Volume.aplicar(m, 14.0, 5)
			no = m
		"inimigo":
			var e := Node2D.new()
			var a := AnimatedSprite2D.new()
			a.sprite_frames = Sprites.frames_for("doidao")
			a.centered = false
			a.offset = -Sprites.foot()
			a.scale = Vector2(0.62, 0.62)
			a.play("ride")
			var mg := ShaderMaterial.new()
			mg.shader = GIRO_SHADER
			mg.set_shader_parameter("forca", 0.15)
			a.material = mg
			o["mat"] = mg
			e.add_child(a)
			atores.add_child(e)
			o["spr"] = a
			o["base_v"] = o["v"]
			o["t"] = 0.0 if o.has("fila") else randf() * 6.0     # a fila balanca junta
			no = e
	o["no"] = no
	# sombras: mais forte para quem esta no ar, mais fraca para o que esta no chao
	if tipo in ["moeda", "inimigo", "cone"]:
		var s := _spr("sombra.png", sombras)
		var k: float = {"moeda": 0.35, "inimigo": 0.75, "cone": 0.42}[tipo]
		s.scale = Vector2(k, k)
		s.modulate = Color(1, 1, 1, 0.5 if tipo != "moeda" else 0.35)
		o["sombra"] = s
	_posiciona(o)


func _posiciona(o: Dictionary) -> void:
	var p := proj(o["u"], o["v"])
	o["no"].position = p
	if o["sombra"]:
		o["sombra"].position = p


func _some(o: Dictionary) -> void:
	if o["no"]:
		o["no"].queue_free()
	if o["sombra"]:
		o["sombra"].queue_free()
	o["no"] = null
	o["sombra"] = null


func _blocos() -> void:
	var k0 := int(floor((pu - 2200.0) / D.BLOCO))
	var k1 := int(floor((pu + 4600.0) / D.BLOCO))
	for k in blocos.keys():
		if k < k0 or k > k1:
			blocos[k].queue_free()
			blocos.erase(k)
	var nomes := ["rua_a.png", "rua_b.png", "rua_c.png"]
	for k in range(k0, k1 + 1):
		if blocos.has(k):
			continue
		var s := Sprite2D.new()
		s.texture = load(DIR + nomes[posmod(k * 7 + k / 3, 3)])
		s.centered = false
		s.position = proj(k * D.BLOCO, 0.0) - D.ORIGEM_BLOCO
		s.z_index = -k          # o mais perto fica por cima
		s.z_as_relative = true
		pista.add_child(s)
		blocos[k] = s


# ------------------------------------------------------------------ jogo
func _physics_process(delta: float) -> void:
	msg_t -= delta
	if msg_t <= 0.0 and not terminou:
		msg.visible = false
	if not comecou:
		inicio_t -= delta
		if inicio_t <= 0.0:
			comecou = true
			_msg("VAI!", 0.8)
	if terminou:
		vel = move_toward(vel, 0.0, 900.0 * delta)
		pu += vel * delta
		if Ctl.atk_just:
			Ctl.fase += 1
			get_tree().change_scene_to_file("res://scenes/main.tscn")
			return
		elif Ctl.jump_just:
			Ctl.fase += 1
			get_tree().change_scene_to_file("res://scenes/menu.tscn")
			return
		_atualiza_mundo(delta)
		return
	if comecou:
		_controla(delta)
	_atualiza_mundo(delta)
	if comecou:
		_colisoes()
	if pu >= FIM and not terminou:
		_fim()


func _controla(delta: float) -> void:
	var d: Vector2 = Ctl.dir
	var alvo := lerpf(VEL_INICIO, VEL_FIM, clampf(pu / FIM, 0.0, 1.0))
	if caido_t > 0.0:
		caido_t -= delta
		alvo = 220.0
		corpo.rotation += 14.0 * delta
		if caido_t <= 0.0:
			corpo.rotation = 0.0
			invul_t = 1.4
	vel = move_toward(vel, alvo, (500.0 if vel < alvo else 1400.0) * delta)
	pu += vel * delta
	# esquerda (ou cima) vai para a faixa de cima/esquerda, direita (ou baixo) para a de baixo/direita
	var lado := 0.0 if caido_t > 0.0 else clampf((d.x + d.y) * LADO_SENSIB, -1.0, 1.0)
	pv = clampf(pv + lado * VEL_LADO * delta * (0.9 if z > 0.0 else 1.0), -V_MAX, V_MAX)
	# pulo (com um pouquinho de tolerancia antes de encostar no chao)
	pulo_buf -= delta
	if Ctl.jump_just or Ctl.atk_just:
		pulo_buf = 0.14
	if pulo_buf > 0.0 and z <= 0.0 and caido_t <= 0.0:
		pulo_buf = 0.0
		vz = PULO
	elif pulo_buf > 0.0 and z > 0.0 and pulo_extra and caido_t <= 0.0:
		pulo_buf = 0.0
		pulo_extra = false
		vz = maxf(vz, PULO_EXTRA)
	if z > 0.0 or vz > 0.0:
		var g := GRAV
		if quique_alto and vz > 0.0 and (Ctl.jump_held or Ctl.atk_held):
			g *= 0.6
		vz -= g * delta
		z += vz * delta
		if z <= 0.0:
			z = 0.0
			vz = 0.0
			pulo_extra = false
			combo = 0
			quique_alto = false
	invul_t = maxf(0.0, invul_t - delta)
	corpo.modulate.a = 0.45 if invul_t > 0.0 and int(invul_t * 12.0) % 2 == 0 else 1.0
	if caido_t <= 0.0:
		# inclina no pulo: sobe empinando, desce de frente
		corpo.rotation = clampf(-vz / 3000.0, -0.3, 0.25) - 0.05


func _atualiza_mundo(delta: float) -> void:
	# indo para a faixa de cima (longe) a frente vira para dentro da tela; para baixo, vira para a camera
	if delta > 0.0:
		var alvo_g := clampf((pv - pv_ant) / delta / VEL_LADO, -1.0, 1.0)
		if absf(pv - pv_ant) < 0.5:
			alvo_g = 0.0
		var g_antes := giro
		giro = move_toward(giro, alvo_g, (30.0 if absf(alvo_g) < absf(giro) else 10.0) * delta)
		pv_ant = pv
		if giro != g_antes:          # so manda para a placa de video quando muda
			for m in giro_mats:
				m.set_shader_parameter("giro", giro)
	jogador.position = proj(pu, pv)
	corpo.position = Vector2(0.0, -z)
	sombra_j.position = jogador.position
	var k := clampf(1.0 - z / 700.0, 0.45, 1.0)
	sombra_j.scale = Vector2(0.95 * k, 0.95 * k)
	sombra_j.modulate.a = 0.8 * k
	# camera: o jogador fica embaixo a esquerda, a pista vem de cima a direita
	var frente := 420.0 if _em_pe() else 600.0
	var alvo := proj(pu + frente, -40.0 if _em_pe() else 70.0)
	tremor = maxf(0.0, tremor - 40.0 * delta)
	cam.position = alvo + Vector2(randf_range(-tremor, tremor), randf_range(-tremor, tremor))
	_blocos()
	# cria o que esta chegando, tira o que ficou para tras
	while prox_obj < objs.size() and objs[prox_obj]["u"] < pu + 3300.0:
		var o0: Dictionary = objs[prox_obj]
		_cria_no(o0)
		vivos.append(o0)
		prox_obj += 1
		# fila de doidoes: entram todos juntos, para andarem e balancarem juntos (espaco certo para o combo)
		while o0.has("fila") and prox_obj < objs.size() and objs[prox_obj].get("fila", -1.0) == o0["fila"]:
			_cria_no(objs[prox_obj])
			vivos.append(objs[prox_obj])
			prox_obj += 1
	for i in range(vivos.size() - 1, -1, -1):     # de tras para frente: tira sem copiar a lista
		var o: Dictionary = vivos[i]
		if o["u"] < pu - 900.0:
			_some(o)
			vivos.remove_at(i)
			continue
		if o["tipo"] == "inimigo" and o["vivo"] and o["no"]:
			o["t"] += delta
			o["u"] += 330.0 * delta
			o["v"] = clampf(o["base_v"] + sin(o["t"] * 1.4) * 55.0, -V_MAX, V_MAX)
			o["mat"].set_shader_parameter("giro", cos(o["t"] * 1.4) * 0.7)
			_posiciona(o)
	barra.size.x = barra_fundo.size.x * clampf(pu / FIM, 0.0, 1.0)
	# textos do HUD so quando o numero muda (trocar o texto refaz o layout)
	if moedas != _hud_moedas:
		_hud_moedas = moedas
		lbl_moedas.text = "MOEDAS %d" % moedas
	if pontos != _hud_pontos:
		_hud_pontos = pontos
		lbl_pontos.text = "%06d" % pontos


func _perto(o: Dictionary, hu: float, hv: float) -> bool:
	return absf(o["u"] - pu) < hu and absf(o["v"] - pv) < hv


func _colisoes() -> void:
	for o in vivos:
		if not o["vivo"] or o["no"] == null:
			continue
		match o["tipo"]:
			"moeda":
				if _perto(o, 56.0, 60.0) and absf(o["z"] - (z + 40.0)) < 90.0:
					o["vivo"] = false
					moedas += 1
					pontos += 100
					var n: Node2D = o["no"]
					var tw := create_tween()
					tw.tween_property(n, "scale", Vector2(1.6, 1.6), 0.15)
					tw.parallel().tween_property(n, "modulate:a", 0.0, 0.15)
					if o["sombra"]:
						o["sombra"].visible = false
			"cone":
				if _perto(o, 34.0, 40.0) and z < 45.0:
					_bate(o)
			"barreira":
				if _perto(o, 30.0, 82.0) and z < 58.0:
					_bate(o)
			"carro":
				if _perto(o, 186.0, 92.0) and z < ALTURA_CARRO:      # carro 1,6x maior (ver gerar_bonus.py)
					_bate(o)
			"poca":
				if _perto(o, 70.0, 62.0) and z < 5.0:
					o["vivo"] = false
					vel *= 0.82
					_respingo()
			"rampa":
				if _perto(o, 72.0, 64.0) and z < 10.0 and caido_t <= 0.0:
					o["vivo"] = false
					vz = PULO_RAMPA
					z = 1.0
					_moedas_no_arco(o["id"])
					_texto_voando("IHUUU!", pu + 200.0, pv, 260.0, Color(1, 0.9, 0.3))
			"inimigo":
				if _perto(o, 56.0, 58.0):
					if vz < 0.0 and z > 55.0:
						_pisa(o)
					elif z < 100.0:
						_bate(o)


func _moedas_no_arco(id: float) -> void:
	# coloca as moedas desta rampa exatamente no caminho do pulo que acabou de comecar
	for o in objs:
		if o["tipo"] != "moeda" or not o.has("rampa") or o["rampa"] != id or not o["vivo"]:
			continue
		var t: float = o["t"]
		o["u"] = pu + vel * t
		o["v"] = pv
		o["z"] = z + PULO_RAMPA * t - 0.5 * GRAV * t * t
		if o["no"]:
			o["no"].offset = Vector2(0, -o["z"])
			_posiciona(o)


func _bate(o: Dictionary) -> void:
	if invul_t > 0.0 or caido_t > 0.0:
		return
	caido_t = 0.85
	pulo_extra = false
	combo = 0
	vz = 520.0
	z = maxf(z, 1.0)
	batidas += 1
	tremor = 18.0
	if o["tipo"] == "cone" and o["no"]:
		o["vivo"] = false
		var n: Node2D = o["no"]
		var tw := create_tween()
		tw.tween_property(n, "position", n.position + Vector2(260, -160), 0.4)
		tw.parallel().tween_property(n, "rotation", 6.0, 0.4)
		tw.parallel().tween_property(n, "modulate:a", 0.0, 0.4)
	_texto_voando("AI!", pu, pv, 220.0, Color(1, 0.45, 0.4))


func _pisa(o: Dictionary) -> void:
	o["vivo"] = false
	pisoes += 1
	combo += 1
	melhor_combo = maxi(melhor_combo, combo)
	pontos += 500 * combo
	_premio_combo()
	# apertou PULO perto da pisada: quique maior; senao guarda um pulo extra para usar no ar
	if pulo_buf > 0.0 or Ctl.jump_held or Ctl.atk_held:
		pulo_buf = 0.0
		vz = PISAO_SUPER
		quique_alto = true
		pulo_extra = false
	else:
		vz = PISAO_QUIQUE
		pulo_extra = true
	tremor = 10.0
	if combo >= 2:
		_texto_voando("COMBO x%d! +%d" % [combo, 500 * combo], o["u"], o["v"], 230.0, Color(1, 0.6, 0.2))
	else:
		_texto_voando("PISADA! +500", o["u"], o["v"], 230.0, Color(1, 0.95, 0.4))
	var n: Node2D = o["no"]
	var a: AnimatedSprite2D = o["spr"]
	var tw := create_tween()
	tw.tween_property(a, "position", Vector2(-180, -260), 0.6)
	tw.parallel().tween_property(a, "rotation", -4.0, 0.6)
	tw.parallel().tween_property(n, "modulate:a", 0.0, 0.6).set_delay(0.2)
	if o["sombra"]:
		o["sombra"].visible = false


func _premio_combo() -> void:
	# 4 pisadas seguidas no ar: premio para a fase seguinte; 6: mais um premio
	if combo == COMBO_PREMIO:
		pontos += 3000
		if not "forca" in Ctl.premios:
			Ctl.premios.append("forca")
		_msg("COMBO x4! PRÊMIO!\n+3000 e FORÇA na próxima fase", 2.2)
	elif combo == COMBO_PREMIO + 2:
		pontos += 5000
		if not "inv" in Ctl.premios:
			Ctl.premios.append("inv")
		_msg("COMBO x6! SUPER PRÊMIO!\n+5000 e INVENCÍVEL na próxima fase", 2.2)
	elif combo > COMBO_PREMIO:
		pontos += 1000


func _respingo() -> void:
	var a := AnimatedSprite2D.new()
	a.sprite_frames = respingo_sf
	a.scale = Vector2(2.2, 2.2)
	a.position = proj(pu, pv) + Vector2(0, -20)
	a.z_index = 5
	textos.add_child(a)
	a.play()
	a.animation_finished.connect(a.queue_free)
	_texto_voando("SPLASH!", pu, pv, 180.0, Color(0.6, 0.85, 1.0))


func _fim() -> void:
	terminou = true
	var bonus := moedas * 50 + pisoes * 300 + maxi(0, 3 - batidas) * 1000
	pontos += bonus
	Ctl.pontos_extra += pontos
	var nome := "PORTO"
	var lista: Array = preload("res://scripts/fases.gd").lista()
	if Ctl.fase + 1 < lista.size():
		nome = lista[Ctl.fase + 1]["nome"]
	var premio := ""
	if not Ctl.premios.is_empty():
		premio = "\nPRÊMIO: " + " + ".join(Ctl.premios.map(func(x): return "FORÇA" if x == "forca" else "INVENCÍVEL"))
	_msg("CHEGOU!\nMOEDAS %d/%d   PISADAS %d   COMBO x%d\nBATIDAS %d   PONTOS %d%s\nSOCO: ir para %s\nPULO: menu" % [moedas, moedas_total, pisoes, melhor_combo, batidas, pontos, premio, nome], 9999.0)

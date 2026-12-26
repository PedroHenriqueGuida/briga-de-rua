extends Control
## Controles de toque grandes: joystick flutuante na metade esquerda,
## botoes SOCO, PULO e ESPECIAL na direita. Tudo em imagens prontas.

const JOY_R := 150.0
const DEAD := 0.22

var joy_base: TextureRect
var joy_pin: TextureRect
var joy_touch := -1
var joy_center := Vector2.ZERO
var buttons := {}
# toques curtos no lado do joystick (para o toque duplo da pedra)
var tap_start := {}        # indice do dedo -> [tempo, posicao]
var last_tap_t := -10.0
var last_tap_dir := 0          # nome -> {rect: TextureRect, r: float, touch: int}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = DisplayServer.is_touchscreen_available()
	joy_base = _img("joy_base.png")
	joy_pin = _img("joy_pino.png")
	_add_button("atk", "btn_soco.png", 110.0, 1.25)     # o soco e o mais usado: maior
	_add_button("jump", "btn_pulo.png", 110.0, 1.05)
	_add_button("spec", "btn_especial.png", 95.0, 1.0)
	_layout()
	get_viewport().size_changed.connect(_layout)


func _img(file: String) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://assets/sprites/" + file)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(t)
	return t


func _add_button(nome: String, file: String, r: float, k: float) -> void:
	var t := _img(file)
	t.scale = Vector2(k, k)
	buttons[nome] = {"rect": t, "r": r * k, "r0": r * k, "touch": -1, "k": k}


func _vs() -> Vector2:
	return get_viewport_rect().size


func _ui() -> float:
	# em pe a tela "fica estreita": os controles crescem para continuar faceis de tocar
	var vs := _vs()
	return 1.8 if vs.y > vs.x else 1.0


func _uj() -> float:
	# o joystick cresce menos que os botoes em pe, para nao invadir o lado dos botoes
	var vs := _vs()
	return 1.3 if vs.y > vs.x else 1.0


func _joy_area() -> float:
	# ate onde (em x) um toque vira joystick
	var vs := _vs()
	return vs.x * (0.42 if vs.y > vs.x else 0.5)


func _rest() -> Vector2:
	var u := _ui()
	var uj := _uj()
	if _vs().y > _vs().x:
		return Vector2(250.0 * uj, _vs().y - 250.0 * u)
	return Vector2(270.0 * u, _vs().y - 270.0 * u)


func _layout() -> void:
	var vs := _vs()
	var u := _ui()
	_place("atk", Vector2(vs.x - 200.0 * u, vs.y - 250.0 * u))
	_place("jump", Vector2(vs.x - 490.0 * u, vs.y - 180.0 * u))
	_place("spec", Vector2(vs.x - 230.0 * u, vs.y - 540.0 * u))
	joy_base.scale = Vector2(_uj(), _uj())
	joy_pin.scale = Vector2(_uj(), _uj())
	if joy_touch == -1:
		_set_joy(_rest(), Vector2.ZERO)


func _place(nome: String, c: Vector2) -> void:
	var b: Dictionary = buttons[nome]
	var t: TextureRect = b["rect"]
	b["center"] = c
	var k: float = float(b["k"]) * _ui()
	t.scale = Vector2(k, k)
	b["r"] = float(b["r0"]) * _ui()
	t.position = c - t.texture.get_size() * k / 2.0


func _set_joy(c: Vector2, off: Vector2) -> void:
	joy_center = c
	joy_base.position = c - joy_base.texture.get_size() * joy_base.scale.x / 2.0
	joy_pin.position = c + off - joy_pin.texture.get_size() * joy_pin.scale.x / 2.0


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		if e.pressed:
			# o mesmo dedo apertando de novo sem o "soltou" ter chegado: limpa o estado velho
			if e.index == joy_touch:
				joy_touch = -1
				Ctl.touch_dir = Vector2.ZERO
			for n in buttons:
				if buttons[n]["touch"] == e.index:
					buttons[n]["touch"] = -1
					_press(n, false)
			var hit := _button_at(e.position)
			if hit != "":
				buttons[hit]["touch"] = e.index
				_press(hit, true)
			elif e.position.x < _joy_area() and joy_touch == -1:
				joy_touch = e.index
				_set_joy(e.position, Vector2.ZERO)
				var agora := Time.get_ticks_msec() / 1000.0
				tap_start[e.index] = [agora, e.position]
				# segundo toquinho do mesmo lado: se o dedo ficar, vira pulinho para frente
				var ld := _lado(e.position)
				if ld != 0 and ld == last_tap_dir and agora - last_tap_t < 0.45:
					Ctl.dhold_on = true
					Ctl.dhold_segura = true
					Ctl.dhold_dir = ld
					Ctl.dhold_t = agora
		else:
			if e.index == joy_touch:
				joy_touch = -1
				Ctl.touch_dir = Vector2.ZERO
				Ctl.dhold_on = false
				Ctl.dhold_segura = false
				_check_tap(e.index, e.position)
				_layout()
			for n in buttons:
				if buttons[n]["touch"] == e.index:
					buttons[n]["touch"] = -1
					_press(n, false)
	elif event is InputEventScreenDrag:
		var e := event as InputEventScreenDrag
		if e.index == joy_touch:
			var off := e.position - joy_center
			if off.length() > 40.0:
				Ctl.dhold_on = false      # arrastou: e joystick, nao pulinho
				Ctl.dhold_segura = false
			var jr := JOY_R * _uj()
			if off.length() > jr:
				off = off.normalized() * jr
			_set_joy(joy_center, off)
			var v := off / jr
			Ctl.touch_dir = Vector2.ZERO if v.length() < DEAD else v


func _check_tap(idx: int, pos: Vector2) -> void:
	# toquinho = encostou e tirou rapido sem arrastar. Dois toquinhos do mesmo lado do
	# joystick (direita ou esquerda do centro dele) = toque duplo para aquele lado.
	if not tap_start.has(idx):
		return
	var st: Array = tap_start[idx]
	tap_start.erase(idx)
	var now := Time.get_ticks_msec() / 1000.0
	if now - st[0] > 0.25 or pos.distance_to(st[1]) > 40.0:
		return
	var d := _lado(st[1])
	if d != 0 and d == last_tap_dir and now - last_tap_t < 0.45:
		Ctl.dtap_dir = d
		Ctl.dtap_time = now
		last_tap_dir = 0
	else:
		last_tap_dir = d
		last_tap_t = now


func _lado(p: Vector2) -> int:
	var dx: float = p.x - _rest().x
	return 0 if absf(dx) < 25.0 else (1 if dx > 0.0 else -1)


func _button_at(p: Vector2) -> String:
	# pega o botao mais perto do dedo, com uma area bem maior que o desenho;
	# na metade direita da tela, um toque fora dos botoes vai para o mais proximo
	var best := ""
	var best_d := INF
	for n in buttons:
		var b: Dictionary = buttons[n]
		var d := p.distance_to(b["center"]) / float(b["r"])
		if d < best_d:
			best_d = d
			best = n
	# na area do joystick o botao precisa ser tocado quase em cima, para nao roubar o direcional
	var perto := 1.15 if p.x < _joy_area() else 1.6
	if best_d < perto or (p.x > _vs().x * 0.5 and best_d < 2.6):
		return best
	return ""


func _press(nome: String, down: bool) -> void:
	var b: Dictionary = buttons[nome]
	b["rect"].modulate = Color(1.4, 1.4, 1.4) if down else Color.WHITE
	var k: float = b["k"] * _ui() * (0.92 if down else 1.0)
	b["rect"].scale = Vector2(k, k)
	b["rect"].position = b["center"] - b["rect"].texture.get_size() * k / 2.0
	match nome:
		"atk": Ctl.t_atk = down
		"jump": Ctl.t_jump = down
		"spec": Ctl.t_spec = down
	if down:
		Ctl.tap(nome)

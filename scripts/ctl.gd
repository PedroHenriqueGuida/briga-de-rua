extends Node
## Junta teclado e controles de toque num so lugar.
## Teclado: setas/WASD andar, J ou Z soco, K/X/Espaco pulo, L ou C especial.

# personagem escolhido no menu
const PERSONAGENS := {
	# escala: tamanho do sprite no jogo (as fotos sao mais finas que os capangas desenhados)
	"pedro": {"nome": "PEDRO", "escala": 1.25},
	"hundalto": {"nome": "HUNDALTO", "escala": 1.25},
}
var personagem := "pedro"

# ---- desempenho (como no Jardim de Aventuras) ----
# Modo leve: liga sozinho quando os quadros ficam lentos (media > 30 ms) e desliga abaixo de 21 ms.
# No celular fraco (a pagina avisa: placa de video simples ou pouca memoria) comeca e fica ligado.
# Leve = volume dos personagens com 3 copias em vez de 10, chuva mais rala.
# Resolucao: durante a fase, se continuar lento (> 38 ms por 2 s), desenha menos pixels e o
# navegador estica (degraus 100% -> 75% -> 60% -> 50%); menu volta a 100% para ler.
signal leve_mudou(ligado: bool)
const RES_PASSOS := [1.0, 0.75, 0.6, 0.5]
var frame_ms := 16.0
var leve := false
var fraco := false
var jogando := false       # true nas fases (main e bonus), false no menu
var res_passo := 0
var _res_agora := 1.0
var _res_lento := 0.0
var _espera := 1.0         # ignora os primeiros quadros depois de trocar de cena (carregando)
var pontos_extra := 0       # pontos ganhos na fase bonus, somados na fase seguinte
var premios: Array = []     # premios do combo do bonus para a fase seguinte: "forca", "inv"
var fase := 0               # 0 = Lisboa, 1 = Porto (ver fases.gd)

# dois toquinhos rapidos na tela (lado do joystick): direcao (-1/1) e quando aconteceu
var dtap_dir := 0
var dtap_time := 0.0
# segundo toquinho que ficou segurado (pulinho para frente)
var dhold_on := false
var dhold_dir := 0
var dhold_t := 0.0
var dhold_segura := false    # dedo ainda no 2o toquinho (vale para a pedra mesmo depois do pulinho)

var dir := Vector2.ZERO
var atk_just := false
var jump_just := false
var jump_held := false       # PULO (ou SOCO) segurado: usado na pisada da fase bonus
var atk_held := false
var spec_just := false

# preenchidos pelos controles de toque
var touch_dir := Vector2.ZERO
var t_atk := false
var t_jump := false
var t_spec := false
var _tap := {"atk": 0, "jump": 0, "spec": 0}    # toques que ainda nao viraram golpe

var _pa := false
var _pj := false
var _ps := false


func tap(nome: String) -> void:
	# toques muito rapidos (dois no mesmo quadro) nao se perdem: ficam na fila
	_tap[nome] = mini(int(_tap[nome]) + 1, 3)


func _input(event: InputEvent) -> void:
	# toque rapido no teclado (aperta e solta antes do proximo passo da logica, comum com a tela
	# a 120/144 quadros por segundo): entra na fila e o golpe nao se perde
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_J, KEY_Z: tap("atk")
			KEY_K, KEY_X, KEY_SPACE: tap("jump")
			KEY_L, KEY_C: tap("spec")


func _k(code: Key) -> bool:
	return Input.is_physical_key_pressed(code)


func _ready() -> void:
	if OS.has_feature("web"):
		fraco = JavaScriptBridge.eval("window.brigaFraco === true", true) == true
	_set_leve(fraco)


func _process(delta: float) -> void:
	if _espera > 0.0:
		_espera -= delta
		return
	frame_ms = lerpf(frame_ms, delta * 1000.0, 0.05)
	if fraco:
		_set_leve(true)
	elif not leve and frame_ms > 30.0:
		_set_leve(true)
	elif leve and frame_ms < 21.0:
		_set_leve(false)
	# resolucao so durante a fase; desce em degraus e nao fica subindo e descendo
	if jogando:
		var muito := frame_ms > 60.0
		_res_lento = _res_lento + delta * (2.0 if muito else 1.0) if frame_ms > 38.0 else maxf(0.0, _res_lento - delta * 0.5)
		if _res_lento > 2.0 and res_passo < RES_PASSOS.size() - 1:
			res_passo = mini(res_passo + (2 if muito else 1), RES_PASSOS.size() - 1)
			_res_lento = -2.0
	var quero: float = RES_PASSOS[res_passo] if jogando else 1.0
	if quero != _res_agora:
		_res_agora = quero
		if OS.has_feature("web"):
			JavaScriptBridge.eval("window.brigaEscala && window.brigaEscala(%s)" % quero, true)


func trocou_cena(na_fase: bool) -> void:
	jogando = na_fase
	_espera = 1.0


func _set_leve(v: bool) -> void:
	if v == leve and v != fraco:
		return
	var mudou := v != leve
	leve = v
	RenderingServer.global_shader_parameter_set("volume_camadas", 3 if leve else 10)
	if mudou:
		leve_mudou.emit(leve)


func _physics_process(_delta: float) -> void:
	var k := Vector2.ZERO
	if _k(KEY_LEFT) or _k(KEY_A): k.x -= 1
	if _k(KEY_RIGHT) or _k(KEY_D): k.x += 1
	if _k(KEY_UP) or _k(KEY_W): k.y -= 1
	if _k(KEY_DOWN) or _k(KEY_S): k.y += 1
	dir = k if k != Vector2.ZERO else touch_dir
	if dir.length() > 1.0:
		dir = dir.normalized()

	var a: bool = t_atk or _k(KEY_J) or _k(KEY_Z)
	var j: bool = t_jump or _k(KEY_K) or _k(KEY_X) or _k(KEY_SPACE)
	var s: bool = t_spec or _k(KEY_L) or _k(KEY_C)
	atk_just = (a and not _pa) or _tap["atk"] > 0
	jump_just = (j and not _pj) or _tap["jump"] > 0
	spec_just = (s and not _ps) or _tap["spec"] > 0
	atk_held = a
	jump_held = j
	_pa = a
	_pj = j
	_ps = s
	for n in _tap:
		_tap[n] = maxi(int(_tap[n]) - 1, 0)

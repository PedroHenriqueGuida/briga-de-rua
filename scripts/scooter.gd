extends Node2D
## Doidao de trotinete: atravessa a rua a toda velocidade numa faixa de profundidade.
## Atropela quem estiver na frente (jogador, capangas e bebadas).
## So cai com CHUTE na cabeca (voadora, chute do combo, chute rodado ou virado); soco nao adianta.

enum D { WARN, RIDE, FLY, DOWN, GONE }

const SPEED := 700.0
const GRAV := 1900.0
const KICKS := ["jumpkick", "atk3", "rkick", "bkick"]

var level: Node
var dir := 1
var state: D = D.WARN
var state_t := 0.0
var team := "obj"
var display_name := "DOIDÃO"
var hp := 1
var max_hp := 1
var facing := 1
var hitstop := 0.0
var z := 55.0             # altura da cabeca: e la que o chute tem que pegar
var fly_z := 0.0
var fly_vz := 0.0
var fly_vx := 0.0
var board_vx := 0.0
var hit_ids := {}
var rider: AnimatedSprite2D
var board: Sprite2D
var shadow: Sprite2D
var warn: Sprite2D


func _ready() -> void:
	facing = dir
	shadow = Sprite2D.new()
	shadow.texture = load("res://assets/sprites/sombra.png")
	shadow.scale = Vector2(1.6, 1.0)
	add_child(shadow)
	board = Sprite2D.new()
	board.texture = load("res://assets/sprites/trotinete.png")
	board.centered = false
	board.offset = -Sprites.foot()
	board.scale = Vector2.ONE * Fighter.SPRITE_SCALE
	board.visible = false
	Volume.aplicar(board, 24.0, 8)
	add_child(board)
	rider = AnimatedSprite2D.new()
	rider.sprite_frames = Sprites.frames_for("doidao")
	rider.centered = false
	rider.offset = -Sprites.foot()
	rider.scale = Vector2.ONE * Fighter.SPRITE_SCALE
	rider.flip_h = dir < 0
	rider.material = Volume.material_personagem()
	rider.material.set_shader_parameter("espelho", -1.0 if dir < 0 else 1.0)
	rider.visible = false
	add_child(rider)
	warn = Sprite2D.new()
	warn.texture = load("res://assets/sprites/aviso.png")
	warn.z_index = 8
	add_child(warn)


var atraso := 0.0         # comboio: espera um pouco a mais antes de sair
const CABECA := 180.0     # altura do alto da cabeca do doidao (de onde sai o quique da pisada)


func is_invulnerable() -> bool:
	return state != D.RIDE


func take_hit(from, _dmg: int, _knock: bool, _stun := 0.3, _launch := false) -> void:
	if state != D.RIDE:
		return
	var a := String(from.sprite.animation) if "sprite" in from else ""
	if a in KICKS:
		_crash(from)
	else:
		level.popup("SÓ COM CHUTE!", global_position + Vector2(0, -230), Color(1, 0.6, 0.3))


func _crash(from) -> void:
	state = D.FLY
	state_t = 0.0
	from.hitstop = 0.1
	level.spark(global_position + Vector2(0, -170))
	level.shake(12.0)
	var combo: int = from.pisao_combo + 1 if "pisao_combo" in from else 1      # esta pisada ja conta
	if combo >= 2:
		level.show_msg("COMBO x%d!" % combo, 1.0)
		level.add_score(1500 * combo, global_position + Vector2(0, -200))
	else:
		level.show_msg("NA CABEÇA!", 0.9)
		level.add_score(1500, global_position + Vector2(0, -200))
	# o doidao voa para cima e para tras, a trotinete continua sozinha
	rider.sprite_frames = Sprites.frames_for("doidao_pe")
	rider.play("fall")
	rider.flip_h = dir < 0
	rider.material.set_shader_parameter("espelho", -1.0 if dir < 0 else 1.0)
	fly_z = 30.0
	fly_vz = 900.0
	fly_vx = -dir * 150.0
	board.visible = true
	Volume.virar(board, dir < 0)
	board_vx = dir * SPEED * 0.8


func _physics_process(delta: float) -> void:
	state_t += delta
	var half: float = level._vis().x * 0.5
	var cam_x: float = level.cam.position.x
	match state:
		D.WARN:
			# aviso piscando na beira da tela, na faixa em que ele vai passar
			warn.global_position = Vector2(cam_x - dir * (half - 90.0), global_position.y - 120.0)
			warn.visible = int(state_t * 8.0) % 2 == 0
			position.x = cam_x - dir * (half + 120.0)
			if state_t > 1.1 + atraso:
				state = D.RIDE
				warn.visible = false
				rider.visible = true
				rider.play("ride")
		D.RIDE:
			position.x += dir * SPEED * delta
			if _pisao():
				return
			_run_over()
			if (dir > 0 and position.x > cam_x + half + 200.0) or (dir < 0 and position.x < cam_x - half - 200.0):
				_leave()
		D.FLY:
			fly_vz -= GRAV * delta
			fly_z += fly_vz * delta
			rider.position = Vector2(rider.position.x + fly_vx * delta, -fly_z)
			board.position.x += board_vx * delta
			board_vx = move_toward(board_vx, 0.0, 500.0 * delta)
			if fly_z <= 0.0:
				rider.position.y = 0.0
				rider.play("down")
				level.shake(6.0)
				state = D.DOWN
				state_t = 0.0
		D.DOWN:
			board.position.x += board_vx * delta
			board_vx = move_toward(board_vx, 0.0, 500.0 * delta)
			rider.visible = int(state_t * 12.0) % 2 == 0 if state_t > 1.2 else true
			if state_t > 2.2:
				_leave()
	shadow.position.x = rider.position.x if state != D.RIDE else 0.0


func _pisao() -> bool:
	# o jogador caindo em cima da cabeca: derruba e quica (segurando PULO quica bem mais alto)
	var p = level.player
	if p == null or p.state != Fighter.S.JUMP or p.vz >= 0.0 or p.z < 40.0 or p.z > 260.0:
		return false
	if absf(p.position.x - position.x) > 90.0 or absf(p.position.y - position.y) > 40.0:
		return false
	_crash(p)
	p.z = minf(p.z, CABECA)      # o quique sai da cabeca dele (sempre a mesma altura: o combo encaixa)
	p.pisou_doidao()
	return true


func _run_over() -> void:
	var p: Fighter = level.player
	var victims: Array = level.enemies.duplicate()
	if p:
		victims.append(p)
	for v in victims:
		if hit_ids.has(v.get_instance_id()) or v.is_invulnerable() or v.z > 70.0:
			continue
		if absf(v.position.x - position.x) < 60.0 and absf(v.position.y - position.y) < 30.0:
			hit_ids[v.get_instance_id()] = true
			v.take_hit(self, 16 if v == p else 10, true)
	for b in level.bebadas:
		if not hit_ids.has(b.get_instance_id()) and b.state <= 1 \
				and absf(b.position.x - position.x) < 60.0 and absf(b.position.y - position.y) < 30.0:
			hit_ids[b.get_instance_id()] = true
			b._knocked(float(dir))


func _leave() -> void:
	level.scooters.erase(self)
	queue_free()

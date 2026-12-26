extends Fighter
## Capanga: chega pelo lado, alinha na mesma profundidade do jogador e ataca.

const SPEED := Vector2(190.0, 135.0)

var cooldown := 0.8
var slot := Vector2.ZERO
var side := 1
# papeis: so alguns batem (ENGAGE); os outros rondam em volta (WAIT) e trocam de vez
enum { WAIT, ENGAGE }
var role := WAIT
var token_cd := 0.0
var attacks_left := 0
var engage_t := 0.0
var ring := Vector2.ZERO
var phase := 0.0
var clock := 0.0
var hpbar: Node2D
var hpfill: Sprite2D


func _ready() -> void:
	team = "enemy"
	display_name = "CAPANGA"
	max_hp = 40
	hp = max_hp
	slot = Vector2(randf_range(0.0, 16.0), randf_range(-14.0, 14.0))
	cooldown = randf_range(0.6, 1.4)
	token_cd = randf_range(0.0, 1.0)
	ring = Vector2(randf_range(0.0, 90.0), randf_range(-80.0, 80.0))
	phase = randf_range(0.0, TAU)
	setup_body("capanga")
	# barrinha de vida em cima da cabeca (imagens prontas; so muda a escala)
	hpbar = Node2D.new()
	hpbar.z_index = 5
	var bg := Sprite2D.new()
	bg.texture = load("res://assets/sprites/hp_fundo.png")
	hpbar.add_child(bg)
	hpfill = Sprite2D.new()
	hpfill.texture = load("res://assets/sprites/hp_cheio.png")
	hpfill.centered = false
	hpfill.position = Vector2(-42, -4)
	hpbar.add_child(hpfill)
	add_child(hpbar)


func tick(delta: float) -> void:
	cooldown -= delta
	clock += delta
	hpbar.position.y = -z - 255.0
	hpfill.scale.x = clampf(float(hp) / float(max_hp), 0.0, 1.0)
	hpbar.visible = state != S.DEAD
	var p: Fighter = level.player
	# perdeu a vez se foi derrubado ou agarrado
	if role == ENGAGE and state in [S.FALL, S.DOWN, S.GETUP, S.DEAD, S.THROWN, S.GRABBED]:
		_disengage()
	match state:
		S.IDLE, S.WALK:
			if p == null or p.state == S.DEAD or p.state == S.DOWN:
				vel = Vector2.ZERO
				go(S.IDLE)
				return
			if role == ENGAGE:
				engage_t += delta
				if attacks_left <= 0 or engage_t > 5.0:
					_disengage()
			else:
				token_cd -= delta
				if token_cd <= 0.0 and level.request_token(self):
					role = ENGAGE
					attacks_left = randi_range(1, 3)
					engage_t = 0.0
					side = level.free_side(self, _natural_side(p))
			if role == ENGAGE:
				_engage_move(p)
			else:
				_wait_move(p)
		S.ATTACK:
			vel = Vector2.ZERO


func _natural_side(p: Fighter) -> int:
	return 1 if position.x >= p.position.x else -1


func _engage_move(p: Fighter) -> void:
	# vai para o seu lado do jogador (um de cada lado) e bate
	var target := Vector2(p.position.x + side * (75.0 + slot.x), p.position.y + slot.y)
	var to := target - position + _separation()
	facing = -side
	if absf(to.x) < 10.0 and absf(to.y) < 10.0:
		vel = Vector2.ZERO
		go(S.IDLE)
		if cooldown <= 0.0 and absf(p.position.y - position.y) < DEPTH_HIT - 4.0 and level.can_attack(self):
			_attack()
	else:
		_walk_to(to, 1.0)


func _wait_move(p: Fighter) -> void:
	# fica rondando em volta, a uma distancia, mudando de profundidade devagar
	var dx := position.x - p.position.x
	if absf(dx) > 60.0:
		side = 1 if dx > 0.0 else -1
	var y := p.position.y + ring.y + sin(clock * 0.9 + phase) * 45.0
	y = clampf(y, level.walk_top(position.x) + 10.0, level.walk_bottom(position.x) - 10.0)
	var x: float = level.clamp_enemy_x(p.position.x + side * (230.0 + ring.x))
	var to := Vector2(x, y) - position + _separation()
	facing = 1 if p.position.x > position.x else -1
	if to.length() < 14.0:
		vel = Vector2.ZERO
		go(S.IDLE)
	else:
		_walk_to(to, 0.6)
		facing = 1 if p.position.x > position.x else -1


func _walk_to(to: Vector2, k: float) -> void:
	vel = Vector2(clampf(to.x * 4.0, -SPEED.x * k, SPEED.x * k), clampf(to.y * 4.0, -SPEED.y * k, SPEED.y * k))
	go(S.WALK)


func _disengage() -> void:
	role = WAIT
	token_cd = randf_range(1.2, 2.6)


func _separation() -> Vector2:
	var push := Vector2.ZERO
	for o in level.enemies:
		if o == self:
			continue
		var v: Vector2 = position - o.position
		if v.length() < 60.0 and v.length() > 0.01:
			push += v.normalized() * (60.0 - v.length())
	return push


func _attack() -> void:
	attack_hit.clear()
	set_state(S.ATTACK)
	anim("atk1" if randf() < 0.6 else "atk2", true)
	anim_speed = 0.6      # golpe mais lento: da tempo de reagir
	cooldown = randf_range(1.1, 1.9)


func on_active(a: String, f: int) -> void:
	if state != S.ATTACK:
		return
	if (a == "atk1" or a == "atk2") and f == 1:
		hit_check(96.0, 6 if a == "atk1" else 8, false)


func on_anim_end(a: String) -> void:
	if state == S.ATTACK and (a == "atk1" or a == "atk2"):
		attacks_left -= 1
		set_state(S.IDLE)

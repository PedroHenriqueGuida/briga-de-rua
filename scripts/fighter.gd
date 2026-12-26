class_name Fighter
extends CharacterBody2D
## Base de todo lutador (jogador e inimigos).
## Mundo 2.5D: position.x = lado, position.y = profundidade (chao), z = altura do pulo.
## O corpo de colisao fica nos pes; o RayCast do agarrao bate nele.

enum S { IDLE, WALK, ATTACK, JUMP, GRAB, THROWING, GRABBED, THROWN, HURT, FALL, DOWN, GETUP, SPECIAL, CAST, DEAD }

const SPRITE_SCALE := 0.92
const GRAV := 1900.0
const JUMP_GRAV := 5000.0       # gravidade do pulo do jogador (mais forte = pulo mais rapido)
const FALL_MULT := 1.3          # no pulo, desce mais rapido do que sobe
const DEPTH_HIT := 28.0          # diferenca de profundidade que ainda acerta

var state: S = S.IDLE
var facing := 1
var z := 0.0
var vz := 0.0
var vel := Vector2.ZERO
var hp := 100
var max_hp := 100
var state_t := 0.0
var invuln := 0.0
var hitstop := 0.0
var anim_speed := 1.0
var team := ""
var display_name := ""
var level: Node = null
var holder: Fighter = null       # quem esta me segurando
var held: Fighter = null         # quem eu estou segurando
var thrower: Fighter = null      # quem me arremessou
var attack_hit := {}
var hurt_time := 0.3
var launched := false     # lancado pelo gancho

var sprite: AnimatedSprite2D
# ilusao de giro no eixo Y ao andar no fundo/frente da rua (shaders/giro.gdshader)
const GIRO_SHADER := preload("res://shaders/giro.gdshader")
const GIRO_VEL_REF := 215.0     # velocidade de profundidade que da o giro todo
const GIRO_RAPIDEZ := 10.0      # entrando no giro
const GIRO_VOLTA := 30.0        # voltando ao normal: quase na hora que para de andar na profundidade
var giro_mat: ShaderMaterial
var giro := 0.0
var giro_largura := 1.0
var giro_facing := 1
var _g_env := 0.0
var _l_env := 1.0
var _f_env := 1
var shadow: Sprite2D


func setup_body(char_name: String) -> void:
	collision_layer = 1
	collision_mask = 0
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(58, 32)
	cs.shape = r
	add_child(cs)
	shadow = Sprite2D.new()
	shadow.texture = load("res://assets/sprites/sombra.png")
	shadow.scale = Vector2(1.0, 1.0)
	add_child(shadow)
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = Sprites.frames_for(char_name)
	sprite.centered = false
	sprite.offset = -Sprites.foot()
	sprite.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)
	giro_mat = ShaderMaterial.new()
	giro_mat.shader = GIRO_SHADER
	sprite.material = giro_mat
	add_child(sprite)
	sprite.frame_changed.connect(_on_frame_changed)
	sprite.animation_finished.connect(_on_anim_finished)
	set_state(S.IDLE)


# ------------------------------------------------------------------ estados
func anim(a: String, restart := false) -> void:
	if sprite.animation != a or restart or not sprite.is_playing():
		sprite.play(a)
		if restart:
			sprite.set_frame_and_progress(0, 0.0)


func go(s: S) -> void:
	if state != s:
		set_state(s)


func set_state(s: S) -> void:
	state = s
	state_t = 0.0
	anim_speed = 1.0
	match s:
		S.IDLE: anim("idle")
		S.WALK: anim("walk")
		S.HURT: anim("hurt", true)
		S.FALL, S.THROWN: anim("fall", true)
		S.DOWN, S.DEAD: anim("down")
		S.GETUP: anim("getup", true)
		S.GRABBED: anim("grabbed")
		S.JUMP: anim("jump", true)
		S.SPECIAL: anim("special", true)
		S.CAST: anim("cast", true)


func is_airborne() -> bool:
	return state == S.JUMP or state == S.FALL or state == S.THROWN


func is_invulnerable() -> bool:
	return invuln > 0.0 or state in [S.FALL, S.DOWN, S.GETUP, S.DEAD, S.THROWN, S.SPECIAL]


func can_be_grabbed() -> bool:
	return state in [S.IDLE, S.WALK, S.HURT] and z <= 0.0 and holder == null and invuln <= 0.0


# ---------------------------------------------------------------- loop
func _physics_process(delta: float) -> void:
	read_input(delta)          # le os botoes mesmo durante o congelamento do impacto
	if hitstop > 0.0:
		hitstop -= delta
		sprite.speed_scale = 0.0
		return
	sprite.speed_scale = anim_speed
	state_t += delta
	invuln = maxf(0.0, invuln - delta)
	tick(delta)
	_common(delta)
	sprite.position.y = -z
	sprite.flip_h = facing < 0
	_giro(delta)
	var k := clampf(1.0 - z / 300.0, 0.4, 1.0)
	shadow.scale = Vector2(1.0, 1.0) * k
	var blink := (state == S.DEAD) or (invuln > 0.0 and state == S.IDLE)
	sprite.visible = (not blink) or (int(Time.get_ticks_msec() / 60) % 2 == 0)


func _giro(delta: float) -> void:
	# andando para o fundo: vira de costas (a frente vai para longe); para a frente: vira para a camera
	var alvo := 0.0
	if (state == S.WALK or state == S.JUMP) and absf(vel.y) > 20.0:
		alvo = clampf(vel.y / GIRO_VEL_REF, -1.0, 1.0)
	var rapidez := GIRO_VOLTA if absf(alvo) < absf(giro) else GIRO_RAPIDEZ
	giro = move_toward(giro, alvo, rapidez * delta)
	# trocou de lado: passa pelo fino e abre de novo
	if facing != giro_facing:
		giro_facing = facing
		giro_largura = 0.2
	giro_largura = move_toward(giro_largura, 1.0, 9.0 * delta)
	# so manda para a placa de video o que mudou (quase sempre nada: parado ou andando reto)
	var g := giro * facing
	if g != _g_env:
		_g_env = g
		giro_mat.set_shader_parameter("giro", g)
	if giro_largura != _l_env:
		_l_env = giro_largura
		giro_mat.set_shader_parameter("largura", giro_largura)
	if facing != _f_env:
		_f_env = facing
		giro_mat.set_shader_parameter("espelho", -1.0 if facing < 0 else 1.0)


func read_input(_delta: float) -> void:
	pass


func tick(_delta: float) -> void:
	pass   # sobrescrito por jogador/inimigo


func _common(delta: float) -> void:
	match state:
		S.HURT:
			vel = vel.move_toward(Vector2.ZERO, 900.0 * delta)
			if state_t > hurt_time:
				set_state(S.IDLE)
		S.DOWN:
			vel = Vector2.ZERO
			if state_t > 0.75:
				set_state(S.DEAD if hp <= 0 else S.GETUP)
		S.GETUP:
			vel = Vector2.ZERO
			if state_t > 0.35:
				invuln = 0.7
				set_state(S.IDLE)
		S.DEAD:
			vel = Vector2.ZERO
			if state_t > 1.2:
				level.fighter_died(self)
		S.THROWN:
			_thrown_collide()
		S.GRABBED:
			vel = Vector2.ZERO

	if is_airborne():
		var g := GRAV
		if state == S.JUMP:
			g = JUMP_GRAV * (FALL_MULT if vz < 0.0 else 1.0)
		vz -= g * delta
		z += vz * delta
		if z <= 0.0 and vz < 0.0:
			z = 0.0
			vz = 0.0
			_land()

	if state != S.GRABBED:
		position += vel * delta
		position.y = clampf(position.y, level.walk_top(position.x), level.walk_bottom(position.x))
		if team == "player":
			position.x = level.clamp_player_x(position.x)


func _land() -> void:
	match state:
		S.JUMP:
			vel = Vector2.ZERO
			set_state(S.IDLE)
		S.FALL:
			vel = Vector2.ZERO
			if launched:
				launched = false
				hp -= 6
				level.on_damage(self, self, 6)
				level.shake(12.0)
				level.spark(global_position + Vector2(0, -26))
			else:
				level.shake(5.0)
			set_state(S.DOWN)
		S.THROWN:
			vel = Vector2.ZERO
			hp -= 16
			level.on_damage(self, thrower, 16)
			level.shake(10.0)
			level.spark(global_position + Vector2(0, -26))
			thrower = null
			set_state(S.DOWN)


func _thrown_collide() -> void:
	# o inimigo arremessado derruba os colegas em que encostar
	for t in level.teammates_of(self):
		if t == self or t.is_invulnerable() or t.state == S.GRABBED:
			continue
		if absf(t.position.x - position.x) < 72.0 and absf(t.position.y - position.y) < 36.0 and z < 120.0:
			t.take_hit(thrower if thrower else self, 12, true)


# ------------------------------------------------------------- combate
func hit_check(reach: float, dmg: int, knock: bool, z_range := 60.0, stun := 0.3, launch := false) -> bool:
	var any := false
	for t in level.targets_for(self):
		if t == self or attack_hit.has(t.get_instance_id()) or t.is_invulnerable() or t.state == S.GRABBED:
			continue
		var dx: float = (t.position.x - position.x) * facing
		if dx < -12.0 or dx > reach:
			continue
		if absf(t.position.y - position.y) > DEPTH_HIT:
			continue
		if absf(t.z - z) > z_range:
			continue
		attack_hit[t.get_instance_id()] = true
		t.take_hit(self, int(dmg * dmg_mult()), knock, stun, launch)
		any = true
	return any


func dmg_mult() -> float:
	return 1.0   # o jogador dobra com o power-up de Forca


func take_hit(from, dmg: int, knock: bool, stun := 0.3, launch := false) -> void:
	if is_invulnerable():
		return
	hp -= dmg
	if held:
		release_held()
	if holder:
		holder.release_held()
	var dirx := signf(position.x - from.position.x)
	if dirx == 0.0:
		dirx = float(from.facing)
	facing = -int(dirx)
	hitstop = 0.07
	from.hitstop = 0.07
	level.spark(global_position + Vector2(-dirx * 10.0, -z - 130.0))
	level.on_damage(self, from, dmg)
	if launch:
		# gancho: o inimigo voa para cima
		set_state(S.FALL)
		launched = true
		z = maxf(z, 1.0)
		vz = 1050.0
		vel = Vector2(dirx * 110.0, 0.0)
	elif hp <= 0 or knock or is_airborne():
		knockdown(dirx)
	else:
		set_state(S.HURT)
		hurt_time = stun
		vel = Vector2(dirx * (35.0 if stun > 0.5 else 90.0), 0.0)


func juggle(from, dmg: int, dirx: float) -> void:
	# acerto em quem ja esta caindo (ex.: a magia no fim do combo): sobe de novo e vai mais longe
	hp -= dmg
	hitstop = 0.06
	level.spark(global_position + Vector2(0, -z - 60.0))
	level.on_damage(self, from, dmg)
	set_state(S.FALL)
	z = maxf(z, 20.0)
	vz = 520.0
	vel = Vector2(dirx * 300.0, 0.0)


func knockdown(dirx: float) -> void:
	set_state(S.FALL)
	z = maxf(z, 1.0)
	vz = 430.0
	vel = Vector2(dirx * 230.0, 0.0)


func release_held() -> void:
	if held:
		held.holder = null
		if held.state == S.GRABBED:
			held.set_state(S.IDLE)
			held.invuln = 0.3
			held.vel = Vector2.ZERO
		held = null


# -------------------------------------------------------- animacao
func _on_frame_changed() -> void:
	on_active(sprite.animation, sprite.frame)


func on_active(_a: String, _f: int) -> void:
	pass


func _on_anim_finished() -> void:
	on_anim_end(sprite.animation)


func on_anim_end(_a: String) -> void:
	pass

extends Fighter
## Jogador: combo de 3 golpes, pulo com voadora, agarrao (RayCast2D),
## joelhada/arremesso, especial (gasta vida) e magia de meia-lua + soco.

const SPEED := Vector2(340.0, 215.0)
const GRAB_RAY := 52.0

var combo := 0
var combo_timer := 0.0
var atk_buf := 0.0
var jump_buf := 0.0
var air_attack := false
var air_hit := false        # a voadora acertou
var chain_window := 0.0     # tempo apos aterrissar para comecar a cadeia
var chain_mode := false     # combo especial da voadora
# "acabou de tocar no chao": logo que pousa, qualquer ataque funciona na hora,
# mesmo apertado um pouco antes de encostar no chao
const JUST_ON_FLOOR_TEMPO := 0.25    # quanto tempo depois de pousar a janela fica aberta
const ANTES_DE_POUSAR := 0.3         # aperto ate esse tempo antes de pousar ainda vale
const TEMPO_SEM_VOADORA := 0.12     # caindo e faltando menos que isso para pousar: o soco vira soco no chao, nao voadora
var just_on_floor := 0.0
# buffer de comando: meia-lua feita no ar fica guardada e sai com o soco logo depois de pousar
const MAGIA_GUARDADA_POUSO := 0.4    # quanto tempo depois de pousar a meia-lua do ar ainda vale
var qcf_no_ar := false
var qcf_ate := 0.0
var ultimo_soco := -10.0
var flip_pending := false   # mortal comeca um pouco antes do ponto mais alto
const PULO_VZ := 1610.0       # forca do pulo (personagens maiores: pulam mais alto)
# pulinho para frente (frente, frente e segura), para escapar quando esta cercado
const HOP_VZ := 820.0
const HOP_VX := 1000.0
const HOP_SEGURA := 0.12      # quanto tempo segurando a frente no 2o toque antes de pular (antes disso, SOCO = pedra)
var hop := false
# pisada na cabeca do doidao de trotinete: quica; segurando PULO quica mais alto
const PISAO_QUIQUE := 1250.0
const PISAO_ALTO := 1550.0          # segurando PULO: bem mais alto que o quique normal
var pisao_combo := 0                # pisadas seguidas sem encostar no chao
var hop_usado_t := -10.0
const FLIP_START_VZ := 650.0  # maior = comeca mais cedo na subida
var lunge_t := 0.0          # passo rapido para frente nos golpes da cadeia
var lunge_v := 0.0
var grab_t := 0.0
var knees := 0
var cast_cd := 0.0
var special_done := false
var taps: Array = []        # [[L/R/N, tempo, facing naquele momento]] para os toques duplos
var motion: Array = []      # [[token, tempo], ...] para detectar a meia-lua
var clock := 0.0
var ray: RayCast2D
# power-ups (segundos que faltam)
# energia da magia: cada magia gasta, e ela volta devagar e ao acertar golpes
const ENERGIA_MAX := 100.0
const CUSTO_MAGIA := 35.0
const CUSTO_PEDRA := 15.0      # frente-frente + soco
const ENERGIA_POR_SEG := 5.0
const ENERGIA_POR_ACERTO := 4.0
var energia := ENERGIA_MAX
var pw_forca := 0.0
var pw_vel := 0.0
var pw_inv := 0.0


func _ready() -> void:
	team = "player"
	display_name = Ctl.PERSONAGENS[Ctl.personagem]["nome"]
	max_hp = 120
	hp = max_hp
	setup_body(Ctl.personagem)
	sprite.scale *= float(Ctl.PERSONAGENS[Ctl.personagem].get("escala", 1.0))
	ray = RayCast2D.new()
	ray.collision_mask = 1
	ray.target_position = Vector2(GRAB_RAY, 0)
	ray.add_exception(self)
	add_child(ray)


func read_input(delta: float) -> void:
	_track_motion(Ctl.dir)
	_track_taps(Ctl.dir)
	if Ctl.atk_just:
		atk_buf = 0.25
		ultimo_soco = _now()
	if Ctl.jump_just:
		jump_buf = 0.12
	if hitstop > 0.0:
		return          # o buffer nao vence durante o congelamento
	atk_buf -= delta
	jump_buf -= delta


func dmg_mult() -> float:
	return 2.0 if pw_forca > 0.0 else 1.0


func is_invulnerable() -> bool:
	return super.is_invulnerable() or pw_inv > 0.0


func _speed() -> Vector2:
	return SPEED * (1.45 if pw_vel > 0.0 else 1.0)


func _powerups(delta: float) -> void:
	pw_forca = maxf(0.0, pw_forca - delta)
	pw_vel = maxf(0.0, pw_vel - delta)
	pw_inv = maxf(0.0, pw_inv - delta)
	var c := Color.WHITE
	if pw_inv > 0.0:
		var k := 0.5 + 0.5 * sin(clock * 18.0)
		c = Color(1.0 + 0.5 * k, 1.0 + 0.35 * k, 0.6 + 0.2 * k)
	elif pw_forca > 0.0:
		c = Color(1.35, 0.8, 0.8)
	elif pw_vel > 0.0:
		c = Color(0.85, 1.05, 1.45)
	sprite.modulate = c


func tick(delta: float) -> void:
	clock += delta
	if state != S.JUMP:
		qcf_no_ar = false
	if just_on_floor > 0.0:
		just_on_floor -= delta
		if Ctl.atk_just and state in [S.IDLE, S.WALK]:
			_golpe_no_pouso()
			return
	ganha_energia(ENERGIA_POR_SEG * delta)
	_powerups(delta)
	cast_cd -= delta
	combo_timer -= delta
	chain_window -= delta
	var d: Vector2 = Ctl.dir

	match state:
		S.IDLE, S.WALK:
			_free_move(d)
		S.ATTACK when jump_buf > 0.0:
			# PULO no meio da sequencia de golpes: para de bater e pula na hora
			combo = 0
			combo_timer = 0.0
			atk_buf = 0.0
			lunge_t = 0.0
			_pular(d)
		S.ATTACK:
			if lunge_t > 0.0:
				lunge_t -= delta
				vel = Vector2(lunge_v, 0.0)
			else:
				vel = Vector2.ZERO
			_attack_cancel(d)
		S.CAST:
			vel = Vector2.ZERO
		S.JUMP when hop:
			pass                      # pulinho: so atravessa, o soco fica guardado para o pouso
		S.JUMP:
			if _qcf():
				qcf_no_ar = true      # completou a meia-lua no ar: guarda para o pouso
			if flip_pending and vz <= FLIP_START_VZ and not air_attack:
				_start_flip()
			var perto_do_chao := vz < 0.0 and _falta_pousar() < TEMPO_SEM_VOADORA
			if atk_buf > 0.0 and not air_attack and not perto_do_chao:
				atk_buf = 0.0
				air_attack = true
				flip_pending = false
				anim_speed = 1.0
				attack_hit.clear()
				air_hit = false
				anim("jumpkick", true)
			if air_attack:
				if hit_check(109.0, 10, false, 105.0, 0.75):
					air_hit = true
			if pisao_combo > 0:
				# no quique da pisada da para ir para o fundo/frente da rua (pegar o doidao da outra faixa)
				vel.y = d.y * _speed().y * 0.8
		S.GRAB:
			_grab_tick(d)
		S.THROWING:
			vel = Vector2.ZERO
		S.SPECIAL:
			vel = Vector2.ZERO
			if not special_done and state_t > 0.12:
				special_done = true
				for t in level.targets_for(self):
					if absf(t.position.x - position.x) < 170.0 and absf(t.position.y - position.y) < 60.0:
						t.take_hit(self, int(18 * dmg_mult()), true)
			if state_t > 0.55:
				set_state(S.IDLE)


func _free_move(d: Vector2) -> void:
	if absf(d.x) > 0.2:
		facing = 1 if d.x > 0.0 else -1
	if Ctl.spec_just and hp > 10:
		_special()
		return
	if atk_buf > 0.0:
		atk_buf = 0.0
		if not _try_special_moves():
			_attack()
		return
	if _quer_hop(d):
		_hop(d)
		return
	if jump_buf > 0.0:
		_pular(d)
		return
	vel = Vector2(d.x * _speed().x, d.y * _speed().y)
	go(S.WALK if d.length() > 0.2 else S.IDLE)
	# agarrao: andando contra um inimigo, o raio nos pes encosta nele
	if absf(d.x) > 0.3:
		ray.target_position = Vector2(GRAB_RAY * facing, 0)
		ray.force_raycast_update()
		if ray.is_colliding():
			var e := ray.get_collider() as Fighter
			if e and e.team == "enemy" and e.can_be_grabbed():
				_start_grab(e)


# ------------------------------------------------------------ golpes
const RECOVERY_FROM := {"atk1": 3, "atk2": 3, "atk3": 3, "rkick": 3, "bkick": 3, "upper": 3}
const NORMAL := ["atk1", "atk2", "atk3"]
const CHAIN := ["atk1", "rkick", "bkick", "upper"]   # depois de acertar a voadora


func _seq() -> Array:
	return CHAIN if chain_mode else NORMAL


func _quer_hop(d: Vector2) -> bool:
	var t := _now()
	# toque: dois toquinhos do lado da frente do joystick, segurando o segundo
	if Ctl.dhold_on and t - Ctl.dhold_t >= HOP_SEGURA:
		Ctl.dhold_on = false
		facing = Ctl.dhold_dir
		return true
	# teclado / joystick: frente, solta, frente e segura
	if d.x * facing < 0.5 or taps.size() < 3:
		return false
	var x1: Array = taps[-3]
	var n: Array = taps[-2]
	var x2: Array = taps[-1]
	if n[0] != "N" or x1[0] != x2[0] or x1[0] == "N" or x2[1] == hop_usado_t:
		return false
	if x2[1] - x1[1] > 0.4 or t - x2[1] < HOP_SEGURA or t - x2[1] > 0.4:
		return false
	var dirx := 1 if x2[0] == "R" else -1
	if dirx != facing:
		return false
	hop_usado_t = x2[1]
	return true


func _hop(d: Vector2) -> void:
	Ctl.dtap_dir = 0
	set_state(S.JUMP)
	hop = true
	air_attack = false
	flip_pending = false
	vz = HOP_VZ
	z = 1.0
	vel = Vector2(facing * HOP_VX, d.y * _speed().y * 0.4)
	invuln = 0.28          # passa pelo meio dos inimigos sem levar golpe
	anim("jump", true)


func _falta_pousar() -> float:
	# segundos ate encostar no chao, caindo (vale para qualquer altura de pulo)
	var g := JUMP_GRAV * FALL_MULT
	return (vz + sqrt(vz * vz + 2.0 * g * maxf(z, 0.0))) / g


func _start_flip() -> void:
	# o giro dura exatamente o tempo da queda, para ele terminar em pe no chao
	flip_pending = false
	# tempo que falta: o resto da subida + a queda inteira
	var rise_t := maxf(vz, 0.0) / JUMP_GRAV
	var top := z + maxf(vz, 0.0) * maxf(vz, 0.0) / (2.0 * JUMP_GRAV)
	var fall_t := rise_t + sqrt(2.0 * top / (JUMP_GRAV * FALL_MULT))
	var sf := sprite.sprite_frames
	var anim_t := sf.get_frame_count("flip") / sf.get_animation_speed("flip")
	anim("flip", true)
	anim_speed = anim_t / maxf(fall_t * 0.9, 0.05)


func pisou_doidao() -> void:
	pisao_combo += 1
	vz = PISAO_ALTO if (Ctl.jump_held or jump_buf > 0.0) else PISAO_QUIQUE
	jump_buf = 0.0
	air_attack = false
	air_hit = false
	flip_pending = false
	hitstop = 0.06


func _land() -> void:
	hop = false
	pisao_combo = 0
	var hit_in_air := state == S.JUMP and air_hit
	super._land()
	air_hit = false
	if hit_in_air:
		chain_window = 0.6
		combo = 0              # comeca a cadeia do zero, mesmo se havia combo antes do pulo
		combo_timer = 0.0
	if qcf_no_ar:
		qcf_no_ar = false
		qcf_ate = _now() + MAGIA_GUARDADA_POUSO
	if state == S.IDLE:
		just_on_floor = JUST_ON_FLOOR_TEMPO
		# apertou soco no fim da queda (ou agora): sai o golpe ja no quadro do pouso,
		# sem esperar animacao, intervalo nem o proximo quadro
		if _now() - ultimo_soco < ANTES_DE_POUSAR:
			_golpe_no_pouso()


func _golpe_no_pouso() -> void:
	atk_buf = 0.0
	ultimo_soco = -10.0
	if not _try_special_moves():
		if not hit_in_air_pending():
			combo = 0
			combo_timer = 0.0
		_attack()


func hit_in_air_pending() -> bool:
	return chain_window > 0.0


func _pular(d: Vector2) -> void:
	jump_buf = 0.0
	set_state(S.JUMP)
	hop = false
	air_attack = false
	vz = PULO_VZ
	z = 1.0
	vel = Vector2(d.x * _speed().x, d.y * _speed().y * 0.6)
	flip_pending = absf(d.x) > 0.3   # pulando para o lado: mortal na descida


func _attack_cancel(d: Vector2) -> void:
	# depois que o golpe ja saiu (fim da animacao = recuperacao), da para cancelar:
	# soco de novo continua o combo, ou vira e soca para o outro lado na hora.
	var a := String(sprite.animation)
	if not RECOVERY_FROM.has(a) or sprite.frame < RECOVERY_FROM[a]:
		return
	var back := d.x * facing < -0.3
	if atk_buf > 0.0 and (_qcf() or _double_tap() != ""):
		var buf := atk_buf
		atk_buf = 0.0
		if _try_special_moves():   # finaliza o combo com a magia
			combo = 0
			combo_timer = 0.0
			return
		atk_buf = buf
	if atk_buf > 0.0:
		atk_buf = 0.0
		if back:
			facing = -facing
			combo = 0
		elif combo >= _seq().size():
			combo = 0
		combo_timer = 1.0
		_attack()
	elif back or (d.length() > 0.3 and combo >= _seq().size()):
		combo_timer = 0.35
		if back:
			facing = -facing
		set_state(S.IDLE)


func _attack() -> void:
	if combo_timer <= 0.0 or combo >= _seq().size():
		combo = 0
	if combo == 0:
		chain_mode = chain_window > 0.0
		chain_window = 0.0
	var a: String = _seq()[combo]
	combo += 1
	attack_hit.clear()
	set_state(S.ATTACK)
	anim(a, true)
	lunge_t = 0.0
	if chain_mode:
		_lunge()


func _lunge() -> void:
	# na cadeia, encosta rapido no inimigo da frente para os golpes emendarem
	var best: Fighter = null
	var best_dx := 160.0
	for t in level.enemies:
		var dx: float = (t.position.x - position.x) * facing
		if dx > 0.0 and dx < best_dx and absf(t.position.y - position.y) < DEPTH_HIT and not t.is_invulnerable():
			best = t
			best_dx = dx
	if best and best_dx > 72.0:
		lunge_t = 0.08
		lunge_v = (best_dx - 72.0) / 0.08 * facing


func on_active(a: String, f: int) -> void:
	match a:
		"atk1":
			if f == 1: hit_check(100.0 if chain_mode else 85.0, 6, false, 60.0, 0.6 if chain_mode else 0.3)
		"rkick":
			if f == 2: hit_check(115.0, 8, false, 60.0, 0.6)
		"bkick":
			if f == 2: hit_check(118.0, 9, false, 60.0, 0.6)
		"upper":
			if f == 1 or f == 2:
				if hit_check(90.0, 14, false, 60.0, 0.3, true):
					level.show_msg("GANCHO!", 0.7)
					level.shake(8.0)
		"atk2":
			if f == 1: hit_check(90.0, 7, false)
		"atk3":
			if f == 1 or f == 2: hit_check(109.0, 12, true)
		"knee":
			if f == 1 and held:
				held.hp -= int(7 * dmg_mult())
				hitstop = 0.06
				held.hitstop = 0.06
				level.spark(held.global_position + Vector2(-facing * 8, -100))
				level.on_damage(held, self, int(7 * dmg_mult()))
				knees += 1
				if knees >= 3 or held.hp <= 0:
					var e := held
					release_held()
					e.knockdown(float(facing))
		"throw":
			if f == 1 and held:
				var e := held
				held = null
				e.holder = null
				e.thrower = self
				e.position.x = position.x + facing * 27
				e.facing = -facing
				e.set_state(S.THROWN)
				e.z = 40.0
				e.vz = 520.0
				e.vel = Vector2(facing * 400.0, 0.0)
		"cast":
			if f == 2:
				level.fireball(self)
		"boom":
			if f == 2:
				level.onda(self, -facing)      # a perna vai para tras e a onda sai para tras
		"stone":
			if f == 4:
				level.pedra(self)


func on_anim_end(a: String) -> void:
	match a:
		"atk1", "atk2", "atk3", "rkick", "bkick", "upper":
			if state != S.ATTACK:
				return
			if atk_buf > 0.0 and (_qcf() or _double_tap() != ""):
				atk_buf = 0.0
				if _try_special_moves():
					combo = 0
					return
			if atk_buf > 0.0 and combo < _seq().size():
				atk_buf = 0.0
				combo_timer = 1.0
				_attack()
			else:
				combo_timer = 0.35 if combo < _seq().size() else 0.0
				set_state(S.IDLE)
		"knee":
			if state == S.GRAB:
				anim("grab")
		"throw":
			if state == S.THROWING:
				set_state(S.IDLE)
		"cast", "boom", "stone":
			if state == S.CAST:
				set_state(S.IDLE)
		"flip":
			if state == S.JUMP and not air_attack:
				anim("jump")
				sprite.set_frame_and_progress(1, 0.0)


# ------------------------------------------------------------ agarrao
func _start_grab(e: Fighter) -> void:
	held = e
	e.holder = self
	e.set_state(S.GRABBED)
	e.facing = -facing
	grab_t = 0.0
	knees = 0
	vel = Vector2.ZERO
	set_state(S.GRAB)
	anim("grab")


func _grab_tick(d: Vector2) -> void:
	vel = Vector2.ZERO
	grab_t += delta_safe()
	if held == null or held.state != S.GRABBED:
		held = null
		set_state(S.IDLE)
		return
	held.position = Vector2(position.x + facing * 48.0, position.y)
	if jump_buf > 0.0:
		jump_buf = 0.0
		# segurando para tras + pulo = arremessa para tras
		if d.x * facing < -0.3:
			facing = -facing
			held.position.x = position.x + facing * 48.0
		set_state(S.THROWING)
		anim("throw", true)
	elif atk_buf > 0.0 and sprite.animation != "knee":
		atk_buf = 0.0
		anim("knee", true)
	elif grab_t > 2.3:
		release_held()
		set_state(S.IDLE)


func delta_safe() -> float:
	return get_physics_process_delta_time()


# ---------------------------------------------------- especial e magia
func _special() -> void:
	hp -= 8
	level.on_damage(self, self, 0)
	special_done = false
	set_state(S.SPECIAL)
	level.aura(self)


func _pode_magia(custo := CUSTO_MAGIA) -> bool:
	if cast_cd > 0.0:
		return false
	if energia < custo:
		level.sem_energia()
		return false
	return true


func ganha_energia(n: float) -> void:
	energia = minf(ENERGIA_MAX, energia + n)


func _cast() -> void:
	energia -= CUSTO_MAGIA
	motion.clear()
	cast_cd = 0.9
	set_state(S.CAST)


func _track_taps(d: Vector2) -> void:
	var tok := ""
	if d.length() < 0.3:
		tok = "N"
	elif absf(d.x) > 0.6 and absf(d.y) < 0.55:
		tok = "R" if d.x > 0.0 else "L"
	if tok != "" and (taps.is_empty() or taps[-1][0] != tok):
		taps.append([tok, _now(), facing])
		if taps.size() > 6:
			taps.pop_front()


func _double_tap() -> String:
	# dois toques rapidos para frente: lado, solta, lado (no teclado/joystick)
	# ou dois toquinhos na tela, na frente do joystick. Devolve "F" ou "".
	var t := _now()
	if Ctl.dhold_on or Ctl.dhold_segura:
		# dois toquinhos segurando o segundo + SOCO: pedra (mesmo se ja virou pulinho)
		Ctl.dhold_on = false
		Ctl.dhold_segura = false
		facing = Ctl.dhold_dir
		return "F"
	if Ctl.dtap_dir != 0 and t - Ctl.dtap_time < 0.7:
		facing = Ctl.dtap_dir
		return "F"
	var a := taps.duplicate()
	if not a.is_empty() and a[-1][0] == "N" and t - a[-1][1] < 0.2:
		a.pop_back()
	# ainda segurando a frente do 2o toque: a pedra continua valendo (frente, frente, segura + SOCO)
	var tok_agora := "R" if Ctl.dir.x > 0.5 else ("L" if Ctl.dir.x < -0.5 else "N")
	var segurando: bool = not a.is_empty() and a[-1][0] != "N" and a[-1][0] == tok_agora
	if not a.is_empty() and a[-1][1] == hop_usado_t and not segurando:
		return ""
	if a.size() < 3:
		return ""
	var x1: Array = a[-3]
	var n: Array = a[-2]
	var x2: Array = a[-1]
	if n[0] != "N" or x1[0] != x2[0] or x1[0] == "N":
		return ""
	if x2[1] - x1[1] > 0.4 or t - x2[1] > (2.0 if segurando else 0.3):
		return ""
	var dirx := 1 if x1[0] == "R" else -1
	return "F" if dirx == x1[2] else ""


func _try_special_moves() -> bool:
	# golpes de comando: meia-lua (bola), tras-tras (onda para tras) e frente-frente (pedra)
	if (_qcf() or _now() < qcf_ate) and _pode_magia():
		qcf_ate = 0.0
		motion.clear()
		_cast()
		return true
	var dt := _double_tap()
	if dt == "":
		return false
	if dt == "F":
		if _pode_magia(CUSTO_PEDRA):
			taps.clear()
			Ctl.dtap_dir = 0
			energia -= CUSTO_PEDRA
			set_state(S.CAST)
			anim("stone", true)
			return true
	return false


func _now() -> float:
	return Time.get_ticks_msec() / 1000.0


func _track_motion(d: Vector2) -> void:
	var fx := d.x * facing
	var tok := ""
	if d.y > 0.5 and absf(d.x) < 0.45:
		tok = "B"            # baixo
	elif d.y > 0.25 and fx > 0.25:
		tok = "BF"           # baixo-frente
	elif fx > 0.5 and d.y < 0.35:
		tok = "F"            # frente
	if tok != "" and (motion.is_empty() or motion[-1][0] != tok):
		motion.append([tok, _now()])
		if motion.size() > 8:
			motion.pop_front()
	elif tok != "":
		motion[-1][1] = _now()    # ainda segurando: conta a partir de agora


func _qcf() -> bool:
	# meia-lua para frente: BAIXO e depois FRENTE (o baixo-frente no meio e opcional),
	# tudo em 0,6 s e a frente (ou baixo-frente) ha pouco tempo. Aceita feito bem rapido.
	var t := _now()
	var i := motion.size() - 1
	if i < 1:
		return false
	var last: Array = motion[i]
	if not (last[0] == "F" or last[0] == "BF") or t - last[1] > 0.35:
		return false
	while i >= 0:
		var m: Array = motion[i]
		if t - m[1] > 0.6:
			return false
		if m[0] == "B":
			return true
		i -= 1
	return false

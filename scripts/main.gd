extends Node2D
## Fase teste: rua de Lisboa, 4 ondas de capangas, camera que trava a cada onda.

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
const FireballScript = preload("res://scripts/fireball.gd")
const TouchScript = preload("res://scripts/touch_controls.gd")
const ItemScript = preload("res://scripts/item.gd")
const BreakableScript = preload("res://scripts/breakable.gd")
const BebadaScript = preload("res://scripts/bebada.gd")
const ScooterScript = preload("res://scripts/scooter.gd")
const PedraScript = preload("res://scripts/pedra.gd")
const Fases = preload("res://scripts/fases.gd")
const ChuvaScript = preload("res://scripts/chuva.gd")
const FRENTE_Y := 1075.0     # onde comeca o primeiro plano de baixo

# itens: comida da vida, dinheiro da pontos, power-ups duram alguns segundos
const ITEMS := {
	"nata": {"tipo": "vida", "valor": 20, "txt": "PASTEL DE NATA +20"},
	"bifana": {"tipo": "vida", "valor": 40, "txt": "BIFANA +40"},
	"frango": {"tipo": "vida", "valor": 999, "txt": "FRANGO! VIDA CHEIA"},
	"moeda": {"tipo": "pontos", "valor": 500, "txt": "+500"},
	"notas": {"tipo": "pontos", "valor": 2000, "txt": "+2000"},
	"luva": {"tipo": "power", "valor": 12.0, "txt": "FORÇA x2"},
	"tenis": {"tipo": "power", "valor": 12.0, "txt": "VELOCIDADE"},
	"estrela": {"tipo": "power", "valor": 8.0, "txt": "INVENCÍVEL"},
}
# o que pode sair de cada coisa (peso de sorteio)
const DROPS := {
	"caixote": {"nata": 30, "bifana": 20, "moeda": 20, "notas": 8, "luva": 8, "tenis": 8, "estrela": 6},
	"lixo": {"moeda": 30, "nata": 25, "bifana": 15, "frango": 10, "luva": 7, "tenis": 7, "estrela": 6},
	"inimigo": {"moeda": 40, "nata": 30, "bifana": 15, "notas": 10, "luva": 2, "tenis": 2, "estrela": 1},
}

# zoom da camera muda com a orientacao da tela (ver _ajusta_zoom)
const ALTURA_DEITADO := 760.0   # deitado: quanto do mundo aparece na altura (mais = mais predio)
const LARGURA_EM_PE := 1000.0   # em pe: quanto do mundo aparece na largura (menos = maior)
const CENTRO_EM_PE := 880.0     # em pe: a rua fica perto do meio da tela
const TILE := 2048.0
const ARENA_EXTRA := 260.0     # quanto a arena de cada onda passa da tela, de cada lado
const VOLTA_MAX := 500.0       # quanto da para voltar para tras fora das ondas
const OLHAR_A_FRENTE := 140.0  # a camera fica um pouco a frente de para onde ele olha

# dados da fase atual (cenario, ondas, objetos, chuva): ver fases.gd
var F: Dictionary
var waves: Array = []
var level_end := 6400.0
var chuva: Node
var chao_fx: Node2D
var nuvens: Array = []
var wave_i := 0
var to_spawn := 0
var spawn_t := 0.0
var spawn_side := 1
var in_wave := false

var player: Fighter
var enemies: Array = []
var actors: Node2D
var fx_layer: Node2D
var cam: Camera2D
var lock_l := 0.0
var lock_r := 0.0
var shake_amt := 0.0
var score := 0
var finished := false
var proxima := false     # terminou a fase e tem outra depois
var breakables: Array = []
var bebadas: Array = []
var bebada_t := 4.0
var carros: Array = []      # [sprite, velocidade]
var ceu_vivo: Node2D
var gaivotas: Array = []    # [sprite, velocidade, fase]
var gaivota_t := 3.0
var gaivota_frames: SpriteFrames
var scooters: Array = []
var scooter_t := 14.0
var ultimo_jeito_doidao := "um"
var jeito_forcado := ""

# HUD
var hp_bar: TextureProgressBar
var en_bar: TextureProgressBar
var en_name: Label
var en_t := 0.0
var score_lbl: Label
var msg: Label
var msg_t := 0.0
var pw_icon: TextureRect
var hud_root: Control
var flash: ColorRect
var en_bar_p: TextureProgressBar
var sem_energia_t := 0.0
var pw_lbl: Label


func _ready() -> void:
	randomize()
	var todas := Fases.lista()
	Ctl.fase = clampi(Ctl.fase, 0, todas.size() - 1)
	F = todas[Ctl.fase]
	Ctl.trocou_cena(true)
	if F.has("cena"):
		# fase com cena propria (o bonus da trotinete)
		get_tree().change_scene_to_file.call_deferred(F["cena"])
		set_physics_process(false)
		set_process(false)
		return
	waves = F["ondas"].duplicate(true)
	level_end = F["fim"]
	_build_background()
	chao_fx = Node2D.new()          # respingos e pocas da chuva (por baixo dos lutadores)
	add_child(chao_fx)
	actors = Node2D.new()
	actors.y_sort_enabled = true
	add_child(actors)
	fx_layer = Node2D.new()
	fx_layer.z_index = 10
	add_child(fx_layer)
	_build_props()

	player = PlayerScript.new()
	player.level = self
	player.position = Vector2(260.0, 900.0)
	actors.add_child(player)

	cam = Camera2D.new()
	_ajusta_zoom()
	get_viewport().size_changed.connect(_ajusta_zoom)
	add_child(cam)
	cam.make_current()
	lock_r = waves[0]["at"] + _vis().x * 0.5
	_update_camera(1.0)

	_build_hud()
	var cl := CanvasLayer.new()
	cl.layer = 20
	add_child(cl)
	cl.add_child(TouchScript.new())
	chuva = ChuvaScript.new()
	chuva.level = self
	chuva.chao_fx = chao_fx
	chuva.nuvens = nuvens
	add_child(chuva)
	show_msg(String(F["nome"]) + "\nVAI!", 1.6)


# --------------------------------------------------------------- mundo
func walk_top(_x: float) -> float:
	return 815.0       # logo abaixo do meio-fio: so anda na rua (funcao de x: permite caminho na diagonal)


func walk_bottom(_x: float) -> float:
	return 1055.0


func _vis() -> Vector2:
	return get_viewport_rect().size / cam.zoom.x


func _em_pe() -> bool:
	var vs := get_viewport_rect().size
	return vs.y > vs.x


func _ajusta_zoom() -> void:
	# deitado: mostra mais predio em cima; em pe: personagens grandes e a rua no meio da tela
	var vs := get_viewport_rect().size
	var z := vs.x / LARGURA_EM_PE if _em_pe() else vs.y / ALTURA_DEITADO
	cam.zoom = Vector2(z, z)


func clamp_player_x(x: float) -> float:
	var half := _vis().x * 0.5
	var lo := maxf(cam.position.x - half + 30.0, lock_l + 30.0)
	var hi := minf(cam.position.x + half - 30.0, lock_r - 30.0)
	return clampf(x, lo, maxf(lo, hi))


func _cenario(file: String) -> String:
	# "../x.png" = da pasta comum (assets/cenario/); senao, da pasta da fase
	if file.begins_with("../"):
		return "res://assets/cenario/" + file.substr(3)
	return "res://assets/cenario/" + String(F["pasta"]) + file


func _layer(file: String, scroll: float) -> Parallax2D:
	var p := Parallax2D.new()
	p.scroll_scale = Vector2(scroll, 1.0)
	p.repeat_size = Vector2(TILE, 0.0)
	p.repeat_times = 1          # uma copia de cada lado ja cobre a tela (como no Jardim); menos desenho
	var s := Sprite2D.new()
	s.texture = load(_cenario(file))
	s.centered = false
	# imagem menor que o bloco (o ceu de 512 px): estica para cobrir os 2048 px
	if s.texture.get_width() < TILE:
		var k := TILE / float(s.texture.get_width())
		s.scale = Vector2(k, k)
	p.add_child(s)
	add_child(p)
	return p


func _build_background() -> void:
	# parallax: quanto mais longe, mais devagar anda (o predio da frente anda junto com o chao)
	for c in F["fundo"]:
		if c[0] == "GAIVOTAS":
			ceu_vivo = Node2D.new()                  # gaivotas voando (atras dos predios)
			add_child(ceu_vivo)
			continue
		var l := _layer(c[0], c[1])
		l.get_child(0).position.y = c[2]
		l.autoscroll = Vector2(c[3], 0.0)
		if String(c[0]).contains("ceu") or String(c[0]).contains("nuvens"):
			nuvens.append(l)                         # a chuva escurece o ceu e as nuvens
	var rua := _layer("3_predios.png", 1.0)
	var chao := Sprite2D.new()
	chao.texture = load(_cenario("4_chao.png"))
	chao.centered = false
	rua.add_child(chao)
	var extra := Sprite2D.new()                      # o chao continua para baixo (tela em pe)
	extra.texture = load(_cenario("4b_chao_extra.png"))
	extra.centered = false
	extra.position.y = 1080.0
	rua.add_child(extra)
	# primeiro plano de baixo: quanto mais perto, mais rapido. So aparece com o celular em pe.
	for c in F["frente"]:
		var l := _layer(c[0], c[2])
		l.get_child(0).position.y = FRENTE_Y + float(c[1])
		if F.has("veiculos") and c[0] == F["veiculos"]["camada"]:
			_carros(l)


func _carros(pista: Parallax2D) -> void:
	# carrinhos (Lisboa) ou barcos rabelos (Porto) passando na camada da frente:
	# moram dentro da camada, entao tem o mesmo parallax
	var v: Dictionary = F["veiculos"]
	var imgs: Array = v["imagens"]
	for i in imgs.size():
		var s := Sprite2D.new()
		s.texture = load(_cenario(imgs[i]))
		s.centered = false
		var faixa: int = i % 2
		var dir := -1 if faixa == 0 else 1
		s.flip_h = dir < 0
		s.offset = v["offset"]
		s.position = Vector2(randf_range(0.0, TILE), FRENTE_Y + float(v["faixas"][faixa]))
		pista.add_child(s)
		Volume.aplicar(s, 34.0, 10, dir)      # volume (copias escuras atras)
		carros.append([s, dir * randf_range(v["vel"][0], v["vel"][1])])


func _gaivotas(delta: float) -> void:
	# de vez em quando passa um bando de 1 a 3 gaivotas pelo ceu
	gaivota_t -= delta
	if gaivota_t <= 0.0:
		gaivota_t = randf_range(7.0, 14.0)
		if gaivota_frames == null:
			gaivota_frames = SpriteFrames.new()
			gaivota_frames.set_animation_speed("default", 7.0)
			var tex: Texture2D = load("res://assets/cenario/gaivota.png")
			for i in 4:
				var at := AtlasTexture.new()
				at.atlas = tex
				at.region = Rect2(i * 90, 0, 90, 60)
				gaivota_frames.add_frame("default", at)
		var dir := 1 if randf() < 0.5 else -1
		var half := _vis().x * 0.5
		var y0 := randf_range(-180.0, 280.0)
		for k in randi_range(1, 3):
			var g := AnimatedSprite2D.new()
			g.sprite_frames = gaivota_frames
			g.flip_h = dir < 0
			g.scale = Vector2.ONE * randf_range(0.8, 1.1)
			g.position = Vector2(cam.position.x - dir * (half + 80.0 + k * 70.0), y0 + k * 35.0)
			g.play("default")
			g.frame = randi() % 4
			ceu_vivo.add_child(g)
			gaivotas.append([g, dir * randf_range(110.0, 150.0), randf() * TAU])
	for i in range(gaivotas.size() - 1, -1, -1):
		var gv: Array = gaivotas[i]
		var g: AnimatedSprite2D = gv[0]
		gv[2] += delta * 2.0
		g.position += Vector2(gv[1] * delta, sin(gv[2]) * 12.0 * delta)
		if absf(g.position.x - cam.position.x) > _vis().x * 0.5 + 400.0:
			g.queue_free()
			gaivotas.remove_at(i)


func _anda_carros(delta: float) -> void:
	for c in carros:
		var s: Sprite2D = c[0]
		s.position.x = fposmod(s.position.x + float(c[1]) * delta, TILE)


func _build_props() -> void:
	var tex: Texture2D = load("res://assets/cenario/poste.png")
	var x := 300.0
	while F["postes"] and x < level_end + 1200.0:
		var s := Sprite2D.new()
		s.texture = tex
		s.centered = false
		s.offset = Vector2(-10.0, -tex.get_height())
		s.position = Vector2(x, 795.0)
		actors.add_child(s)
		x += 1024.0
	for o in F["objetos"]:
		var b := BreakableScript.new()
		b.kind = o[1]
		b.level = self
		b.position = Vector2(o[0], o[2])
		breakables.append(b)
		actors.add_child(b)


# ---------------------------------------------------------------- loop
func _physics_process(delta: float) -> void:
	_waves(delta)
	_bebadas(delta)
	_anda_carros(delta)
	_gaivotas(delta)
	_scooter(delta)
	_powerup_hud()
	_update_camera(delta)
	en_t -= delta
	en_bar.visible = en_t > 0.0
	en_name.visible = en_t > 0.0
	msg_t -= delta
	if msg_t <= 0.0 and not finished:
		msg.visible = false
	if finished and Ctl.atk_just:
		if proxima:
			Ctl.fase += 1
		get_tree().reload_current_scene()
	elif finished and Ctl.jump_just:
		if proxima:
			Ctl.fase += 1     # foi pro menu depois de passar de fase: o menu ja mostra a proxima escolhida
		get_tree().change_scene_to_file("res://scenes/menu.tscn")


func _waves(delta: float) -> void:
	if not in_wave and wave_i < waves.size() and player.position.x >= waves[wave_i]["at"]:
		in_wave = true
		to_spawn = waves[wave_i]["count"]
		if wave_i == int(F["chuva_na_onda"]):
			chuva.comecar()
		spawn_t = 0.0
		# a arena da onda e mais larga que a tela: a camera ainda acompanha o jogador na briga
		lock_l = cam.position.x - _vis().x * 0.5 - ARENA_EXTRA
		lock_r = cam.position.x + _vis().x * 0.5 + ARENA_EXTRA
	if in_wave and to_spawn > 0:
		spawn_t -= delta
		if spawn_t <= 0.0:
			_spawn_enemy()
			to_spawn -= 1
			spawn_t = 0.8
	if in_wave and to_spawn == 0 and enemies.is_empty():
		in_wave = false
		wave_i += 1
		if wave_i < waves.size():
			lock_r = waves[wave_i]["at"] + _vis().x * 0.5
			show_msg("SIGA  >>", 2.0)
		else:
			lock_r = level_end
			show_msg("SIGA  >>", 2.0)
	if wave_i >= waves.size() and not finished and player.position.x > level_end - _vis().x * 0.5 - 60.0:
		if Ctl.fase + 1 < Fases.lista().size():
			proxima = true
			_end("FASE CONCLUÍDA!\nSOCO: ir para " + String(Fases.lista()[Ctl.fase + 1]["nome"]) + "\nPULO: menu")
		else:
			_end("VOCÊ ZEROU!\nSOCO: jogar de novo\nPULO: menu")


func _spawn_enemy() -> void:
	var e := EnemyScript.new()
	e.level = self
	var half := _vis().x * 0.5
	spawn_side = -spawn_side
	var x := cam.position.x + spawn_side * (half + 70.0)
	e.position = Vector2(x, randf_range(walk_top(x) + 20.0, walk_bottom(x) - 20.0))
	enemies.append(e)
	actors.add_child(e)


func _update_camera(delta: float) -> void:
	var vis := _vis()
	var half := vis.x * 0.5
	# a camera acompanha o jogador sempre, de leve e um pouco a frente: o parallax nao para
	var alvo := player.position.x + player.facing * OLHAR_A_FRENTE
	var target_x := clampf(alvo, lock_l + half, maxf(lock_l + half, lock_r - half))
	cam.position.x = lerpf(cam.position.x, target_x, clampf(delta * 3.0, 0.0, 1.0))
	if not in_wave:
		lock_l = maxf(lock_l, cam.position.x - half - VOLTA_MAX)
	# e sobe um pouquinho quando ele vai para o fundo da rua (mexe as camadas na vertical tambem)
	var base_y := 1062.0 - vis.y * 0.5
	if _em_pe():
		base_y = CENTRO_EM_PE
	var sobe := clampf((walk_bottom(player.position.x) - player.position.y) * 0.18, 0.0, 45.0)
	cam.position.y = lerpf(cam.position.y, base_y - sobe, clampf(delta * 3.0, 0.0, 1.0))
	shake_amt = maxf(0.0, shake_amt - delta * 30.0)
	cam.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_amt


# ----------------------------------------------------- servicos aos lutadores
func targets_for(f: Fighter) -> Array:
	if f.team == "player":
		return enemies + breakables + scooters
	return [player] if player.state != Fighter.S.DEAD else []


func teammates_of(f: Fighter) -> Array:
	return enemies if f.team == "enemy" else []


const MAX_ATTACKERS := 2      # quantos capangas podem vir bater ao mesmo tempo


func request_token(e: Fighter) -> bool:
	var n := 0
	for o in enemies:
		if o != e and o.role == o.ENGAGE:
			n += 1
	return n < MAX_ATTACKERS


func free_side(e: Fighter, pref: int) -> int:
	# o segundo atacante vem pelo outro lado
	for o in enemies:
		if o != e and o.role == o.ENGAGE and o.side == pref:
			return -pref
	return pref


func clamp_enemy_x(x: float) -> float:
	var half := _vis().x * 0.5
	return clampf(x, cam.position.x - half + 60.0, cam.position.x + half - 60.0)


func can_attack(_e: Fighter) -> bool:
	var n := 0
	for o in enemies:
		if o.state == Fighter.S.ATTACK:
			n += 1
	return n < 2


func on_damage(target: Fighter, _from, dmg: int) -> void:
	if target.team == "enemy" and _from == player and dmg > 0:
		player.ganha_energia(player.ENERGIA_POR_ACERTO)
	if target.team == "enemy":
		score += dmg * 10
		score_lbl.text = "%06d" % score
		en_name.text = target.display_name
		en_bar.max_value = target.max_hp
		en_bar.value = maxi(target.hp, 0)
		en_t = 2.0
	else:
		hp_bar.value = maxi(player.hp, 0)


func fighter_died(f: Fighter) -> void:
	if f.team == "enemy":
		enemies.erase(f)
		if randf() < 0.3:
			drop_item(f.global_position, "inimigo")
		f.queue_free()
	elif not finished:
		_end("FIM DE JOGO\nSOCO: jogar de novo\nPULO: trocar personagem")


# ------------------------------------------------------ itens e objetos
func _sorteia(tabela: Dictionary) -> String:
	var total := 0
	for k in tabela:
		total += tabela[k]
	var r := randi() % total
	for k in tabela:
		r -= tabela[k]
		if r < 0:
			return k
	return tabela.keys()[0]


func drop_item(pos: Vector2, de: String) -> void:
	var it := ItemScript.new()
	it.kind = _sorteia(DROPS[de])
	it.level = self
	it.position = Vector2(pos.x, clampf(pos.y, walk_top(pos.x) + 5.0, walk_bottom(pos.x) - 5.0))
	it.z = 30.0
	it.vz = 420.0
	it.vx = randf_range(-60.0, 60.0)
	actors.add_child(it)


func break_object(b: Node2D) -> void:
	breakables.erase(b)
	_fx("lascas", b.global_position + Vector2(0, -60), 1.0)
	shake(4.0)
	drop_item(b.global_position, b.kind)
	b.queue_free()


func pickup(kind: String, pos: Vector2) -> void:
	var info: Dictionary = ITEMS[kind]
	var cor := Color(1, 1, 1)
	match info["tipo"]:
		"vida":
			player.hp = mini(player.max_hp, player.hp + int(info["valor"]))
			hp_bar.value = player.hp
			cor = Color(0.5, 1.0, 0.5)
		"pontos":
			score += int(info["valor"])
			score_lbl.text = "%06d" % score
			cor = Color(1.0, 0.85, 0.3)
		"power":
			var secs: float = info["valor"]
			match kind:
				"luva": player.pw_forca = secs
				"tenis": player.pw_vel = secs
				"estrela": player.pw_inv = secs
			cor = Color(1.0, 0.6, 0.2)
	popup(info["txt"], pos + Vector2(0, -90), cor)


# textos voando (pontos, itens): uma reserva de etiquetas reaproveitadas, sem criar e apagar no meio da luta
var _popups: Array = []
var _pw_tex := {}


func _popup_livre() -> Label:
	for l in _popups:
		if not l.visible:
			return l
	if _popups.size() < 12:
		var n := _label(30)
		n.add_theme_constant_override("outline_size", 10)
		n.visible = false
		fx_layer.add_child(n)
		_popups.append(n)
		return n
	var velha: Label = _popups.pop_front()     # todas ocupadas: reusa a mais antiga
	_popups.append(velha)
	return velha


func popup(texto: String, pos: Vector2, cor: Color) -> void:
	var l := _popup_livre()
	if l.has_meta("tw"):
		var antigo: Tween = l.get_meta("tw")
		if antigo and antigo.is_valid():
			antigo.kill()
	l.text = texto
	l.add_theme_color_override("font_color", cor)
	l.position = pos - Vector2(texto.length() * 9.0, 0)
	l.modulate.a = 1.0
	l.visible = true
	var tw := create_tween()
	tw.tween_property(l, "position:y", l.position.y - 70.0, 1.0)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 1.0).set_delay(0.4)
	tw.tween_callback(l.hide)
	l.set_meta("tw", tw)


func sem_energia() -> void:
	# tentou a magia sem energia: aviso e a barra pisca vermelha
	if sem_energia_t > 0.0:
		return
	sem_energia_t = 0.6
	popup("SEM ENERGIA", player.global_position + Vector2(0, -260), Color(0.6, 0.75, 1.0))
	en_bar_p.modulate = Color(2.0, 0.4, 0.4)
	var tw := create_tween()
	tw.tween_property(en_bar_p, "modulate", Color.WHITE, 0.5)


func _powerup_hud() -> void:
	sem_energia_t -= get_physics_process_delta_time()
	en_bar_p.value = player.energia
	# barra cheia o suficiente para uma magia fica mais clara
	en_bar_p.self_modulate = Color(1.25, 1.25, 1.4) if player.energia >= player.CUSTO_MAGIA else Color(0.65, 0.65, 0.75)
	var t := 0.0
	var k := ""
	for pair in [["estrela", player.pw_inv], ["luva", player.pw_forca], ["tenis", player.pw_vel]]:
		if pair[1] > t:
			t = pair[1]
			k = pair[0]
	pw_icon.visible = t > 0.0
	pw_lbl.visible = t > 0.0
	if t > 0.0:
		if not _pw_tex.has(k):
			_pw_tex[k] = load("res://assets/sprites/item_" + k + ".png")
		if pw_icon.texture != _pw_tex[k]:
			pw_icon.texture = _pw_tex[k]
		var txt := "%d" % ceili(t)
		if pw_lbl.text != txt:          # trocar o texto refaz o layout: so quando muda
			pw_lbl.text = txt


# ------------------------------------------------------------ figurantes
func _bebadas(delta: float) -> void:
	bebada_t -= delta
	if bebada_t > 0.0 or finished or not F["bebadas"]:
		return
	bebada_t = randf_range(9.0, 16.0)
	if bebadas.size() >= 2:
		return
	var b := BebadaScript.new()
	b.nome = "bebada1" if randf() < 0.5 else "bebada2"
	b.level = self
	var side := -1 if randf() < 0.5 else 1
	b.dir = -side
	var x := cam.position.x + side * (_vis().x * 0.5 + 60.0)
	b.position = Vector2(x, randf_range(walk_top(x) + 25.0, walk_bottom(x) - 25.0))
	bebadas.append(b)
	actors.add_child(b)


func _scooter(delta: float) -> void:
	# de vez em quando passa o doidao de trotinete na faixa em que o jogador esta
	scooter_t -= delta
	if scooter_t > 0.0 or finished or not scooters.is_empty() or player.state == Fighter.S.DEAD:
		return
	scooter_t = randf_range(20.0, 35.0)
	# o doidao alterna o jeito de chegar (da segunda onda em diante); quando vem mais de um,
	# cada um chega 0,52 s depois do outro: o quique da pisada cai certinho no proximo (combo)
	#   um     - so um, como antes
	#   fila   - 2 ou 3 na mesma faixa, do mesmo lado
	#   lados  - 2, um de cada lado da tela, na mesma faixa
	#   faixas - 2 ou 3 do mesmo lado, cada um numa faixa (no quique da pisada da para mudar de faixa no ar)
	var jeito := "um"
	if wave_i >= 1:
		jeito = ["um", "um", "fila", "lados", "faixas"][randi() % 5]
	if jeito == ultimo_jeito_doidao and jeito != "um":
		jeito = "um"                 # nao repete o mesmo jeito especial duas vezes seguidas
	if jeito_forcado != "":
		jeito = jeito_forcado        # usado nos testes
	ultimo_jeito_doidao = jeito
	var dir := 1 if randf() < 0.5 else -1
	var n := 1
	match jeito:
		"fila", "faixas": n = 2 if randf() < 0.6 else 3
		"lados": n = 2
	var y0: float = player.position.y
	var x0: float = cam.position.x
	for i in n:
		var s := ScooterScript.new()
		s.level = self
		s.dir = -dir if (jeito == "lados" and i == 1) else dir
		s.atraso = i * 0.52
		if jeito == "lados":
			# cada lado esta a uma distancia diferente do jogador: acerta a saida para chegarem 0,52 s um do outro
			var extra: float = 0.52 + 2.0 * dir * (player.position.x - x0) / ScooterScript.SPEED
			if i == 0:
				s.atraso = maxf(0.0, -extra)
			else:
				s.atraso = maxf(0.0, extra)
		var y := y0
		if jeito == "faixas" and i > 0:
			y = clampf(y0 + (70.0 if i % 2 == 1 else -70.0) * (1.0 if y0 < (walk_top(x0) + walk_bottom(x0)) * 0.5 else -1.0),
				walk_top(x0), walk_bottom(x0))
		s.position = Vector2(x0, y)
		scooters.append(s)
		actors.add_child(s)


func _aplica_premios() -> void:
	# premios do combo de pisadas no bonus: comeca a fase ja com o power-up
	if Ctl.premios.is_empty():
		return
	var nomes := []
	for pr in Ctl.premios:
		match pr:
			"forca":
				player.pw_forca = 20.0
				nomes.append("FORÇA")
			"inv":
				player.pw_inv = 12.0
				nomes.append("INVENCÍVEL")
	Ctl.premios.clear()
	# mostra depois do "VAI!" (o texto da tela ainda nao existe neste momento)
	get_tree().create_timer(1.6).timeout.connect(func(): show_msg("PRÊMIO DO BÔNUS:\n" + " + ".join(nomes), 2.5))


func add_score(n: int, pos: Vector2) -> void:
	score += n
	score_lbl.text = "%06d" % score
	popup("+%d" % n, pos, Color(1.0, 0.85, 0.3))


func is_far_offscreen(x: float, dir: int) -> bool:
	var half := _vis().x * 0.5
	return (dir > 0 and x > cam.position.x + half + 150.0) or (dir < 0 and x < cam.position.x - half - 150.0)


func magic_hit(t, pos: Vector2, label := "MAGIA!", cor := Color(0.5, 0.9, 1.0), tint := Color(0.5, 0.9, 2.0)) -> void:
	# destaque de quando a magia acerta: explosao com particulas, clarao azul na tela,
	# o inimigo fica azul por um instante, tremida e o texto "MAGIA!"
	_fx("impacto", pos, 1.2)
	shake(12.0)
	popup(label, pos + Vector2(0, -70), cor)
	if "sprite" in t and t.sprite:
		t.sprite.modulate = tint
		var tw := create_tween()
		tw.tween_property(t.sprite, "modulate", Color.WHITE, 0.45)
	flash.color = Color(cor.r, cor.g, cor.b, 0.35)
	var tf := create_tween()
	tf.tween_property(flash, "color:a", 0.0, 0.25)


func spark(pos: Vector2) -> void:
	_fx("faisca", pos, 0.8)


func aura(f: Fighter) -> void:
	_fx("aura", f.global_position + Vector2(0, -53), 1.05)


func _fx(nome: String, pos: Vector2, sc: float) -> void:
	var a := AnimatedSprite2D.new()
	a.sprite_frames = Sprites.fx_frames(nome)
	a.position = pos
	a.scale = Vector2(sc, sc)
	fx_layer.add_child(a)
	a.animation_finished.connect(a.queue_free)
	a.play("default")


func fireball(f: Fighter) -> void:
	var b := FireballScript.new()
	b.level = self
	b.owner_f = f
	b.dir = f.facing
	b.position = f.position + Vector2(f.facing * 66.0, 1.0)
	actors.add_child(b)


func onda(f: Fighter, dir: int) -> void:
	# tras-tras + soco: onda em meia-lua para tras, sem precisar virar
	var b := FireballScript.new()
	b.level = self
	b.owner_f = f
	b.dir = dir
	b.fx_name = "onda"
	b.speed = 640.0
	b.dmg_base = 14
	b.label = "ONDA!"
	b.cor = Color(1.0, 0.85, 0.3)
	b.tint = Color(1.8, 1.5, 0.6)
	b.fx_scale = 1.0
	b.position = f.position + Vector2(dir * 40.0, 1.0)
	actors.add_child(b)


func pedra(f: Fighter) -> void:
	# frente-frente + soco: pedra em arco
	var p := PedraScript.new()
	p.level = self
	p.owner_f = f
	p.dir = f.facing
	p.position = f.position + Vector2(f.facing * 50.0, 1.0)
	actors.add_child(p)


func shake(amount: float) -> void:
	shake_amt = maxf(shake_amt, amount)


# ------------------------------------------------------------------- HUD
func _bar(fill: String, pos: Vector2, w: float) -> TextureProgressBar:
	var b := TextureProgressBar.new()
	b.texture_under = load("res://assets/sprites/barra_fundo.png")
	b.texture_progress = load("res://assets/sprites/barra_" + fill + ".png")
	b.nine_patch_stretch = true
	b.position = pos
	b.size = Vector2(w, 36)
	return b


func _label(size: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 12)
	return l


func _build_hud() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 10
	add_child(hud)
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(root)
	hud_root = root
	flash = ColorRect.new()
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.color = Color(1, 1, 1, 0)
	root.add_child(flash)

	var name_l := _label(44)
	name_l.text = player.display_name
	name_l.position = Vector2(40, 20)
	root.add_child(name_l)
	hp_bar = _bar("verde", Vector2(40, 80), 520)
	hp_bar.max_value = player.max_hp
	pw_icon = TextureRect.new()
	en_bar_p = _bar("azul", Vector2(40, 124), 520)
	en_bar_p.size = Vector2(520, 24)
	en_bar_p.max_value = 100.0
	en_bar_p.step = 0.1
	en_bar_p.value = 100.0
	root.add_child(en_bar_p)
	pw_icon.position = Vector2(40, 162)
	pw_icon.size = Vector2(80, 80)
	pw_icon.visible = false
	root.add_child(pw_icon)
	pw_lbl = _label(48)
	pw_lbl.position = Vector2(128, 174)
	pw_lbl.visible = false
	root.add_child(pw_lbl)
	hp_bar.value = player.hp
	root.add_child(hp_bar)

	en_name = _label(40)
	root.add_child(en_name)
	_anchor(en_name, 1.0, Rect2(-560, 20, 520, 50))
	en_bar = _bar("vermelha", Vector2.ZERO, 520)
	root.add_child(en_bar)
	_anchor(en_bar, 1.0, Rect2(-560, 76, 520, 32))

	score_lbl = _label(48)
	score = Ctl.pontos_extra      # pontos que vieram da fase bonus
	Ctl.pontos_extra = 0
	_aplica_premios()
	score_lbl.text = "%06d" % score
	score_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(score_lbl)
	_anchor(score_lbl, 0.5, Rect2(-160, 20, 320, 60))

	msg = _label(96)
	msg.set_anchors_preset(Control.PRESET_FULL_RECT)
	msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	msg.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	root.add_child(msg)
	_ajusta_hud()
	get_viewport().size_changed.connect(_ajusta_hud)


func _ajusta_hud() -> void:
	# em pe a tela fica estreita: o HUD cresce para continuar legivel,
	# e os pontos e a barra do inimigo descem uma linha para nao ficar em cima de tudo
	var vs := get_viewport_rect().size
	var em_pe := vs.y > vs.x
	var u := 1.8 if em_pe else 1.0
	hud_root.position = Vector2.ZERO
	hud_root.scale = Vector2(u, u)
	hud_root.size = vs / u
	if em_pe:
		_anchor(score_lbl, 1.0, Rect2(-360, 20, 320, 60))
		_anchor(en_name, 1.0, Rect2(-560, 250, 520, 50))
		_anchor(en_bar, 1.0, Rect2(-560, 306, 520, 32))
	else:
		_anchor(score_lbl, 0.5, Rect2(-160, 20, 320, 60))
		_anchor(en_name, 1.0, Rect2(-560, 20, 520, 50))
		_anchor(en_bar, 1.0, Rect2(-560, 76, 520, 32))


func _anchor(c: Control, ax: float, r: Rect2) -> void:
	c.anchor_left = ax
	c.anchor_right = ax
	c.anchor_top = 0.0
	c.anchor_bottom = 0.0
	c.offset_left = r.position.x
	c.offset_top = r.position.y
	c.offset_right = r.position.x + r.size.x
	c.offset_bottom = r.position.y + r.size.y


func show_msg(t: String, secs: float) -> void:
	msg.text = t
	msg.visible = true
	msg_t = secs


func _end(t: String) -> void:
	finished = true
	show_msg(t, 9999.0)

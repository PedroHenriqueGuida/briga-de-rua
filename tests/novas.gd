extends Node
## testa: tras-tras + soco (onda para tras, sem virar) e frente-frente + soco (pedra)
var main: Node
var f := 0
var e1
var e2
var log := []
func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	var p = main.player
	Ctl.touch_dir = Vector2.ZERO
	main.scooter_t = 99.0
	if f == 5:
		for k in 2:
			var e = load("res://scripts/enemy.gd").new()
			e.level = main
			e.position = p.position + Vector2(-260 if k == 0 else 320, 0)
			main.enemies.append(e)
			main.actors.add_child(e)
			if k == 0: e1 = e
			else: e2 = e
	for e in [e1, e2]:
		if e and is_instance_valid(e): e.cooldown = 99.0; e.token_cd = 99.0
	if f > 100 and is_instance_valid(e2) and e2.state == Fighter.S.IDLE or (f > 100 and is_instance_valid(e2) and e2.state == Fighter.S.WALK): e2.position = main.player.position + Vector2(300, 0); e2.vel = Vector2.ZERO
	# olhando para a direita, inimigo atras (esquerda): tras, solta, tras, soco
	if f == 20: Ctl.touch_dir = Vector2(-1, 0)
	if f == 23: Ctl.touch_dir = Vector2.ZERO
	if f == 26: Ctl.touch_dir = Vector2(-1, 0)
	if f == 28: Ctl.tap("atk")
	if f == 31: log.append("depois da onda: olhando para %d, anim %s, energia %.0f" % [p.facing, p.sprite.animation, p.energia])
	if f == 90: log.append("inimigo de tras: hp %d estado %s" % [e1.hp, Fighter.S.keys()[e1.state]])
	# frente, solta, frente, soco: pedra no da direita
	if f == 120: Ctl.touch_dir = Vector2(1, 0)
	if f == 123: Ctl.touch_dir = Vector2.ZERO
	if f == 126: Ctl.touch_dir = Vector2(1, 0)
	if f == 128: Ctl.touch_dir = Vector2.ZERO; Ctl.tap("atk")
	if f == 131: log.append("pedra: anim %s energia %.0f" % [p.sprite.animation, p.energia])
	if f == 200: log.append("inimigo da frente: hp %d estado %s" % [e2.hp, Fighter.S.keys()[e2.state]])
	# andar normal e socar nao pode virar magia
	if f >= 230 and f < 260: Ctl.touch_dir = Vector2(1, 0)
	if f == 255: Ctl.tap("atk")
	if f == 258: log.append("andando + soco: anim %s" % p.sprite.animation)
	if f == 270: print("\n".join(log))

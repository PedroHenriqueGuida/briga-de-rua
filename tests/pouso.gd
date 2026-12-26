extends Node
## pula na direcao do inimigo e aperta soco pouco antes de pousar (varias alturas): o soco tem que sair no pouso
var main: Node
var f := 0
var e
var res := []
var testes := [2, 6, 12, -6, -10]     # N>0: N quadros antes de pousar; N<0: N quadros depois de pular (no alto: voadora)
var ti := 0
var fase := 0
var t0 := 0
var dur := 0
var ar := "-"
func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	var p = main.player
	Ctl.touch_dir = Vector2.ZERO
	main.scooter_t = 99.0; main.bebada_t = 99.0
	if f == 5:
		e = load("res://scripts/enemy.gd").new(); e.level = main
		main.enemies.append(e); main.actors.add_child(e)
	if is_instance_valid(e):
		e.cooldown = 99.0; e.token_cd = 99.0; e.hp = 999
		if e.state in [Fighter.S.IDLE, Fighter.S.WALK]:
			e.position = p.position + Vector2(150, 0); e.vel = Vector2.ZERO
	if ti >= testes.size():
		if f % 100 == 0: print("\n".join(res)); get_tree().quit()
		return
	match fase:
		0:
			if f > 20 and p.state == Fighter.S.IDLE:
				Ctl.tap("jump"); fase = 1; t0 = f
		1:
			Ctl.touch_dir = Vector2(0.3, 0)
			if p.state == Fighter.S.JUMP and String(p.sprite.animation) == "jumpkick": ar = "voadora"
			# o pulo dura ~0,49 s (29 quadros); aperta N quadros antes
			if (testes[ti] > 0 and f - t0 == 37 - testes[ti]) or (testes[ti] < 0 and f - t0 == -testes[ti]):
				Ctl.tap("atk")
			if (p.state != Fighter.S.JUMP or (testes[ti] < 0 and false)) and f - t0 > 3:
				dur = f - t0
				fase = 2; t0 = f
		2:
			if f - t0 == 1:
				res.append("teste %d -> no ar: %s / no chao: %s (pulo %d quadros)" % [testes[ti], ar, p.sprite.animation, dur])
			if false:
				res.append("teste %d -> %s (pulo durou %d quadros)" % [testes[ti], p.sprite.animation, dur])
			if f - t0 > 40:
				ti += 1; fase = 0; ar = "-"

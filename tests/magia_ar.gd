extends Node
## faz baixo, frente no ar e aperta soco em momentos diferentes (antes e depois de pousar)
var main: Node
var f := 0
var e
var res := []
# [quadro do baixo, quadro da frente, segura frente ate pousar?, soco: N>0 quadros depois de pousar, N<0 quadros antes]
var testes := [[6, 10, false, 3], [12, 16, false, 6], [18, 22, false, -3], [20, 24, true, 10], [8, 12, false, 30], [2, 4, false, 20]]
var ti := 0
var fase := 0
var t0 := 0
var pouso := 0
var viu := ""
func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	var p = main.player
	main.scooter_t = 99.0; main.bebada_t = 99.0
	Ctl.touch_dir = Vector2.ZERO
	if f == 5:
		e = load("res://scripts/enemy.gd").new(); e.level = main
		main.enemies.append(e); main.actors.add_child(e)
	if is_instance_valid(e):
		e.cooldown = 99.0; e.token_cd = 99.0; e.hp = 999
		e.position = p.position + Vector2(500, 0); e.vel = Vector2.ZERO
	p.energia = 100.0
	if ti >= testes.size():
		if f % 60 == 0: print("\n".join(res)); get_tree().quit()
		return
	var T = testes[ti]
	match fase:
		0:
			if f > 20 and p.state == Fighter.S.IDLE:
				Ctl.tap("jump"); fase = 1; t0 = f; pouso = 0; viu = "-"
		1:
			var k = f - t0
			if k >= T[0] and k < T[1]: Ctl.touch_dir = Vector2(0, 1)
			elif k >= T[1] and (k < T[1] + 3 or T[2]): Ctl.touch_dir = Vector2(1, 0)
			if T[3] < 0 and k == 37 + T[3]: Ctl.tap("atk")
			if p.state != Fighter.S.JUMP and k > 3:
				fase = 2; t0 = f
		2:
			var k2 = f - t0
			if T[2] and k2 < T[3]: Ctl.touch_dir = Vector2(1, 0)
			if T[3] > 0 and k2 == T[3]: Ctl.tap("atk")
			if String(p.sprite.animation) == "cast" or p.state == Fighter.S.CAST: viu = "MAGIA"
			elif viu == "-" and String(p.sprite.animation).begins_with("atk"): viu = "soco"
			if k2 > 60:
				res.append("baixo q%d frente q%d segura=%s soco %+d -> %s" % [T[0], T[1], T[2], T[3], viu])
				ti += 1; fase = 0

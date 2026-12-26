extends Node
## testa: pulo normal (altura), pulinho (frente-frente-segura no teclado e toque), e pedra (frente-frente + soco)
var main: Node
var f := 0
var res := []
var etapa := 0
var t0 := 0
var x0 := 0.0
var zmax := 0.0
var levou := 0
var hp0 := 0
func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	var p = main.player
	main.scooter_t = 99.0; main.bebada_t = 99.0
	p.energia = 100.0
	if f < 30: return
	var k := f - t0
	zmax = maxf(zmax, p.z)
	match etapa:
		0:
			Ctl.tap("jump"); etapa = 1; t0 = f; zmax = 0.0
		1:
			if k > 5 and p.state == Fighter.S.IDLE:
				res.append("pulo normal: altura %d px, %d quadros" % [zmax, k]); etapa = 2; t0 = f
		2:
			# teclado: frente, solta, frente e segura
			if k == 1: x0 = p.position.x; zmax = 0.0
			if k >= 1 and k < 4: Ctl.touch_dir = Vector2(1, 0)
			elif k >= 4 and k < 7: Ctl.touch_dir = Vector2.ZERO
			elif k >= 7: Ctl.touch_dir = Vector2(1, 0)
			if k > 12 and p.state != Fighter.S.JUMP and k < 60 and zmax > 0.0:
				res.append("pulinho (direcional): andou %d px, altura %d px, estado=%s" % [p.position.x - x0, zmax, p.hop])
				Ctl.touch_dir = Vector2.ZERO; etapa = 3; t0 = f
			if k >= 60:
				res.append("pulinho (direcional): NAO SAIU"); Ctl.touch_dir = Vector2.ZERO; etapa = 3; t0 = f
		3:
			# toque: dois toquinhos, segurando o segundo (simula o que o touch_controls faz)
			if k == 10:
				x0 = p.position.x; zmax = 0.0
				Ctl.dhold_on = true; Ctl.dhold_dir = 1; Ctl.dhold_t = Time.get_ticks_msec() / 1000.0
			if k > 12 and p.state == Fighter.S.IDLE and zmax > 0.0:
				res.append("pulinho (toque segurado): andou %d px" % [p.position.x - x0]); etapa = 4; t0 = f
			if k > 200:
				res.append("pulinho (toque): NAO SAIU"); etapa = 4; t0 = f
		4:
			# frente, solta, frente + soco rapido = pedra, nao pulinho
			if k >= 1 and k < 4: Ctl.touch_dir = Vector2(1, 0)
			elif k >= 4 and k < 7: Ctl.touch_dir = Vector2.ZERO
			elif k >= 7 and k < 30: Ctl.touch_dir = Vector2(1, 0)
			if k == 8: Ctl.tap("atk")
			if k == 12: res.append("frente-frente + soco: anim=%s hop=%s" % [p.sprite.animation, p.hop])
			if k > 40:
				Ctl.touch_dir = Vector2.ZERO
				print("\n".join(res)); get_tree().quit()

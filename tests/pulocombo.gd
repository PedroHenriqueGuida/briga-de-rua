extends Node
## no meio do combo (em cada golpe, no comeco da animacao) aperta PULO: tem que pular no proximo quadro
var main: Node
var f := 0
var res := []
var etapa := 0
var t0 := 0
var golpe := 0
var esperando := false
func _ready() -> void:
	Ctl.fase = 0
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	main.scooter_t = 99.0; main.bebada_t = 99.0
	var p = main.player
	Ctl.touch_dir = Vector2.ZERO
	if f < 30: return
	if golpe > 2:
		print("\n".join(res)); get_tree().quit(); return
	match etapa:
		0:
			if p.state == Fighter.S.IDLE and p.z <= 0.0:
				etapa = 1; t0 = f
		1:
			# soca (golpe+1) vezes seguidas e no ultimo aperta PULO logo no 2o quadro da animacao
			var k := f - t0
			if k % 9 == 0 and k / 9 <= golpe: Ctl.tap("atk")
			if k == golpe * 9 + 2:
				res.append("golpe %d (%s quadro %d): apertou PULO" % [golpe + 1, p.sprite.animation, p.sprite.frame])
				Ctl.tap("jump"); esperando = true; t0 = f; etapa = 2
		2:
			if p.state == Fighter.S.JUMP:
				res.append("  -> pulou %d quadro(s) depois" % [f - t0]); etapa = 3; t0 = f
			elif f - t0 > 40:
				res.append("  -> NAO PULOU"); etapa = 3; t0 = f
		3:
			if p.state == Fighter.S.IDLE and f - t0 > 20:
				golpe += 1; etapa = 0

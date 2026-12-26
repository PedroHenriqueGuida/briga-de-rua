extends Node
## frente, solta, frente e SEGURA, e aperta SOCO em tempos diferentes: tem que sair pedra
var main: Node
var f := 0
var casos := [3, 8, 14, 25, 40]   # quadros segurando antes do SOCO
var ci := 0
var res := []
var t0 := 0
var etapa := 0
var viu := ""
func _ready() -> void:
	Ctl.fase = 0
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	main.scooter_t = 99.0; main.bebada_t = 99.0
	var p = main.player
	p.energia = 100.0
	Ctl.touch_dir = Vector2.ZERO
	if f < 30: return
	if ci >= casos.size():
		print("\n".join(res)); get_tree().quit(); return
	var k := f - t0
	match etapa:
		0:
			if p.state == Fighter.S.IDLE and p.z <= 0.0 and p.facing == 1:
				etapa = 1; t0 = f; viu = "-"
			elif p.facing != 1:
				Ctl.touch_dir = Vector2(1, 0)
		1:
			if k < 3: Ctl.touch_dir = Vector2(1, 0)
			elif k < 6: Ctl.touch_dir = Vector2.ZERO
			else: Ctl.touch_dir = Vector2(1, 0)
			if k == 6 + casos[ci]:
				Ctl.tap("atk")
				print("caso ", casos[ci], " estado=", p.state, " z=", p.z, " taps=", p.taps.slice(-3), " agora=", p._now())
			if String(p.sprite.animation) == "stone": viu = "PEDRA"
			if k > 6 + casos[ci] + 40:
				res.append("segurou %d quadros (%.2f s) + SOCO -> %s" % [casos[ci], casos[ci] / 60.0, viu])
				ci += 1; etapa = 2; t0 = f
		2:
			if k > 30: etapa = 0

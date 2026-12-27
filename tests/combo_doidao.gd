extends Node
## comboio de 3 doidoes de trotinete vindo na faixa do jogador: pula no primeiro e conta o combo
var main: Node
var f := 0
var pulou := false
var melhor := 0
var score0 := 0
func _ready() -> void:
	Ctl.fase = 0
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	main.bebada_t = 99.0
	var p = main.player
	Ctl.touch_dir = Vector2.ZERO
	Ctl.t_jump = OS.get_environment("SEGURA") != "" and pulou and p.z > 0.0
	if f == 20:
		main.scooter_t = 999.0
		score0 = main.score
		for i in 3:
			var s = main.ScooterScript.new()
			s.level = main; s.dir = 1; s.atraso = i * 0.52
			s.position = Vector2(main.cam.position.x, p.position.y)
			main.scooters.append(s); main.actors.add_child(s)
	if f > 20 and not pulou:
		for s in main.scooters:
			if s.state == s.D.RIDE and p.position.x - s.position.x < 360.0 and p.position.x - s.position.x > 0.0:
				Ctl.tap("jump"); pulou = true
				break
	melhor = maxi(melhor, p.pisao_combo)
	if false:
		for s in main.scooters:
			if s.state == s.D.RIDE and absf(p.position.x - s.position.x) < 150.0:
				print("q", f, " dx=", int(s.position.x - p.position.x), " z=", int(p.z), " vz=", int(p.vz), " combo=", p.pisao_combo, " estado=", p.state)
	if f == 300:
		print("segurando PULO=", OS.get_environment("SEGURA") != "", " -> melhor combo x", melhor, " pontos ganhos=", main.score - score0, " hp=", p.hp)
		get_tree().quit()

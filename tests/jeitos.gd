extends Node
## forca cada jeito do doidao e tenta o combo (pulando no primeiro, seguindo a faixa do proximo no ar)
var main: Node
var f := 0
var jeito := ""
var pulou := false
var melhor := 0
var score0 := 0
func _ready() -> void:
	Ctl.fase = 0
	jeito = OS.get_environment("JEITO")
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	main.bebada_t = 99.0
	var p = main.player
	Ctl.touch_dir = Vector2.ZERO
	Ctl.t_jump = OS.get_environment("SEGURA") != "" and pulou and p.z > 0.0
	if f == 20:
		main.wave_i = 1
		main.scooter_t = 0.0
		seed(int(OS.get_environment("SEMENTE")))
		# forca o jeito: troca o sorteio pela lista so com ele
		main.jeito_forcado = jeito
		score0 = main.score
	if f == 21:
		main.scooter_t = 999.0
	if f == 19:
		pass
	# segue a faixa do proximo doidao andando
	var alvo = null
	for s in main.scooters:
		if s.state == s.D.RIDE and (alvo == null or absf(s.position.x - p.position.x) < absf(alvo.position.x - p.position.x)):
			alvo = s
	if alvo and pulou and p.z > 0.0:
		Ctl.touch_dir = Vector2(0, clampf((alvo.position.y - p.position.y) / 25.0, -1.0, 1.0))
	if f > 21 and not pulou and alvo and absf(p.position.x - alvo.position.x) < 360.0 and absf(p.position.y - alvo.position.y) < 30.0:
		Ctl.tap("jump"); pulou = true
	melhor = maxi(melhor, p.pisao_combo)
	if f == 360:
		var ds := []
		for s in main.scooters: ds.append("%d/%d" % [s.dir, int(s.position.y)])
		print(jeito, " segurando=", OS.get_environment("SEGURA") != "", " -> doidoes=", main.scooters.size(), " combo x", melhor, " pontos=", main.score - score0, " hp=", p.hp)
		get_tree().quit()

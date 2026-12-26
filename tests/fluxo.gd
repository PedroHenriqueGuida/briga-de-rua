extends Node
## Lisboa: pula as ondas e chega no fim -> mensagem de proxima fase -> SOCO -> Porto; no Porto a chuva comeca na 2a onda
var main: Node
var f := 0
var etapa := 0
func _ready() -> void:
	Ctl.fase = 0
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	if not is_instance_valid(main): return
	if etapa == 0 and f == 10:
		main.wave_i = main.waves.size(); main.lock_r = main.level_end
		main.player.position.x = main.level_end - 400; main.cam.position.x = main.level_end - 600
	if etapa == 0 and main.finished:
		print("fim de Lisboa: ", main.msg.text.replace("\n", " | "), " proxima=", main.proxima)
		etapa = 1
		Ctl.fase += 1
		main.queue_free()
		main = load("res://scenes/main.tscn").instantiate()
		add_child(main)
		f = 0
	if etapa == 1 and f == 10:
		print("fase agora: ", main.F["nome"], " chuva na onda ", main.F["chuva_na_onda"])
		main.wave_i = 1; main.player.position.x = 1950
	if etapa == 1 and f == 60:
		print("chovendo? alvo=", main.chuva.alvo, " forca=%.2f" % main.chuva.forca)

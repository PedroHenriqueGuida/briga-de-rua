extends Node
## fila de doidoes: pula no primeiro segurando PULO, vai de faixa em faixa atras deles e conta o combo
var b: Node
var f := 0
var res := []
var etapa := 0
var t0 := 0
func _ready() -> void:
	Ctl.fase = 1
	Ctl.premios.clear()
	b = load("res://scenes/bonus.tscn").instantiate()
	add_child(b)
func _physics_process(_d: float) -> void:
	f += 1
	if not b.comecou: return
	Ctl.touch_dir = Vector2.ZERO
	match etapa:
		0:
			for o in b.vivos: b._some(o)
			b.vivos.clear(); b.objs.clear(); b.prox_obj = 0
			for i in 5:
				b._obj(b.pu + 1200.0 + i * clampf((lerpf(b.VEL_INICIO, b.VEL_FIM, clampf(b.pu / b.FIM, 0.0, 1.0)) - 330.0) * 0.74, 240.0, 560.0), 0.0, "inimigo", {"fila": 1.0})
			b.pv = 0.0; b.combo = 0; b.melhor_combo = 0
			if OS.get_environment("RAPIDO") != "":
				for o in b.vivos: b._some(o)
				b.pu = 30000.0; b.vel = lerpf(b.VEL_INICIO, b.VEL_FIM, 30000.0 / b.FIM); b.vivos.clear(); b.objs.clear(); b.prox_obj = 0
			if OS.get_environment("RAPIDO") != "":
				for i in 5: b._obj(b.pu + 1200.0 + i * clampf((lerpf(b.VEL_INICIO, b.VEL_FIM, clampf(b.pu / b.FIM, 0.0, 1.0)) - 330.0) * 0.74, 240.0, 560.0), 0.0, "inimigo", {"fila": 1.0})
			etapa = 1; t0 = f
		1:
			Ctl.t_jump = OS.get_environment("SEGURA") != ""
			# segue a faixa do proximo doidao vivo e pula quando chega perto (se estiver no chao)
			var alvo = null
			for o in b.vivos:
				if o["tipo"] == "inimigo" and o["vivo"] and o["u"] > b.pu - 20.0:
					if alvo == null or o["u"] < alvo["u"]: alvo = o
			if alvo:
				Ctl.touch_dir = Vector2(0, clampf((alvo["v"] - b.pv) / 30.0, -1.0, 1.0))
				var fecha: float = b.vel - 330.0
				if b.z <= 0.0 and alvo["u"] - b.pu < fecha * 0.5 + 40.0 and alvo["u"] - b.pu > fecha * 0.3:
					Ctl.tap("jump")
			if f - t0 == 60 or f - t0 == 200: print("dbg vivos=", b.vivos.size(), " pu=", int(b.pu), " vel=", int(b.vel), " alvo du=", (int(alvo["u"] - b.pu) if alvo else -1), " z=", int(b.z), " term=", b.terminou)
			if f - t0 > 700:
				print("segurando PULO=", OS.get_environment("SEGURA") != "", " -> melhor combo x", b.melhor_combo, " premios=", Ctl.premios, " pisadas=", b.pisoes, " batidas=", b.batidas)
				get_tree().quit()

extends Node
## pisa no doidao e logo depois tem uma barreira na mesma faixa: tem que passar sem bater
var b: Node
var f := 0
var casos := [350.0, 500.0, 650.0, 800.0]
var ci := 0
var res := []
var t0 := 0
var estado := 0
func _ready() -> void:
	Ctl.fase = 1
	b = load("res://scenes/bonus.tscn").instantiate()
	add_child(b)
func _monta() -> void:
	for o in b.vivos: b._some(o)
	b.vivos.clear()
	b.objs.clear()
	b.prox_obj = 0
	b._obj(b.pu + 900.0, 0.0, "inimigo")
	b.objs[-1]["barreira_dist"] = casos[ci]
	b.pv = 0.0
	b.batidas = 0
	b.pisoes = 0
func _physics_process(_d: float) -> void:
	f += 1
	if not b.comecou: return
	Ctl.touch_dir = Vector2.ZERO
	Ctl.t_jump = (estado == 1 and b.z > 0.0) or (estado == 2 and f - t0 < 60)
	match estado:
		0:
			_monta(); estado = 1; t0 = f
		1:
			# barreira fica logo depois de onde o doidao estiver na hora da pisada
			for o in b.vivos:
				if o["tipo"] == "inimigo" and o["vivo"]:
					var du: float = o["u"] - b.pu
					if du > 120.0 and du < 210.0 and b.z <= 0.0:
						Ctl.tap("jump")
			if b.pisoes > 0 and estado == 1:
				var e = null
				for o in b.vivos:
					if o["tipo"] == "inimigo": e = o
				b._obj(e["u"] + casos[ci], 0.0, "carro")
				var o2 = b.objs[-1]
				b._cria_no(o2); b.vivos.append(o2); b.prox_obj = b.objs.size()
				estado = 2; t0 = f
			if f - t0 > 400:
				res.append("dist %d: nao pisou" % casos[ci]); estado = 3
		2:
			# aperta PULO quando a barreira chega perto (no ar usa o pulo extra, no chao pula normal)
			for o in b.vivos:
				if false and o["tipo"] == "barreira" and o["u"] - b.pu > 90.0 and o["u"] - b.pu < 200.0 and not has_meta("p%d" % ci):
					set_meta("p%d" % ci, true)
					res.append("  apertou PULO com z=%d, pulo extra=%s" % [b.z, b.pulo_extra])
					Ctl.tap("jump")
			if f - t0 > 160:
				res.append("carro %d depois do doidao: %s" % [casos[ci], "BATEU" if b.batidas > 0 else "passou"])
				estado = 3
		3:
			ci += 1
			if ci >= casos.size():
				print("\n".join(res)); get_tree().quit(); return
			estado = 0

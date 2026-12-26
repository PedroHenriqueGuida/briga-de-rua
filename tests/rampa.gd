extends Node
## pega a rampa em velocidades e posicoes diferentes: tem que pegar as 9 moedas do arco
var b: Node
var f := 0
var casos := [[400.0, 0.0], [700.0, 30.0], [1000.0, -40.0], [1300.0, 0.0], [850.0, 50.0]]
var ci := 0
var res := []
var estado := 0
var m0 := 0
var t0 := 0
func _ready() -> void:
	Ctl.fase = 1
	b = load("res://scenes/bonus.tscn").instantiate()
	add_child(b)
func _physics_process(_d: float) -> void:
	f += 1
	if not b.comecou: return
	Ctl.touch_dir = Vector2.ZERO
	match estado:
		0:
			for o in b.vivos: b._some(o)
			b.vivos.clear(); b.objs.clear(); b.prox_obj = 0
			var u: float = b.pu + 700.0
			var vel_aqui := 900.0
			b._obj(u, 0.0, "rampa", {"id": u})
			for i in 9:
				var t := (i + 1) * 0.11
				b._obj(u + 70.0 + vel_aqui * t, 0.0, "moeda", {"z": 48.0 + b.PULO_RAMPA * t - 0.5 * b.GRAV * t * t, "rampa": u, "t": t})
			b.pv = casos[ci][1]
			m0 = b.moedas
			estado = 1; t0 = f
		1:
			b.vel = casos[ci][0]      # forca a velocidade do caso
			if f - t0 > 200:
				res.append("vel %d, fora do meio %d: pegou %d/9 moedas" % [casos[ci][0], casos[ci][1], b.moedas - m0])
				ci += 1; estado = 0
				if ci >= casos.size():
					print("\n".join(res)); get_tree().quit()

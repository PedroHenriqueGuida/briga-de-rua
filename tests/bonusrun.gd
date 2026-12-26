extends Node
## corre o bonus inteiro com um piloto automatico simples e confere pisao, batida, rampa, fim e troca de fase
var b: Node
var f := 0
var visto := {}
var cena0
func _ready() -> void:
	Ctl.fase = 1
	Ctl.pontos_extra = 0
	b = load("res://scenes/bonus.tscn").instantiate()
	get_tree().root.add_child.call_deferred(b)
	(func(): get_tree().current_scene = b; cena0 = b).call_deferred()
func _physics_process(_d: float) -> void:
	f += 1
	var m = get_tree().current_scene
	if m == null or m == self: return
	if m != cena0:
		if "F" in m and m.F != null:
			print("depois do SOCO: fase=", Ctl.fase, " cena=", m.F["nome"], " pontos levados=", m.score)
			get_tree().quit()
		return
	if b.terminou:
		if not visto.has("fim"):
			visto["fim"] = f
			print("FIM no quadro ", f, " (", snapped(f / 60.0, 0.1), " s): ", b.msg.text.replace("\n", " | "))
		if f == visto["fim"] + 40: Ctl.tap("atk")
		return
	# piloto: escolhe a faixa sem carro/barreira/cone logo a frente; pula inimigos e barreiras
	var melhor := 0.0
	var perigo := {-126.0: 0, 0.0: 0, 126.0: 0}
	var pular := false
	for o in b.vivos:
		var du: float = o["u"] - b.pu
		if not o["vivo"] or du < -60.0 or du > 900.0: continue
		var fx: float = [-126.0, 0.0, 126.0][clampi(int(round(o["v"] / 126.0)) + 1, 0, 2)]
		if o["tipo"] in ["carro", "cone"]:
			perigo[fx] += 1
		if o["tipo"] in ["barreira", "inimigo"] and absf(o["v"] - b.pv) < 70.0 and du > 70.0 and du < 190.0:
			pular = true
	var faixa := 0.0
	var menor := 99
	for k in [0.0, -126.0, 126.0]:
		if perigo[k] < menor:
			menor = perigo[k]; faixa = k
	Ctl.touch_dir = Vector2(0, clampf((faixa - b.pv) / 40.0, -1.0, 1.0))
	if pular and b.z <= 0.0: Ctl.tap("jump")
	for k in ["pisoes", "batidas", "moedas"]:
		if b.get(k) > 0 and not visto.has(k):
			visto[k] = true
			print("primeiro(a) ", k, " no quadro ", f)
	if b.vz > 1200.0 and not visto.has("rampa"):
		visto["rampa"] = true; print("rampa lançou no quadro ", f)
	if f > 6000: print("nao terminou pu=", b.pu); get_tree().quit()

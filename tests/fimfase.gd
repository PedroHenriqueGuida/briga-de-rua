extends Node
## joga Lisboa inteira de verdade (inimigos morrem rapido), aperta SOCO no fim e ve em que fase caiu
var f := 0
var fim_f := -1
var cena0: Node
func _ready() -> void:
	Ctl.fase = 0
	var m = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	(func(): get_tree().current_scene = m).call_deferred()
func _physics_process(_d: float) -> void:
	f += 1
	var m = get_tree().current_scene
	if m == null or not ("F" in m) or m.F == null: return
	if cena0 == null: cena0 = m
	if m != cena0:
		print("depois do SOCO: fase=", Ctl.fase, " cena=", m.F["nome"], " quadro ", f)
		Ctl.t_atk = false
		get_tree().quit(); return
	var p = m.player
	if p == null: return
	p.hp = p.max_hp if "max_hp" in p else 100
	for e in m.enemies.duplicate():
		if is_instance_valid(e): m.fighter_died(e)
	Ctl.touch_dir = Vector2(1, 0)
	if fim_f > 0 and f == fim_f + 30:
		Ctl.t_atk = true          # dedo no SOCO
	if fim_f > 0 and f == fim_f + 36:
		Ctl.t_atk = false
	if m.finished and fim_f < 0:
		fim_f = f
		print("terminou Lisboa no quadro ", f, " msg=", m.msg.text.replace("\n", " | "), " proxima=", m.proxima)
	if fim_f > 0 and f > fim_f + 28 and f < fim_f + 45: print("q", f, " fase=", Ctl.fase, " atk_just=", Ctl.atk_just, " finished=", m.finished, " cena=", m.F["nome"])
	if fim_f > 0 and f > fim_f + 300: get_tree().quit()
	if f % 1500 == 0: print("q", f, " x=", int(p.position.x), " onda ", m.wave_i, " fin=", m.finished)
	if f > 30000: print("nao terminou; x=", p.position.x, " onda ", m.wave_i); get_tree().quit()

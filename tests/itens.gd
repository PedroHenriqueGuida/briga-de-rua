extends Node
var main: Node
var f := 0
var b
var e
func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	var p = main.player
	Ctl.touch_dir = Vector2.ZERO
	main.bebada_t = 99.0
	if f == 3:
		p.position = Vector2(560, 845)
		main.lock_r = 3000.0
	if f > 3 and f < 60: Ctl.touch_dir = Vector2(1, 0)
	if f >= 60 and f < 120 and f % 10 == 0: Ctl.tap("atk")
	if f == 125:
		print("caixotes restantes=", main.breakables.size(), " player=", p.position)
		for c in main.actors.get_children():
			if c.get_script() == load("res://scripts/item.gd"): print("item ", c.kind, " em ", c.position, " z=", c.z)
	if f > 125 and f < 200: Ctl.touch_dir = Vector2(1, 0.3)
	if f == 200: print("forca=", p.pw_forca, " vel=", p.pw_vel, " inv=", p.pw_inv, " hp=", p.hp, " score=", main.score)
	if f == 210:
		b = load("res://scripts/bebada.gd").new()
		b.level = main
		b.dir = -1
		b.position = p.position + Vector2(300, 0)
		main.bebadas.append(b)
		main.actors.add_child(b)
		e = load("res://scripts/enemy.gd").new()
		e.level = main
		e.position = p.position + Vector2(60, 0)
		main.enemies.append(e)
		main.actors.add_child(e)
	if f == 215:
		e.set_state(Fighter.S.THROWN); e.thrower = p; e.z = 40.0; e.vz = 520.0; e.vel = Vector2(400, 0)
	if f > 215 and f < 340 and f % 10 == 0 and is_instance_valid(b):
		print(f, " bebada=", ["WALK","DRINK","FALL","DOWN","GETUP"][b.state], " z=%.0f balao=%s" % [b.z, b.bubble.visible])

extends Node
var main: Node
var f := 0
var mode := 0
func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	var p = main.player
	Ctl.touch_dir = Vector2.ZERO
	main.bebada_t = 99.0
	if f == 3:
		main.scooter_t = 0.0
	var s = main.scooters[0] if not main.scooters.is_empty() else null
	# teste 1 (f<200): fica parado e leva o atropelo. teste 2: pula e chuta
	if f == 200:
		main.scooter_t = 0.0
		p.hp = 120
	if s and f > 200 and s.state == 1:
		var dx: float = (s.position.x - p.position.x) * s.dir
		p.facing = -s.dir
		if dx < -330 and dx > -345 and p.state != Fighter.S.JUMP: Ctl.tap("jump")
		if p.state == Fighter.S.JUMP and not p.air_attack: Ctl.tap("atk")
	if f % 10 == 0 and s:
		print(f, " scooter=", ["WARN","RIDE","FLY","DOWN","GONE"][s.state], " dx=%.0f" % (s.position.x - p.position.x), " player=", Fighter.S.keys()[p.state], " hp=", p.hp, " score=", main.score)

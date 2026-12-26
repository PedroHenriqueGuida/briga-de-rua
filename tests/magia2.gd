extends Node
## combo completo (3 golpes, o 3o derruba) + meia-lua + soco: a magia tem que acertar o inimigo caindo
var main: Node
var f := 0
var e
var log := []
func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	var p = main.player
	Ctl.touch_dir = Vector2.ZERO
	if f == 5:
		e = load("res://scripts/enemy.gd").new()
		e.level = main
		e.position = p.position + Vector2(80, 0)
		main.enemies.append(e)
		main.actors.add_child(e)
	if e and is_instance_valid(e): e.cooldown = 99.0
	if f in [10, 16, 24]: Ctl.tap("atk")
	if f == 30: Ctl.touch_dir = Vector2(0, 1)
	if f == 31: Ctl.touch_dir = Vector2(1, 0)
	if f == 32: Ctl.touch_dir = Vector2(1, 0); Ctl.tap("atk")
	if is_instance_valid(e):
		var s: String = "P:" + String(p.sprite.animation) + " E:" + Fighter.S.keys()[e.state] + " hp=" + str(e.hp)
		if log.is_empty() or log[-1] != s: log.append(s)
	if f == 120: print("\n".join(log))

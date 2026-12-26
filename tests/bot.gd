extends Node
## Robo de teste: anda, bate, agarra, arremessa, faz meia-lua e especial.
var main: Node
var t := 0.0
var f := 0
func _ready() -> void:
	Ctl.personagem = "hundalto"
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(delta: float) -> void:
	t += delta
	f += 1
	var p = main.player
	Ctl.t_atk = false
	Ctl.t_jump = false
	Ctl.t_spec = false
	var en: Array = main.enemies
	if en.is_empty():
		Ctl.touch_dir = Vector2(1, 0)
	else:
		var e = en[0]
		var to: Vector2 = e.position - p.position
		var dy := clampf(to.y / 40.0, -1, 1)
		if absf(to.y) > 8:
			Ctl.touch_dir = Vector2(0, dy)
		else:
			Ctl.touch_dir = Vector2(signf(to.x), 0)
		var m := f % 240
		if m < 60 and absf(to.x) < 90 and absf(to.y) < 15 and f % 6 == 0:
			Ctl.tap("atk")
		elif m >= 60 and m < 70:
			Ctl.touch_dir = Vector2(0, 1)
		elif m >= 70 and m < 76:
			Ctl.touch_dir = Vector2(p.facing, 1).normalized()
		elif m >= 76 and m < 82:
			Ctl.touch_dir = Vector2(p.facing, 0)
		elif m == 82:
			Ctl.tap("atk")
		elif m == 150 and p.state == Fighter.S.GRAB:
			Ctl.tap("jump")
		elif m == 200:
			Ctl.tap("spec")
		elif m == 220:
			Ctl.tap("jump")
	if p.state == Fighter.S.GRAB and f % 20 == 0:
		Ctl.tap("atk")
	if f % 60 == 0:
		print("t=%.1f px=%.0f py=%.0f st=%s hp=%d wave=%d en=%d score=%d cam=%.0f" % [t, p.position.x, p.position.y, Fighter.S.keys()[p.state], p.hp, main.wave_i, en.size(), main.score, main.cam.position.x])
	_log_states()
var seen := {}
func _log_states() -> void:
	var s: String = Fighter.S.keys()[main.player.state]
	if not seen.has(s):
		seen[s] = true
		print("  player state:", s)
	for e in main.enemies:
		var k: String = "E_" + Fighter.S.keys()[e.state]
		if not seen.has(k):
			seen[k] = true
			print("  enemy state:", k)

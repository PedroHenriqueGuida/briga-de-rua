extends Node
## 5 capangas, jogador parado: conta quantos ficam perto do jogador.
var main: Node
var f := 0
var maxnear := 0
var hits := 0
func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	var p = main.player
	Ctl.touch_dir = Vector2.ZERO
	p.hp = 999
	if f == 5:
		for i in 5:
			var e = load("res://scripts/enemy.gd").new()
			e.level = main
			e.position = p.position + Vector2(300 + i * 60 if i % 2 == 0 else -150 - i * 30, (i - 2) * 40)
			main.enemies.append(e)
			main.actors.add_child(e)
	if f > 120:
		var near := 0
		for e in main.enemies:
			if absf(e.position.x - p.position.x) < 130 and absf(e.position.y - p.position.y) < 40:
				near += 1
		maxnear = maxi(maxnear, near)
	if f % 120 == 0 and f > 0:
		var roles := []
		for e in main.enemies:
			roles.append("%s(%d,%d)" % ["E" if e.role == e.ENGAGE else "w", int(e.position.x - p.position.x), int(e.position.y - p.position.y)])
		print(f, " ", roles, " hp=", p.hp)
	if f == 1200:
		print("max perto ao mesmo tempo: ", maxnear)

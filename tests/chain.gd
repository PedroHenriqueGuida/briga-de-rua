extends Node
## Teste apertando rapido (botao a cada 4 quadros), com socos antes do pulo.
var main: Node
var f := 0
var e
var seen := []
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
		e.position = p.position + Vector2(260, 0)
		main.enemies.append(e)
		main.actors.add_child(e)
	if e and is_instance_valid(e): e.cooldown = 99.0
	if f in [8, 12]: Ctl.tap("atk")          # socos no vazio antes do pulo
	if f == 30: Ctl.tap("jump")
	if f > 30 and f < 50: Ctl.touch_dir = Vector2(1, 0)
	if f >= 34 and f < 170 and f % 2 == 0: Ctl.tap("atk")   # apertando rapido
	var a: String = p.sprite.animation
	if p.state == Fighter.S.ATTACK and (seen.is_empty() or seen[-1] != a + str(p.combo)):
		seen.append(a + str(p.combo))
	if is_instance_valid(e) and e.launched and not seen.has("LANCOU"): seen.append("LANCOU")
	if f == 200:
		print("sequencia: ", seen, " chain=", p.chain_mode, " inimigo z max visto")

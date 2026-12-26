extends Node
## mede o giro andando para cima/baixo e quanto tempo leva para voltar ao normal
var main: Node
var f := 0
var parou := -1
func _ready() -> void:
	Ctl.fase = 0
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	main.scooter_t = 99.0; main.bebada_t = 99.0
	var p = main.player
	Ctl.touch_dir = Vector2.ZERO
	if f > 30 and f < 60: Ctl.touch_dir = Vector2(0, -1)
	if f == 59: print("subindo: giro=", snapped(p.giro, 0.01), " (facing ", p.facing, ")")
	if f > 90 and f < 120: Ctl.touch_dir = Vector2(0, 1)
	if f == 119: print("descendo: giro=", snapped(p.giro, 0.01))
	if f == 120: parou = f
	if parou > 0 and absf(p.giro) < 0.01:
		print("voltou ao normal em ", f - parou, " quadros"); parou = -1
	if f > 200: get_tree().quit()

extends Node
var main: Node
var f := 0
func _ready() -> void:
	Ctl.fase = 2
	Ctl.premios = ["forca", "inv"]
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _physics_process(_d: float) -> void:
	f += 1
	if f == 110:
		print("forca=", snapped(main.player.pw_forca, 0.1), " inv=", snapped(main.player.pw_inv, 0.1), " msg=", main.msg.text.replace("\n", " | "), " premios restantes=", Ctl.premios)
		get_tree().quit()

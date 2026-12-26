extends Node
## aperta J (teclado de verdade) uma vez e conta quantos socos saem, em quadros rapidos e lentos
var main: Node
var f := 0
var golpes := 0
var anim_ant := ""
func _ready() -> void:
	Ctl.fase = 0
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
func _key(code: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code; e.physical_keycode = code; e.pressed = down
	Input.parse_input_event(e)
func _process(_d: float) -> void:
	f += 1
	main.scooter_t = 99.0; main.bebada_t = 99.0
	var p = main.player
	if f == 40: _key(KEY_J, true)
	if f == 40 + int(OS.get_environment("HOLD")): _key(KEY_J, false)
	var a := String(p.sprite.animation)
	if a.begins_with("atk") and a != anim_ant: golpes += 1
	anim_ant = a
	if f == 40 + int(3.0 * Engine.get_frames_per_second() + 30):
		pass
	if f == 40 + 3 * int(OS.get_environment("FPS")):
		print("fps fixo ", OS.get_environment("FPS"), ": golpes depois de 1 aperto = ", golpes, " estado=", p.state, " anim=", a)
		get_tree().quit()

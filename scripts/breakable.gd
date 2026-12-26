extends Node2D
## Caixote ou contentor do lixo: 2 pancadas e quebra, soltando um item.
## Tem os mesmos campos que os golpes procuram num alvo (state, z, take_hit...).

var kind := "caixote"
var level: Node
var hp := 2
var state := 0          # Fighter.S.IDLE
var z := 0.0
var team := "obj"
var shake_t := 0.0
var sprite: Sprite2D


func _ready() -> void:
	var sh := Sprite2D.new()
	sh.texture = load("res://assets/sprites/sombra.png")
	sh.scale = Vector2(1.0, 0.9)
	add_child(sh)
	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/sprites/" + kind + ".png")
	sprite.centered = false
	sprite.offset = Vector2(-sprite.texture.get_width() / 2.0, -sprite.texture.get_height() + 6.0)
	add_child(sprite)
	Volume.aplicar(sprite, 26.0, 9)


func is_invulnerable() -> bool:
	return false


func take_hit(from, _dmg: int, _knock: bool, _stun := 0.3, _launch := false) -> void:
	hp -= 1
	from.hitstop = 0.05
	level.spark(global_position + Vector2(0, -50))
	if hp > 0:
		shake_t = 0.25
		return
	level.break_object(self)


func _physics_process(delta: float) -> void:
	if shake_t > 0.0:
		shake_t -= delta
		sprite.position.x = sin(shake_t * 90.0) * 6.0 * (shake_t / 0.25)
	else:
		sprite.position.x = 0.0

extends Node2D
## Pedra (frente-frente + soco): vai em arco, girando. Acerta quem estiver no caminho
## na altura do corpo; se cair no chao sem acertar, se quebra.

const GRAV := 1500.0

var dir := 1
var owner_f: Fighter
var level: Node
var z := 150.0
var vz := 330.0
var vx := 720.0
var prev_x := 0.0
var sprite: AnimatedSprite2D
var shadow: Sprite2D


func _ready() -> void:
	prev_x = owner_f.position.x
	z = 150.0 * owner_f.sprite.scale.y
	shadow = Sprite2D.new()
	shadow.texture = load("res://assets/sprites/sombra.png")
	shadow.scale = Vector2(0.35, 0.35)
	add_child(shadow)
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = Sprites.fx_frames("pedra")
	sprite.flip_h = dir < 0
	sprite.scale = Vector2(0.9, 0.9)
	add_child(sprite)
	sprite.play("default")
	Volume.aplicar(sprite, 12.0, 4, dir)


func _physics_process(delta: float) -> void:
	position.x += vx * dir * delta
	vz -= GRAV * delta
	z += vz * delta
	sprite.position.y = -z
	for t in level.targets_for(owner_f):
		if t.state == Fighter.S.GRABBED or t.is_invulnerable():
			continue
		var x0 := minf(prev_x, position.x) - 35.0
		var x1 := maxf(prev_x, position.x) + 35.0
		# acerta na altura do corpo (do pe ate a cabeca)
		if t.position.x >= x0 and t.position.x <= x1 and absf(t.position.y - position.y) < 32.0 \
				and z >= t.z - 10.0 and z <= t.z + 240.0:
			t.take_hit(owner_f, int(12 * owner_f.dmg_mult()), true)
			level.popup("PEDRADA!", global_position + Vector2(0, -z - 60.0), Color(0.85, 0.85, 0.8))
			level.shake(6.0)
			queue_free()
			return
	prev_x = position.x
	if z <= 0.0:
		level._fx("lascas", global_position + Vector2(0, -20), 0.45)
		queue_free()

extends Node2D
## Figurante: atravessa a rua cambaleando com uma garrafa, solta "hic!" e para para beber.
## Nao entra na briga, mas se um inimigo arremessado bater nela: grita, cai, levanta e volta a beber.

enum B { WALK, DRINK, FALL, DOWN, GETUP }

const GRAV := 1900.0

var nome := "bebada1"
var level: Node
var dir := 1
var speed := 60.0
var state: B = B.WALK
var state_t := 0.0
var z := 0.0
var vz := 0.0
var vx := 0.0
var clock := 0.0
var next_drink := 4.0
var next_hic := 2.0
var bubble_t := 0.0
var base_y := 0.0
var sprite: AnimatedSprite2D
var shadow: Sprite2D
var bubble: Sprite2D
var tex_hic: Texture2D
var tex_grito: Texture2D


func _ready() -> void:
	shadow = Sprite2D.new()
	shadow.texture = load("res://assets/sprites/sombra.png")
	shadow.scale = Vector2(0.9, 0.9)
	add_child(shadow)
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = Sprites.frames_for(nome)
	sprite.centered = false
	sprite.offset = -Sprites.foot()
	sprite.scale = Vector2.ONE * Fighter.SPRITE_SCALE * 0.95
	sprite.material = Volume.material_personagem()
	add_child(sprite)
	sprite.animation_finished.connect(_on_anim_finished)
	tex_hic = load("res://assets/sprites/hic.png")
	tex_grito = load("res://assets/sprites/grito.png")
	bubble = Sprite2D.new()
	bubble.visible = false
	bubble.z_index = 6
	add_child(bubble)
	base_y = position.y
	speed = randf_range(50.0, 75.0)
	next_drink = randf_range(3.0, 6.0)
	clock = randf() * 10.0
	_go(B.WALK)


func _go(s: B) -> void:
	state = s
	state_t = 0.0
	match s:
		B.WALK: sprite.play("walk")
		B.DRINK: sprite.play("drink")
		B.FALL: sprite.play("fall")
		B.DOWN: sprite.play("down")
		B.GETUP: sprite.play("getup")


func _say(tex: Texture2D, secs: float) -> void:
	bubble.texture = tex
	bubble.visible = true
	bubble_t = secs


func _physics_process(delta: float) -> void:
	clock += delta
	state_t += delta
	match state:
		B.WALK:
			# cambaleando: vai para frente e a profundidade ondula
			position.x += dir * speed * delta * (0.6 + 0.4 * absf(sin(clock * 2.2)))
			position.y = clampf(base_y + sin(clock * 1.3) * 22.0, level.walk_top(position.x), level.walk_bottom(position.x))
			next_drink -= delta
			if next_drink <= 0.0:
				_go(B.DRINK)
		B.DRINK:
			if state_t > 2.2:
				next_drink = randf_range(4.0, 8.0)
				_go(B.WALK)
		B.FALL:
			vz -= GRAV * delta
			z += vz * delta
			position.x += vx * delta
			if z <= 0.0:
				z = 0.0
				_go(B.DOWN)
		B.DOWN:
			if state_t > 1.0:
				_go(B.GETUP)
		B.GETUP:
			if state_t > 0.45:
				_go(B.DRINK)       # levanta e volta a beber

	if state == B.WALK or state == B.DRINK:
		_check_thrown()
		next_hic -= delta
		if next_hic <= 0.0:
			next_hic = randf_range(3.0, 6.0)
			_say(tex_hic, 0.9)

	if bubble_t > 0.0:
		bubble_t -= delta
		bubble.position = Vector2(dir * 30.0, -z - 235.0)
		if bubble_t <= 0.0:
			bubble.visible = false
	sprite.position.y = -z
	sprite.flip_h = dir < 0
	sprite.material.set_shader_parameter("espelho", -1.0 if dir < 0 else 1.0)
	shadow.scale = Vector2(0.9, 0.9) * clampf(1.0 - z / 300.0, 0.4, 1.0)
	# saiu da tela para o lado em que andava: some
	if level.is_far_offscreen(position.x, dir):
		level.bebadas.erase(self)
		queue_free()


func _check_thrown() -> void:
	for e in level.enemies:
		if e.state == Fighter.S.THROWN and absf(e.position.x - position.x) < 70.0 \
				and absf(e.position.y - position.y) < 36.0 and e.z < 120.0:
			var from_dir := signf(e.vel.x) if e.vel.x != 0.0 else 1.0
			_knocked(from_dir)
			return


func _knocked(push: float) -> void:
	_say(tex_grito, 1.1)
	level.spark(global_position + Vector2(0, -120))
	level.shake(4.0)
	dir = -int(push)              # vira para quem veio
	z = 1.0
	vz = 380.0
	vx = push * 160.0
	_go(B.FALL)


func _on_anim_finished() -> void:
	pass

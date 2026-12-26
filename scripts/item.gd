extends Node2D
## Item no chao: comida (vida), dinheiro (pontos) ou power-up. Pega so de passar por cima.

const GRAV := 1900.0

var kind := "nata"
var level: Node
var z := 0.0
var vz := 0.0
var vx := 0.0
var t := 0.0
var sprite: Sprite2D
var halo: Sprite2D


func _ready() -> void:
	var info: Dictionary = level.ITEMS[kind]
	var sh := Sprite2D.new()
	sh.texture = load("res://assets/sprites/sombra.png")
	sh.scale = Vector2(0.55, 0.55)
	add_child(sh)
	if info["tipo"] == "power":
		halo = Sprite2D.new()
		halo.texture = load("res://assets/sprites/item_halo.png")
		add_child(halo)
	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/sprites/item_" + kind + ".png")
	sprite.offset = Vector2(0, -40)
	Volume.aplicar(sprite, 22.0, 8)
	add_child(sprite)
	t = randf() * 3.0


func _physics_process(delta: float) -> void:
	t += delta
	if z > 0.0 or vz > 0.0:
		vz -= GRAV * delta
		z += vz * delta
		position.x += vx * delta
		if z <= 0.0:
			z = 0.0
			vz = 0.0
	var bob := 6.0 + sin(t * 4.0) * 5.0 if z <= 0.0 else 0.0
	sprite.position.y = -z - bob
	if halo:
		halo.position.y = -z - bob - 40.0
		halo.scale = Vector2.ONE * (0.9 + sin(t * 6.0) * 0.1)
	var p: Fighter = level.player
	if z <= 0.0 and p and p.state != Fighter.S.DEAD and p.z < 30.0:
		if absf(p.position.x - position.x) < 50.0 and absf(p.position.y - position.y) < 30.0:
			level.pickup(kind, global_position)
			queue_free()

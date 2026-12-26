extends Node2D
## Magia que anda reto na mesma profundidade e derruba o primeiro inimigo.
## Serve para a bola (meia-lua + soco) e para a onda (tras-tras + soco).

var speed := 560.0
var fx_name := "bola"
var dmg_base := 16
var label := "MAGIA!"
var cor := Color(0.5, 0.9, 1.0)          # cor do texto e do inimigo quando leva
var tint := Color(0.5, 0.9, 2.0)
var fx_scale := 0.9

var dir := 1
var z := 150.0      # altura do peito/barriga (ajustada ao tamanho do lutador no _ready)
var owner_f: Fighter
var level: Node
var life := 1.8
var prev_x := 0.0       # de onde veio no quadro anterior (comeca na mao/corpo do lutador)
var sprite: AnimatedSprite2D


func _ready() -> void:
	prev_x = owner_f.position.x if owner_f else position.x
	if owner_f and owner_f.sprite:
		z = 150.0 * owner_f.sprite.scale.y
	var sh := Sprite2D.new()
	sh.texture = load("res://assets/sprites/sombra.png")
	sh.scale = Vector2(0.55, 0.55)
	add_child(sh)
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = Sprites.fx_frames(fx_name)
	sprite.position = Vector2(0, -z)
	sprite.flip_h = dir < 0
	sprite.scale = Vector2(fx_scale, fx_scale)
	add_child(sprite)
	sprite.play("default")


func _physics_process(delta: float) -> void:
	position.x += speed * dir * delta
	life -= delta
	for t in level.targets_for(owner_f):
		if t.state == Fighter.S.GRABBED:
			continue
		# quem esta caindo (ex.: derrubado pelo ultimo golpe do combo) tambem leva a magia
		var caindo: bool = t is Fighter and t.state == Fighter.S.FALL
		if t.is_invulnerable() and not caindo:
			continue
		# varre o caminho desde o quadro anterior: colado no inimigo tambem acerta
		var x0 := minf(prev_x, position.x) - 45.0
		var x1 := maxf(prev_x, position.x) + 45.0
		if t.position.x >= x0 and t.position.x <= x1 and absf(t.position.y - position.y) < 32.0:
			var dmg := int(dmg_base * owner_f.dmg_mult())
			level.magic_hit(t, global_position + Vector2(0, -z), label, cor, tint)
			if caindo:
				t.juggle(owner_f, dmg, float(dir))
			else:
				t.take_hit(owner_f, dmg, true)
			queue_free()
			return
	prev_x = position.x
	if life <= 0.0:
		queue_free()

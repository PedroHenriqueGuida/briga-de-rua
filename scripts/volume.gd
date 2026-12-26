extends RefCounted
class_name Volume
## Volume "3D" de mentira (sprite stacking do Jardim de Aventuras) para imagens fixas:
## copias mais escuras atras da imagem, um pouco para tras e para cima, formam a espessura.
## Sao copias da mesma imagem pronta (nada e desenhado por quadro). Os personagens animados
## fazem o mesmo dentro do shader giro.gdshader.

const PASSO := Vector2(-0.1, -0.22)     # mesmo passo do modo "de perfil" dos insetos
const SHADER := preload("res://shaders/giro.gdshader")


## Poe as copias como filhas da imagem (desenhadas atras dela). frente = 1 (olha para a direita) ou -1.
static func aplicar(spr: Node2D, espessura := 18.0, camadas := 4, frente := 1) -> void:
	if spr == null or camadas <= 0:
		return
	if Ctl.leve:
		camadas = mini(camadas, 3)      # modo leve: menos copias (mesma espessura)
	var passo := Vector2(PASSO.x * frente, PASSO.y) * espessura / camadas
	for j in range(camadas, 0, -1):
		var c: Node2D = spr.duplicate(0)
		for filho in c.get_children():
			filho.queue_free()
		c.position = passo * j
		c.rotation = 0.0
		c.scale = Vector2.ONE
		c.show_behind_parent = true
		c.z_index = 0
		c.z_as_relative = true
		var dk := 0.25 + 0.45 * (1.0 - float(j) / camadas)
		c.modulate = Color(dk, dk, dk, 1.0)
		c.self_modulate = Color.WHITE
		c.material = null
		c.set_meta("copia_volume", true)
		if c is AnimatedSprite2D and spr is AnimatedSprite2D:
			c.play(spr.animation)
			c.frame = spr.frame
		spr.add_child(c)


## Troca a textura da imagem e das copias juntas (ex.: caixa rachando).
static func trocar_textura(spr: Sprite2D, tex: Texture2D) -> void:
	spr.texture = tex
	for c in spr.get_children():
		if c.has_meta("copia_volume"):
			c.texture = tex


## Vira a imagem e as copias juntas (o volume troca de lado).
static func virar(spr: Node2D, para_esquerda: bool) -> void:
	spr.flip_h = para_esquerda
	for c in spr.get_children():
		if c.has_meta("copia_volume"):
			c.flip_h = para_esquerda
			c.position.x = -absf(c.position.x) if not para_esquerda else absf(c.position.x)


## Material com giro + volume para personagens animados (quadros de 320x288 com o pe em 160,278).
static func material_personagem(espessura := 26.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("espessura", espessura)
	return m

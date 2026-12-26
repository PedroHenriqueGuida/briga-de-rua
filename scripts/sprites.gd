extends Node
## Monta SpriteFrames a partir das tiras PNG pre-renderizadas (uma por animacao).
## Para usar seus proprios sprites: troque os PNG em assets/sprites e ajuste
## frames/fps em sprite_data.gd. O ponto "foot" e onde ficam os pes no quadro.

const SD = preload("res://scripts/sprite_data.gd")
const DIR := "res://assets/sprites/"

var _cache := {}


func data() -> Dictionary:
	return SD.DATA


func foot() -> Vector2:
	return Vector2(SD.DATA["foot"][0], SD.DATA["foot"][1])


func frames_for(nome: String) -> SpriteFrames:
	if _cache.has(nome):
		return _cache[nome]
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	var fw: int = SD.DATA["frame_size"][0]
	var fh: int = SD.DATA["frame_size"][1]
	var anims: Dictionary = SD.DATA[nome]
	for a in anims:
		var m: Dictionary = anims[a]
		_add_strip(sf, a, load(DIR + m["file"]), int(m["frames"]), fw, fh, float(m["fps"]), bool(m["loop"]), int(m.get("cols", m["frames"])))
	_cache[nome] = sf
	return sf


func fx_frames(nome: String) -> SpriteFrames:
	var key := "fx_" + nome
	if _cache.has(key):
		return _cache[key]
	var m: Dictionary = SD.DATA["fx"][nome]
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	_add_strip(sf, "default", load(DIR + m["file"]), int(m["frames"]), int(m["w"]), int(m["h"]), float(m["fps"]), nome == "bola", int(m.get("cols", m["frames"])))
	_cache[key] = sf
	return sf


func _add_strip(sf: SpriteFrames, a: String, tex: Texture2D, n: int, fw: int, fh: int, fps: float, loop: bool, cols := 0) -> void:
	# os quadros ficam em grade (cols por linha), para nenhuma imagem passar de 2048 px:
	# celulares Android mostram quadrado preto em imagens largas demais
	if cols <= 0:
		cols = n
	sf.add_animation(a)
	sf.set_animation_speed(a, fps)
	sf.set_animation_loop(a, loop)
	for i in n:
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2((i % cols) * fw, (i / cols) * fh, fw, fh)
		sf.add_frame(a, at)

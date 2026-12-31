@tool
extends Node2D

@onready var sprite = $WeaponSprite
@onready var muzzle = $MuzzleGizmo

func update_visuals(data: Dictionary):
	# 1. Sprite e Escala
	if data.has("weapon_sprite") and data["weapon_sprite"] != "":
		sprite.texture = load(data["weapon_sprite"])
	
	var s = data.get("weapon_scale", 1.0)
	sprite.scale = Vector2(s, s)
	
	# 2. Posição da Arma na mão (Weapon Offset)
	var w_off = data.get("weapon_offset", [0, 0])
	sprite.position = Vector2(w_off[0], w_off[1])
	
	# 3. Posição do Cano (Bullet Offset)
	var b_off = data.get("bullet_offset", [0, 0])
	muzzle.position = Vector2(b_off[0], b_off[1])

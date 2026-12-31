extends Node2D

var weapon_data: WeaponData
var owner_node: Node2D
var can_shoot := true

var weapon_sprite_node: Sprite2D
var muzzle: Marker2D

func _ready():
	weapon_sprite_node = Sprite2D.new()
	weapon_sprite_node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(weapon_sprite_node)
	muzzle = Marker2D.new()
	add_child(muzzle)

func setup(data: WeaponData, owner: Node2D):
	weapon_data = data
	owner_node = owner
	if weapon_data:
		weapon_sprite_node.texture = weapon_data.weapon_sprite
		weapon_sprite_node.offset = weapon_data.weapon_offset
		weapon_sprite_node.scale = Vector2(data.sprite_scale, data.sprite_scale) # APLICA ESCALA
		muzzle.position = weapon_data.bullet_offset

func shoot(direction: Vector2, is_charged := false):
	if not weapon_data or not can_shoot: return
	if owner_node.has_method("consume_ammo"):
		if not owner_node.consume_ammo(weapon_data.bullet_type, 1): return

	can_shoot = false
	var count = weapon_data.burst_count if not is_charged else weapon_data.charge_burst
	var bullet_script = weapon_data.bullet_script
	if not bullet_script:
		can_shoot = true
		return

	for i in range(count):
		var bullet = bullet_script.new()
		var final_dir = direction
		if weapon_data.spread > 0:
			final_dir = direction.rotated(randf_range(-weapon_data.spread/2.0, weapon_data.spread/2.0))
		
		bullet.global_position = muzzle.global_position
		bullet.direction = final_dir
		bullet.setup({
			"direction": final_dir,
			"speed": weapon_data.bullet_speed,
			"sprite": weapon_data.bullet_sprite,
			"size": weapon_data.bullet_size
		})
		get_tree().current_scene.add_child(bullet)

	await get_tree().create_timer(weapon_data.fire_rate).timeout
	can_shoot = true

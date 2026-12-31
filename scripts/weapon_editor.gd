@tool
extends Node2D

@export_group("Comandos")
## Clique no checkbox abaixo para forçar a reconstrução do player e da arma
@export var atualizar_previo: bool = false:
	set(value):
		_full_rebuild()
		atualizar_previo = false # Desmarca o botão automaticamente

@export_group("Configuração")
## Arraste o arquivo player.tscn para cá
@export var player_scene: PackedScene:
	set(value):
		player_scene = value
		_full_rebuild()

## Arraste o Resource da arma (.tres) para cá
@export var weapon_data: WeaponData:
	set(value):
		# Desconecta sinal antigo
		if weapon_data and weapon_data.is_connected("changed", _on_resource_changed):
			weapon_data.disconnect("changed", _on_resource_changed)
		
		weapon_data = value
		
		if weapon_data:
			weapon_data.connect("changed", _on_resource_changed)
			# Também conecta o sub-resource de pose se ele existir
			if weapon_data.arm_pose:
				weapon_data.arm_pose.connect("changed", _on_resource_changed)
		
		_update_positions()

@export_range(-180, 180) var aim_angle: float = 0.0:
	set(value):
		aim_angle = value
		_update_positions()

var character: Node2D
var weapon_sprite: Sprite2D
var parts = {}

func _ready():
	if Engine.is_editor_hint():
		_full_rebuild()

func _on_resource_changed():
	_update_positions()

func _full_rebuild():
	if not Engine.is_editor_hint(): return
	
	# 1. Limpeza
	for child in get_children():
		child.queue_free()
	parts.clear()
	
	if not player_scene: 
		print("WeaponEditor: Selecione a cena do Player para começar.")
		return
	
	# 2. Instanciar visual
	character = player_scene.instantiate()
	character.set_script(null) # Remove lógica de movimentação/gravidade
	add_child(character)
	
	# 3. Mapear Ossos (Baseado no seu TSCN)
	_map_bones()
	
	# 4. Criar Visual da Arma
	if parts.has("arm_f_low"):
		weapon_sprite = Sprite2D.new()
		weapon_sprite.name = "WeaponPreview"
		weapon_sprite.z_index = 20 # Por cima de tudo
		parts["arm_f_low"].add_child(weapon_sprite)
	
	_update_positions()
	print("WeaponEditor: Visual reconstruído com sucesso.")

func _map_bones():
	# Caminho exato extraído do seu arquivo TSCN
	var base = "MainScaleNode/Skeleton2D/torso/"
	parts["arm_f_up"]  = character.get_node_or_null(base + "shoulder_f/arm_f_up")
	parts["arm_f_low"] = character.get_node_or_null(base + "shoulder_f/arm_f_up/arm_f_low")
	parts["arm_b_up"]  = character.get_node_or_null(base + "shoulder_b/arm_b_up")
	parts["arm_b_low"] = character.get_node_or_null(base + "shoulder_b/arm_b_up/arm_b_low")

func _update_positions():
	if not Engine.is_editor_hint() or not weapon_data or parts.is_empty():
		return

	var pose = weapon_data.arm_pose
	if not pose: return
	
	var angle_rad = deg_to_rad(aim_angle)
	
	# Aplicar Poses do Resource
	if parts["arm_f_up"]:
		parts["arm_f_up"].global_rotation = angle_rad + pose.f_up_offset
	if parts["arm_f_low"]:
		parts["arm_f_low"].rotation = pose.f_low_offset
	if parts["arm_b_up"]:
		parts["arm_b_up"].global_rotation = angle_rad + pose.b_up_offset
	if parts["arm_b_low"]:
		parts["arm_b_low"].rotation = pose.b_low_offset
	
	# Aplicar Visual da Arma
	if weapon_sprite:
		weapon_sprite.texture = weapon_data.weapon_sprite
		weapon_sprite.offset = weapon_data.weapon_offset
		weapon_sprite.position = pose.hand_pos
		# APLICA ESCALA NO EDITOR
		weapon_sprite.scale = Vector2(weapon_data.sprite_scale, weapon_data.sprite_scale)
	
	queue_redraw() # Atualiza a bolinha preta

func _draw():
	if not Engine.is_editor_hint() or not weapon_data or not weapon_sprite:
		return
	
	# Calcula onde a bala sai (Muzzle)
	var muzzle_pos = weapon_sprite.to_global(weapon_data.bullet_offset)
	var local_draw_pos = to_local(muzzle_pos)
	
	# Bolinha Preta (Indicador de saída de bala)
	draw_circle(local_draw_pos, 6.0, Color.BLACK)
	
	# Linha de direção (preta com borda branca para visibilidade)
	var direction = Vector2(30, 0).rotated(weapon_sprite.global_rotation)
	draw_line(local_draw_pos, local_draw_pos + direction, Color.BLACK, 3.0)
	draw_line(local_draw_pos, local_draw_pos + direction, Color.WHITE, 1.0)

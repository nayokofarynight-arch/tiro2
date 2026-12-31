@tool
extends Node2D
class_name WeaponEditor

@export var weapon_data: Dictionary = {} : set = _on_data_changed

@export var player_scale: float = 0.8
@export var flip_weapon: bool = false
@export var editing_mode: bool = true

# Referências
@onready var weapon_sprite_node: Sprite2D = $PlayerPreview/MainScaleNode/WeaponAttachment/WeaponSprite
@onready var hand_sprite: Sprite2D = $PlayerPreview/MainScaleNode/WeaponAttachment/Hand
@onready var muzzle: Marker2D = $PlayerPreview/MainScaleNode/WeaponAttachment/Muzzle

func _ready() -> void:
	if not Engine.is_editor_hint(): return
	update_preview()

func _on_data_changed(new_data: Dictionary) -> void:
	weapon_data = new_data
	update_preview()

func update_preview() -> void:
	if not Engine.is_editor_hint(): return
	
	# === CARREGAMENTO DO SPRITE DA ARMA ===
	if weapon_sprite_node:
		if weapon_data.has("weapon_sprite") and weapon_data["weapon_sprite"] != "":
			var path = weapon_data["weapon_sprite"]
			print("🔄 Tentando carregar: ", path)
			
			var texture = load(path)
			if texture:
				weapon_sprite_node.texture = texture
				weapon_sprite_node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				print("✅ Sprite da arma carregado com sucesso!")
			else:
				print("❌ ERRO: Não foi possível carregar a textura: ", path)
				weapon_sprite_node.texture = null
		else:
			print("⚠️ Campo 'weapon_sprite' vazio ou não existe")
			weapon_sprite_node.texture = null
	
	# Muzzle
	if muzzle and weapon_data.has("bullet_offset"):
		var offset = weapon_data["bullet_offset"]
		muzzle.position = Vector2(offset[0], offset[1])
	
	# Mão
	if hand_sprite and weapon_data.has("arm_pose"):
		var pose = weapon_data["arm_pose"]
		var hpos = pose.get("hand_pos", [80, -30])
		hand_sprite.position = Vector2(hpos[0], hpos[1])
	
	# Flip
	var attachment = $PlayerPreview/MainScaleNode/WeaponAttachment
	if attachment:
		attachment.scale.x = -1 if flip_weapon else 1
	
	# Escala geral
	if $PlayerPreview:
		$PlayerPreview.scale = Vector2(player_scale, player_scale)

func _process(_delta):
	if not Engine.is_editor_hint() or not editing_mode: return
	# Auto-save das posições
	if weapon_sprite_node:
		weapon_data["weapon_offset"] = [weapon_sprite_node.offset.x, weapon_sprite_node.offset.y]
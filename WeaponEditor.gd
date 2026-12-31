@tool
extends Control

# --- REFERÊNCIAS DA UI (Básico, Balas, Combate) ---
@onready var edit_name: LineEdit = $HBoxContainer/ConfigPanel/VBoxContainer/Basic/EditName
@onready var edit_weapon_sprite: LineEdit = $HBoxContainer/ConfigPanel/VBoxContainer/Basic/EditWeaponSprite
@onready var spin_weapon_off_x: SpinBox = $HBoxContainer/ConfigPanel/VBoxContainer/Basic/SpinWeaponOffX
@onready var spin_weapon_off_y: SpinBox = $HBoxContainer/ConfigPanel/VBoxContainer/Basic/SpinWeaponOffY
@onready var spin_y_flip: SpinBox = $HBoxContainer/ConfigPanel/VBoxContainer/Basic/SpinYFlip
@onready var edit_bullet_sprite: LineEdit = $HBoxContainer/ConfigPanel/VBoxContainer/Bullets/EditBulletSprite
@onready var spin_bullet_size_x: SpinBox = $HBoxContainer/ConfigPanel/VBoxContainer/Bullets/SpinBulletSizeX
@onready var spin_bullet_size_y: SpinBox = $HBoxContainer/ConfigPanel/VBoxContainer/Bullets/SpinBulletSizeY
@onready var spin_bullet_off_x: SpinBox = $HBoxContainer/ConfigPanel/VBoxContainer/Bullets/SpinBulletOffX
@onready var spin_bullet_off_y: SpinBox = $HBoxContainer/ConfigPanel/VBoxContainer/Bullets/SpinBulletOffY
@onready var edit_bullet_type: LineEdit = $HBoxContainer/ConfigPanel/VBoxContainer/Bullets/EditBulletType
@onready var edit_bullet_script: LineEdit = $HBoxContainer/ConfigPanel/VBoxContainer/Bullets/EditBulletScript
@onready var spin_fire_rate: SpinBox = $HBoxContainer/ConfigPanel/VBoxContainer/Combat/SpinFireRate
@onready var spin_bullet_speed: SpinBox = $HBoxContainer/ConfigPanel/VBoxContainer/Combat/SpinBulletSpeed
@onready var spin_spread: SpinBox = $HBoxContainer/ConfigPanel/VBoxContainer/Combat/SpinSpread
@onary var spin_burst: SpinBox = $HBoxContainer/ConfigPanel/VBoxContainer/Combat/SpinBurst
@onready var spin_ammo: SpinBox = $HBoxContainer/ConfigPanel/VBoxContainer/Combat/SpinAmmo

# --- REFERÊNCIAS DA POSE (Arm Pose) ---
@onready var spin_f_up: SpinBox = $HBoxContainer/ConfigPanel/VBoxContainer/Pose/SpinFUp
@onready var spin_f_low: SpinBox = $HBoxContainer/ConfigPanel/VBoxContainer/Pose/SpinFLow
@onready var spin_b_up: SpinBox = $HBoxContainer/ConfigPanel/VBoxContainer/Pose/SpinBUp
@onready var spin_b_low: SpinBox = $HBoxContainer/ConfigPanel/VBoxContainer/Pose/SpinBLow
@onready var spin_hand_x: SpinBox = $HBoxContainer/ConfigPanel/VBoxContainer/Pose/SpinHandX
@onready var spin_hand_y: SpinBox = $HBoxContainer/ConfigPanel/VBoxContainer/Pose/SpinHandY
@onready var spin_head_mult: SpinBox = $HBoxContainer/ConfigPanel/VBoxContainer/Pose/SpinHeadMult

# --- REFERÊNCIAS DO SKELETON E PREVIEW ---
@onready var skel_torso: Bone2D = $HBoxContainer/PreviewPanel/CenterContainer/PreviewNode/MainScaleNode/Skeleton2D/torso
@onready var bone_f_up: Bone2D = $HBoxContainer/PreviewPanel/CenterContainer/PreviewNode/MainScaleNode/Skeleton2D/torso/shoulder_f/arm_f_up
@onready var bone_f_low: Bone2D = $HBoxContainer/PreviewPanel/CenterContainer/PreviewNode/MainScaleNode/Skeleton2D/torso/shoulder_f/arm_f_up/arm_f_low
@onary var bone_b_up: Bone2D = $HBoxContainer/PreviewPanel/CenterContainer/PreviewNode/MainScaleNode/Skeleton2D/torso/shoulder_b/arm_b_up
@onready var bone_b_low: Bone2D = $HBoxContainer/PreviewPanel/CenterContainer/PreviewNode/MainScaleNode/Skeleton2D/torso/shoulder_b/arm_b_up/arm_b_low

@onready var preview_sprite: Sprite2D = $HBoxContainer/PreviewPanel/CenterContainer/PreviewNode/WeaponPreviewSprite
@onready var preview_muzzle: Marker2D = $HBoxContainer/PreviewPanel/CenterContainer/PreviewNode/WeaponPreviewMuzzle

@onready var btn_load: Button = $HBoxContainer/ConfigPanel/VBoxContainer/LoadButton
@onready var btn_save: Button = $HBoxContainer/ConfigPanel/VBoxContainer/SaveButton

var current_data: WeaponData = WeaponData.new()

func _ready():
	# Conectar todos os inputs
	var inputs = [edit_name, edit_weapon_sprite, edit_bullet_sprite, edit_bullet_type, edit_bullet_script,
				spin_weapon_off_x, spin_weapon_off_y, spin_spin_y_flip, spin_bullet_size_x, spin_bullet_size_y,
				spin_bullet_off_x, spin_bullet_off_y, spin_fire_rate, spin_bullet_speed, spin_spread,
				spin_burst, spin_ammo, spin_f_up, spin_f_low, spin_b_up, spin_b_low, 
				spin_hand_x, spin_hand_y, spin_head_mult]
	
	for input in inputs:
		if input and input.has_signal("text_changed"): input.text_changed.connect(_on_changed)
		elif input and input.has_signal("value_changed"): input.value_changed.connect(_on_changed)
	
	btn_load.pressed.connect(_on_load_pressed)
	btn_save.pressed.connect(_on_save_pressed)
	_on_changed()

func _on_changed(_val = null):
	update_data_from_ui()
	update_preview()

func update_data_from_ui():
	current_data.name = edit_name.text
	current_data.weapon_sprite = edit_weapon_sprite.text
	current_data.weapon_offset = Vector2(spin_weapon_off_x.value, spin_weapon_off_y.value)
	current_data.bullet_speed = spin_bullet_speed.value
	current_data.spread = spin_spread.value
	current_data.fire_rate = spin_fire_rate.value
	current_data.bullet_offset = Vector2(spin_bullet_off_x.value, spin_bullet_off_y.value)
	current_data.arm_pose = {
		"f_up_offset": spin_f_up.value,
		"f_low_offset": spin_f_low.value,
		"b_up_offset": spin_b_up.value,
		"b_low_offset": spin_b_low.value,
		"hand_pos": [spin_hand_x.value, spin_hand_y.value],
		"head_rotation_mult": spin_head_mult.value
	}

func update_preview():
	# 1. Atualiza o Visual da Arma
	if FileAccess.file_exists(current_data.weapon_sprite):
		preview_sprite.texture = load(current_data.weapon_sprite)
	
	# 2. APLICA A POSE NO ESQUELETO (Animação Procedural no Editor)
	var pose = current_data.arm_pose
	bone_f_up.rotation = pose.get("f_up_offset", 0.0)
	bone_f_low.rotation = pose.get("f_low_offset", 0.0)
	bone_b_up.rotation = pose.get("b_up_offset", 0.0)
	bone_b_low.rotation = pose.get("b_low_offset", 0.0)
	
	# 3. FAZ A ARMA GRUDAR NA MÃO
	# Movemos o preview_sprite para ser filho do osso do antebraço
	if preview_sprite.get_parent() != bone_f_low:
		preview_sprite.reparent(bone_f_low)
	
	# A posição da arma é a posição da mão (hand_pos) do JSON
	# Como agora o sprite é filho do osso, a posição local é o offset da mão
	preview_sprite.position = Vector2(pose.get("hand_pos", [0,0])[0], pose.get("hand_pos", [0,0])[1])
	
	# O Muzzle (cano) também precisa seguir a arma
	if preview_muzzle.get_parent() != preview_sprite:
		preview_muzzle.reparent(preview_sprite)
	preview_muzzle.position = Vector2.ZERO # O offset do cano é relativo ao sprite da arma

# --- CARREGAR E SALVAR ---
func _on_load_pressed():
	var dialog = FileDialog.new()
	dialog.access = FileDialog.ACCESS_RESOURCES
	dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	dialog.filters = ["*.json ; JSON Files"]
	add_child(dialog)
	dialog.popup_centered_ratio(0.5)
	dialog.file_selected.connect(_on_file_selected)

func _on_file_selected(path: String):
	var file = FileAccess.open(path, FileAccess.READ)
	if file:
		var json = JSON.new()
		if json.parse(file.get_as_text()) == OK:
			_apply_json(json.get_data())
			update_ui_from_data()
			update_preview()
		dialog.queue_free()

func _apply_json(d: Dictionary):
	current_data.name = d.get("name", "")
	current_data.weapon_sprite = d.get("weapon_sprite", "")
	current_data.weapon_offset = Vector2(d.get("weapon_offset", [0,0])[0], d.get("weapon_offset", [0,0])[1])
	current_data.bullet_offset = Vector2(d.get("bullet_offset", [0,0])[0], d.get("bullet_offset", [0,0])[1])
	current_data.fire_rate = d.get("fire_rate", 0.2)
	current_data.bullet_speed = d.get("bullet_speed", 800.0)
	current_data.spread = d.get("spread", 0.0)
	current_data.arm_pose = d.get("arm_pose", {})

func update_ui_from_data():
	edit_name.text = current_data.name
	edit_weapon_sprite.text = current_data.weapon_sprite
	spin_weapon_off_x.value = current_data.weapon_offset.x
	spin_weapon_off_y.value = current_data.weapon_offset.y
	spin_bullet_off_x.value = current_data.bullet_offset.x
	spin_bullet_off_y.value = current_data.bullet_offset.y
	spin_fire_rate.value = current_data.fire_rate
	spin_bullet_speed.value = current_data.bullet_speed
	spin_spread.value = current_data.spread
	
	var p = current_data.arm_pose
	spin_f_up.value = p.get("f_up_offset", 0.0)
	spin_f_low.value = p.get("f_low_offset", 0.0)
	spin_b_up.value = p.get("b_up_offset", 0.0)
	spin_b_low.value = p.get("b_low_offset", 0.0)
	spin_hand_x.value = p.get("hand_pos", [0,0])[0]
	spin_hand_y.value = p.get("hand_pos", [0,0])[1]
	spin_head_mult.value = p.get("head_rotation_mult", 0.0)

func _on_save_pressed():
	var path = "res://data/weapons/" + current_data.name.to_lower().replace(" ", "_") + ".json"
	var file = FileAccess.open(path, FileAccess.WRITE)
	if file:
		var d = {
			"name": current_data.name,
			"weapon_sprite": current_data.weapon_sprite,
			"weapon_offset": [current_data.weapon_offset.x, current_data.weapon_offset.y],
			"bullet_offset": [current_data.bullet_offset.x, current_data.bullet_offset.y],
			"fire_rate": current_data.fire_rate,
			"bullet_speed": current_data.bullet_speed,
			"spread": current_data.spread,
			"arm_pose": current_data.arm_pose
		}
		file.store_string(JSON.stringify(d, "\t"))
		print("SALVO: ", path)

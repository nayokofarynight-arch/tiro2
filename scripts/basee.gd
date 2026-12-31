extends CharacterBody2D

# --- CONFIGURAÇÕES ---
@export var player_target: CharacterBody2D
@export var sprite_scale: float = 0.3
@export var hips_height: float = -475.0
@export var speed: float = 300.0
@export var gravity: float = 1600.0
@export var detection_range: float = 800.0
@export var attack_range: float = 400.0

# Adicionado o fallback igual ao do Player
const DEFAULT_ARM_POSE = {
	"f_up_offset": 1.42,
	"f_low_offset": -1.42,
	"b_up_offset": 1.14,
	"b_low_offset": -0.62,
	"hand_pos": [60, 0],
	"head_rotation_mult": 0.3
}

var parts = {}
var weapon_node: Node2D
var anim_time = 0.0
enum AnimState { IDLE, WALK, JUMP, FALL }
var current_state = AnimState.IDLE

func _ready():
	setup_skeleton()
	setup_weapon()

func setup_weapon():
	weapon_node = Node2D.new()
	weapon_node.set_script(load("res://scripts/Weapon.gd"))
	# O braço baixo (antebraço) é quem "segura" a arma
	parts["arm_f_low"].add_child(weapon_node) 
	
	# Carrega uma arma aleatória da pasta
	var weapon_data = load_random_weapon()
	weapon_node.setup(weapon_data, self)
	
	# --- NOVO: AJUSTE DE POSE VIA JSON ---
	var pose = weapon_data.get("arm_pose", DEFAULT_ARM_POSE)
	var h_pos = pose.get("hand_pos", [60, 0])
	weapon_node.position = Vector2(h_pos[0], h_pos[1])
	
func _physics_process(delta):
	if not player_target:
		var players = get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			player_target = players[0]
	
	if not player_target: return 
	
	if not is_on_floor(): velocity.y += gravity * delta
	
	var dist = global_position.distance_to(player_target.global_position)
	var dir = (player_target.global_position - global_position).normalized()
	
	# IA de Movimento
	if dist < detection_range:
		if dist > attack_range:
			velocity.x = dir.x * speed
		else:
			velocity.x = move_toward(velocity.x, 0, speed * 2)
			if weapon_node: weapon_node.shoot(dir)
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		
	handle_animations(delta, player_target.global_position)
	move_and_slide()

# --- ESTRUTURA DE ESQUELETO ---
func setup_skeleton():
	var bicep_width = 30.0
	var forearm_width = 60.0
	var arm_length = 80.0
	var coxa_altura = 173.0
	var canela_offset_para_topo = Vector2(0, 107)
	var coxa_offset_para_topo = Vector2(0, 60)
	var coxa_pos_relativa_hips = Vector2(0, 80)
		
	for child in get_children(): 
		if child is Node2D and child.name == "MainScaleNode": child.queue_free()
	
	var main = Node2D.new(); main.name = "MainScaleNode"; main.scale = Vector2(sprite_scale, sprite_scale); add_child(main)
	var hips = Node2D.new(); hips.name = "Hips"; hips.position.y = hips_height; main.add_child(hips)

	parts["leg_b_up"]  = create_part("LegBUp", hips, "res://sprites/player/coxa.png", coxa_pos_relativa_hips, coxa_offset_para_topo, 2)
	parts["leg_b_low"] = create_part("LegBLow", parts["leg_b_up"], "res://sprites/player/canela.png", Vector2(10, coxa_altura), canela_offset_para_topo, 2)
	parts["torso"]     = create_part("Torso", hips, "res://sprites/player/torso.png", Vector2(0, 0), Vector2(0, -50), 0)
	parts["head"]      = create_part("Head", parts["torso"], "res://sprites/player/cabeca.png", Vector2(-10, -200), Vector2(0, -50), 1)
	parts["arm_b_up"]  = create_part("ArmBUp", parts["torso"], "res://sprites/player/biceps.png", Vector2(-20, -140), Vector2(30, 0), -3)
	parts["arm_b_low"] = create_part("ArmBLow", parts["arm_b_up"], "res://sprites/player/antebreco.png", Vector2(80, 0), Vector2(60, 0), -3)
	parts["leg_f_up"]  = create_part("LegFUp", hips, "res://sprites/player/coxa.png", coxa_pos_relativa_hips, coxa_offset_para_topo, 2)
	parts["leg_f_low"] = create_part("LegFLow", parts["leg_f_up"], "res://sprites/player/canela.png", Vector2(10, coxa_altura), canela_offset_para_topo, 2)
	parts["arm_f_up"]  = create_part("ArmFUp", parts["torso"], "res://sprites/player/biceps.png", Vector2(-20, -140), Vector2(bicep_width, 0), 3)
	parts["arm_f_low"] = create_part("ArmFLow", parts["arm_f_up"], "res://sprites/player/antebreco.png", Vector2(arm_length, 0), Vector2(forearm_width, 0), 5)

func create_part(p_name, parent, path, pos, offset, z):
	var pivot = Node2D.new(); pivot.name = p_name; pivot.position = pos; parent.add_child(pivot)
	var sprite = Sprite2D.new()
	if FileAccess.file_exists(path): sprite.texture = load(path)
	sprite.offset = offset; sprite.z_index = z; pivot.add_child(sprite)
	return pivot

# --- ANIMAÇÃO ATUALIZADA COM POSE DO JSON ---
func handle_animations(delta, target_pos):
	var main_node = get_node_or_null("MainScaleNode") 
	if not main_node: return
	
	# 1. Flip (Virar o corpo)
	var look_right = target_pos.x > global_position.x
	main_node.scale.x = abs(sprite_scale) if look_right else -abs(sprite_scale)
	
	# Lógica de Estado
	if abs(velocity.x) > 10.0: play_walk_anim(delta)
	else: play_idle_anim(delta)
	
	# --- NOVO: BUSCAR POSE DA ARMA ATUAL ---
	var pose = DEFAULT_ARM_POSE
	if weapon_node and weapon_node.weapon_data.size() > 0:
		pose = weapon_node.weapon_data.get("arm_pose", DEFAULT_ARM_POSE)
	
	# 2. Mira
	var aim_target = target_pos + Vector2(0, -100) 
	var shoulder_pos = parts["arm_f_up"].global_position
	var angle = (aim_target - shoulder_pos).angle()
	
	var direction_multiplier = 1.0 if look_right else -1.0
	var visual_offset = -0.2 if look_right else 0.2
	
	if not look_right:
		angle = PI - angle
	
	# --- APLICAÇÃO DOS VALORES DO JSON ---
	parts["arm_f_up"].rotation = angle + pose.get("f_up_offset", 1.42) + visual_offset
	parts["arm_f_low"].rotation = pose.get("f_low_offset", -1.42) 
	parts["arm_b_up"].rotation = angle + pose.get("b_up_offset", 1.14)
	parts["arm_b_low"].rotation = pose.get("b_low_offset", -0.62)
	
	# Cabeça
	var head_mult = pose.get("head_rotation_mult", 0.3)
	var clamped_angle = clamp((aim_target - parts["head"].global_position).angle(), -1.2, 1.2)
	parts["head"].rotation = clamped_angle * head_mult

# --- FUNÇÕES AUXILIARES ---

func play_idle_anim(delta):
	anim_time += delta * 2.0
	parts["torso"].position.y = sin(anim_time) * 5.0
	for p in ["leg_f_up", "leg_b_up"]: parts[p].rotation = lerp(parts[p].rotation, 0.0, 0.1)
	for p in ["leg_f_low", "leg_b_low"]: parts[p].rotation = lerp(parts[p].rotation, 0.0, 0.1)

func play_walk_anim(delta):
	anim_time += delta * 15.0
	var walk = sin(anim_time)
	var knee = cos(anim_time)
	if parts.has("leg_f_up"):
		parts["leg_f_up"].rotation = walk * 0.8
		parts["leg_f_low"].rotation = (abs(walk) * 1.2) if walk < 0 else (abs(knee) * 0.4)
	if parts.has("leg_b_up"):
		parts["leg_b_up"].rotation = -walk * 0.8
		parts["leg_b_low"].rotation = (abs(walk) * 1.2) if walk > 0 else (abs(knee) * 0.4)
	parts["torso"].position.y = abs(walk) * -15.0

func load_random_weapon() -> Dictionary:
	var dir = DirAccess.open("res://weapons/")
	var weapons = []
	
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name.ends_with(".json"):
				weapons.append("res://weapons/" + file_name)
			file_name = dir.get_next()
	
	if weapons.size() > 0:
		var random_path = weapons.pick_random()
		var file = FileAccess.open(random_path, FileAccess.READ)
		
		if file:
			var json_text = file.get_as_text()
			var json = JSON.new()
			var error = json.parse(json_text) # O parse retorna um código de erro
			
			if error == OK:
				var data = json.get_data()
				if data is Dictionary:
					return data
				else:
					print("ERRO: O arquivo ", random_path, " não contém um Dicionário válido!")
			else:
				# ESTA LINHA É A MAIS IMPORTANTE:
				print("ERRO DE SINTAXE NO JSON (", random_path, "): ", json.get_error_message(), " na linha ", json.get_error_line())
		else:
			print("ERRO: Não foi possível abrir o arquivo ", random_path)
	
	# Se algo falhou, retorna o dicionário padrão para o jogo NÃO crashar
	print("AVISO: Usando arma padrão devido a erro no carregamento.")
	return {
		"name": "Default",
		"fire_mode": "stream", 
		"bullet_type": "basic", 
		"bullet_script": "res://scripts/Bullet.gd",
		"arm_pose": DEFAULT_ARM_POSE # Importante ter o pose padrão aqui também
	}

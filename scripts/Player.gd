@tool
class_name Player 
extends CharacterBody2D

# --- SINAIS ---
signal health_changed(current_health: float, max_health: float)
signal player_died

# --- VARIÁVEIS DE STATUS ---
@export_group("Status do Player")
@export var max_health: float = 100.0
@export var invincibility_duration: float = 0.5 # Tempo sem receber dano após ser atingido
var current_health: float
var is_dead: bool = false
var is_invincible: bool = false

# --- VARIÁVEIS EXISTENTES ---
@export var sprite_scale: float = 1.0
@export var hips_height: float = -475.0
@export_group("Configurações da Câmera")
@export var enable_camera: bool = true
@export var camera_zoom: Vector2 = Vector2(0.5, 0.5)
@export var camera_offset: Vector2 = Vector2(0, -150)
@export var camera_smoothing: bool = true

@export_group("Configurações da Mira")
@export var crosshair_color: Color = Color.CYAN
@export var crosshair_size: float = 15.0
@export var crosshair_thickness: float = 2.0
@export var crosshair_gap: float = 5.0 

const SPEED = 400.0
const JUMP_VELOCITY = -710.0
var gravity = 1600.0

var player_camera: Camera2D
var inventory: Array[WeaponData] = [] 
var ammo_pools = {} 
var current_slot = 0
var weapon_node: Node2D
var charge_time = 0.0
var parts = {}
var crosshair_node: Node2D

@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var main_scale_node: Node2D = $MainScaleNode

enum AnimState { IDLE, RUN, JUMP, FALL, CROUCH, LEYING_DOWN, DEAD } # Adicionado DEAD
var current_state = AnimState.IDLE
var last_state = AnimState.IDLE

func _ready():
	if not Engine.is_editor_hint():
		current_health = max_health # Inicializa a vida
		setup_camera()
		setup_generated_crosshair() 
		map_skeleton_parts()
		setup_weapon()
	#$Hurtbox.area_entered.connect(_on_hurtbox_area_entered)

# --- SISTEMA DE DANO ---

## Função principal para receber dano
func take_damage(amount: float):
	if is_dead or is_invincible or Engine.is_editor_hint():
		return

	current_health -= amount
	current_health = clamp(current_health, 0, max_health)
	
	# Avisa a UI que a vida mudou
	health_changed.emit(current_health, max_health)
	
	if current_health <= 0:
		die()
	else:
		start_invincibility_effect()

func die():
	is_dead = true
	current_state = AnimState.DEAD
	play_animation_by_state(AnimState.DEAD)
	player_died.emit()
	
	# Desabilita movimentação e colisões se necessário
	set_physics_process(false)
	# Exemplo: collision_shape.set_deferred("disabled", true)
	print("O Player morreu!")

func start_invincibility_effect():
	is_invincible = true
	
	# Efeito visual de piscar (Feedback para o jogador)
	var tween = create_tween()
	tween.set_loops(5) # Pisca 5 vezes
	tween.tween_property(main_scale_node, "modulate:a", 0.2, 0.1)
	tween.tween_property(main_scale_node, "modulate:a", 1.0, 0.1)
	
	# Timer para acabar a invencibilidade
	await get_tree().create_timer(invincibility_duration).timeout
	is_invincible = false
	main_scale_node.modulate.a = 1.0 # Garante que não fique transparente

# --- RESTO DO CÓDIGO ATUALIZADO ---

func map_skeleton_parts():
	var skel = get_node_or_null("MainScaleNode/Skeleton2D")
	if not skel: return

	parts["torso"]     = skel.get_node("torso")
	parts["head"]      = skel.get_node("torso/head")
	parts["leg_f_up"]  = skel.get_node("torso/leg_f_up")
	parts["leg_f_low"] = skel.get_node("torso/leg_f_up/leg_f_low")
	parts["leg_b_up"]  = skel.get_node("torso/leg_b_up")
	parts["leg_b_low"] = skel.get_node("torso/leg_b_up/leg_b_low")
	parts["arm_f_up"]  = skel.get_node("torso/shoulder_f/arm_f_up")
	parts["arm_f_low"] = skel.get_node("torso/shoulder_f/arm_f_up/arm_f_low")
	parts["arm_b_up"]  = skel.get_node("torso/shoulder_b/arm_b_up")
	parts["arm_b_low"] = skel.get_node("torso/shoulder_b/arm_b_up/arm_b_low")

func setup_camera():
	if not enable_camera: return
	player_camera = Camera2D.new()
	player_camera.zoom = camera_zoom
	player_camera.position = camera_offset
	player_camera.position_smoothing_enabled = camera_smoothing
	add_child(player_camera)
	player_camera.make_current()

func setup_weapon():
	if parts.has("arm_f_low"):
		weapon_node = Node2D.new()
		weapon_node.set_script(load("res://scripts/Weapon.gd"))
		parts["arm_f_low"].add_child(weapon_node)

func _physics_process(delta):
	if Engine.is_editor_hint() or is_dead: return # Se estiver morto, não processa física
	
	if not is_on_floor(): velocity.y += gravity * delta
	
	if Input.is_action_just_pressed("jump") and is_on_floor(): 
		velocity.y = JUMP_VELOCITY
		
	var dir_axis = Input.get_axis("move_left", "move_right")
	velocity.x = dir_axis * SPEED if dir_axis else move_toward(velocity.x, 0, SPEED)
	move_and_slide()

	var mouse_pos = get_global_mouse_position()
	handle_animations(delta, mouse_pos)

	if weapon_node and weapon_node.weapon_data:
		var data = weapon_node.weapon_data
		var shoot_dir = (mouse_pos - weapon_node.global_position).normalized()
		
		if Input.is_action_pressed("shoot"):
			if data.fire_mode == "stream": weapon_node.shoot(shoot_dir)
			if data.can_charge: charge_time += delta

		if Input.is_action_just_released("shoot"):
			if data.can_charge and charge_time >= 1.0:
				weapon_node.shoot(shoot_dir, true)
			elif data.fire_mode != "stream":
				weapon_node.shoot(shoot_dir, false)
			charge_time = 0.0
			
	if crosshair_node:
		crosshair_node.global_position = mouse_pos
		crosshair_node.queue_redraw()

# ... (mantenha as variáveis existentes)

# Dentro de handle_animations, precisamos corrigir o flip da arma
func handle_animations(delta, mouse_pos):
	if not main_scale_node or not parts.has("arm_f_up"): return
	
	var look_right = mouse_pos.x > global_position.x
	main_scale_node.scale.x = abs(sprite_scale) if look_right else -abs(sprite_scale)
	
	# --- LÓGICA DE COMPENSAÇÃO DE FLIP DA ARMA ---
	if weapon_node and weapon_node.weapon_data:
		var data = weapon_node.weapon_data
		# Se o player estiver olhando para a esquerda (scale.x negativo), 
		# o sprite da arma inverte o Y. Usamos o compensation para corrigir.
		#if not look_right:
			#weapon_node.weapon_sprite_node.scale.y = -data.y_flip_compensation
		#else:
			#weapon_node.weapon_sprite_node.scale.y = data.y_flip_compensation
	# ----------------------------------------------

	if not is_on_floor(): 
		current_state = AnimState.JUMP if velocity.y < 0 else AnimState.FALL
	elif abs(velocity.x) > 10.0: 
		current_state = AnimState.RUN
	else: 
		current_state = AnimState.IDLE
	
	if current_state != last_state:
		play_animation_by_state(current_state)
		last_state = current_state

	animate_aiming(delta, mouse_pos, look_right)

# Atualizando a recepção de armas
func receive_weapon_data(data: WeaponData):
	if inventory.size() >= 9: return
	
	inventory.append(data)
	var b_type = data.bullet_type
	
	# Usa o novo pick_up_ammo
	if not ammo_pools.has(b_type):
		ammo_pools[b_type] = data.pick_up_ammo
	else:
		ammo_pools[b_type] += data.pick_up_ammo
		
	if inventory.size() == 1: 
		switch_weapon(0)

func play_animation_by_state(state: AnimState):
	if not anim_player: return
	match state:
		AnimState.IDLE: anim_player.play("idle")
		AnimState.RUN: anim_player.play("run")
		AnimState.JUMP: anim_player.play("jump")
		AnimState.FALL: anim_player.play("fall")
		AnimState.DEAD: anim_player.play("death") # Certifique-se de ter essa animação

func animate_aiming(delta, mouse_pos, look_right):
	if inventory.is_empty() or current_slot >= inventory.size(): return
	if not parts.has("arm_f_up"): return
	
	var data = inventory[current_slot]
	var pose = data.arm_pose
	
	# --- A CORREÇÃO ESTÁ AQUI ---
	# Criamos um multiplicador: 1 se estiver olhando para a direita, -1 se estiver para a esquerda.
	var direction = 1.0 if look_right else -1.0
	
	var shoulder_f_pos = parts["arm_f_up"].global_position
	var global_angle_to_mouse = (mouse_pos - shoulder_f_pos).angle()
	
	# 1. Para as rotações GLOBAIS (braços superiores):
	# Invertemos o offset para que ele compense o espelhamento do corpo.
	parts["arm_f_up"].global_rotation = global_angle_to_mouse + (pose.f_up_offset * direction)
	parts["arm_b_up"].global_rotation = global_angle_to_mouse + (pose.b_up_offset * direction)
	
	# 2. Para as rotações LOCAIS (antebraços):
	# Invertemos o ângulo local, pois o sentido da rotação foi espelhado.
	parts["arm_f_low"].rotation = pose.f_low_offset * direction
	parts["arm_b_low"].rotation = pose.b_low_offset * direction

func switch_weapon(index: int):
	if index >= 0 and index < inventory.size():
		current_slot = index
		var data = inventory[index]
		if weapon_node:
			weapon_node.setup(data, self)
			weapon_node.position = data.arm_pose.hand_pos
		charge_time = 0.0

func _input(event):
	if Engine.is_editor_hint(): return
	if event is InputEventKey and event.pressed:
		if event.keycode >= KEY_1 and event.keycode <= KEY_9:
			switch_weapon(event.keycode - KEY_1)

func setup_generated_crosshair():
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	crosshair_node = Node2D.new(); crosshair_node.top_level = true; crosshair_node.z_index = 100
	crosshair_node.draw.connect(_draw_crosshair_logic)
	add_child(crosshair_node)

func _draw_crosshair_logic():
	var center = Vector2.ZERO
	crosshair_node.draw_line(center + Vector2(crosshair_gap, 0), center + Vector2(crosshair_gap + crosshair_size, 0), crosshair_color, crosshair_thickness)
	crosshair_node.draw_line(center - Vector2(crosshair_gap, 0), center - Vector2(crosshair_gap + crosshair_size, 0), crosshair_color, crosshair_thickness)
	crosshair_node.draw_line(center + Vector2(0, crosshair_gap), center + Vector2(0, crosshair_gap + crosshair_size), crosshair_color, crosshair_thickness)
	crosshair_node.draw_line(center - Vector2(0, crosshair_gap), center - Vector2(0, crosshair_gap + crosshair_size), crosshair_color, crosshair_thickness)
	crosshair_node.draw_circle(center, 1.0, crosshair_color)

func _draw():
	if charge_time > 0.2:
		var fill = min(charge_time, 1.0) * 100
		draw_rect(Rect2(-50, -250, fill, 10), Color.CYAN)

func consume_ammo(bullet_type: String, amount: int) -> bool:
	if ammo_pools.has(bullet_type):
		if ammo_pools[bullet_type] >= amount:
			ammo_pools[bullet_type] -= amount
			return true
	return false
		
func _on_hurtbox_area_entered(area: Area2D):
	print("HURTBOX: Algo entrou na minha área: ", area.name) # <--- ADICIONE ISSO
	if area.has_method("get_damage"):
		print("HURTBOX: Achei o método get_damage!") # <--- ADICIONE ISSO
		var damage_amount = area.get_damage()
		take_damage(damage_amount)
	else:
		print("HURTBOX: Algo entrou, mas não tem o método get_damage")	

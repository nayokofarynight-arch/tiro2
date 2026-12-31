extends CharacterBody2D

# --- Configurações do Raptor ---
@export_group("Movimentação")
@export var chase_speed: float = 220.0
@export var devour_speed: float = 100.0     # Mais lento para parecer que está comendo
@export var scatter_speed: float = 350.0    # Mais rápido para parecer um susto/excitação
@export var gravity: float = 1600.0
@export var detection_range: float = 500.0 
@export var attack_range: float = 120.0     

@export_group("Combate")
@export var attack_cooldown: float = 1.5 
@export var damage: int = 15

# --- Configurações de Comportamento Pós-Morte ---
@export_group("Comportamento de Caça")
@export var scatter_duration: float = 3.0   # Quanto tempo ele corre aleatoriamente
@export var devour_stop_distance: float = 20.0 # Distância para começar a comer

# --- Estados da IA ---
enum State { IDLE, CHASE, ATTACK, DEVOUR, SCATTER }
var current_state: State = State.IDLE

# --- Variáveis de Controle ---
var player: CharacterBody2D = null
var attack_timer: float = 0.0
var is_attacking: bool = false

# Variáveis para o novo comportamento
var death_position: Vector2 = Vector2.ZERO
var scatter_direction: Vector2 = Vector2.ZERO
var scatter_timer: float = 0.0

@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var main_scale_node: Node2D = $MainScaleNode

func _ready():
	# Busca o player no grupo
	player = get_tree().get_first_node_in_group("player")
	
	# Conecta o sinal de morte do player para o Raptor saber que deve devorar
	if player:
		player.player_died.connect(_on_player_death)
	
	# Garantir que a Hitbox comece desligada
	var caminho_hitbox = "MainScaleNode/Skeleton2D/torso/neck/head_up/head_low/Hitbox"
	if has_node(caminho_hitbox):
		var hb = get_node(caminho_hitbox)
		hb.monitoring = false
		hb.monitorable = false
		print("DEBUG: Hitbox forçada para OFF no início.")
		
	if not player:
		print("ERRO: Raptor não encontrou o Player! Verifique o grupo 'player'.")

func _physics_process(delta):
	# 1. Gravidade
	if not is_on_floor():
		velocity.y += gravity * delta

	# 2. Cooldown do Ataque
	if attack_timer > 0:
		attack_timer -= delta

	# 3. Atualizar Alvo (Caso o player tenha morrido e renascido)
	if not player or not is_instance_valid(player):
		# Se o player renasceu, voltamos ao estado de busca
		if current_state == State.DEVOUR or current_state == State.SCATTER:
			_reset_to_idle()
		
		player = get_tree().get_first_node_in_group("player")
		if player:
			player.player_died.connect(_on_player_death)
		return

	# 4. Máquina de Estados
	_update_state_machine()
	
	# 5. Execução de Movimento
	move_and_slide()

func _update_state_machine():
	# Se estivermos em estados especiais (Devorar ou Espalhar), não checamos distância do player
	if current_state == State.DEVOUR or current_state == State.SCATTER:
		_execute_special_state()
		return

	# Lógica normal de busca/ataque
	var distance = global_position.distance_to(player.global_position)
	var estado_anterior = current_state 
	
	if distance <= attack_range:
		current_state = State.ATTACK
	elif distance <= detection_range:
		current_state = State.CHASE
	else:
		current_state = State.IDLE

	# Limpeza de emergência (se o player fugir durante o ataque)
	if estado_anterior == State.ATTACK and current_state != State.ATTACK:
		_force_stop_attack()

	# Execução dos estados normais
	match current_state:
		State.IDLE: _handle_idle(distance)
		State.CHASE: _handle_chase(distance)
		State.ATTACK: _handle_attack()

# --- Lógica de Morte e Novos Estados ---

func _on_player_death():
	# O player morreu! Salva a posição e muda para o modo devorar
	if is_instance_valid(player):
		death_position = player.global_position
	
	current_state = State.DEVOUR
	print("RAPTOR: O player morreu! Vou devorar a carcaça...")

func _execute_special_state():
	match current_state:
		State.DEVOUR: _handle_devour()
		State.SCATTER: _handle_scatter()

func _handle_devour():
	var distance_to_corpse = global_position.distance_to(death_position)
	
	if distance_to_corpse > devour_stop_distance:
		# Move em direção ao corpo
		var dir = sign(death_position.x - global_position.x)
		velocity.x = dir * devour_speed
		_face_direction(dir)
		if anim_player.current_animation != "run": anim_player.play("run")
	else:
		# Chegou no corpo! Começa a comer
		velocity.x = move_toward(velocity.x, 0, chase_speed)
		if not is_attacking: # Usamos is_attacking como flag de "está comendo"
			_start_devour_animation()

func _start_devour_animation():
	is_attacking = true
	if anim_player.has_animation("devour"):
		anim_player.play("devour")
	else:
		print("AVISO: Animação 'devour' não encontrada! Usando idle.")
		anim_player.play("idle")
		
	await anim_player.animation_finished
	
	# Terminou de comer, agora corre para o lado!
	is_attacking = false
	_start_scatter()

func _start_scatter():
	current_state = State.SCATTER
	scatter_timer = scatter_duration
	# Escolhe uma direção aleatória (esquerda ou direita)
	scatter_direction = Vector2(randf_range(-1, 1), 0).normalized()
	if scatter_direction.x == 0: scatter_direction.x = 1 # Garante que não seja zero
	
	print("RAPTOR: Comido! Correndo para o lado.")

func _handle_scatter():
	# Corre na direção aleatória
	velocity.x = scatter_direction.x * scatter_speed
	_face_direction(scatter_direction.x)
	
	if anim_player.current_animation != "run":
		anim_player.play("run")
	
	# Timer para voltar ao normal
	scatter_timer -= get_physics_process_delta_time()
	if scatter_timer <= 0:
		_reset_to_idle()

func _reset_to_idle():
	current_state = State.IDLE
	velocity.x = 0
	print("RAPTOR: Voltou ao estado de caça.")

# --- Comportamentos Normais (Existentes) ---

func _handle_idle(distance: float):
	velocity.x = move_toward(velocity.x, 0, chase_speed)
	_face_player()
	if anim_player.current_animation != "idle": anim_player.play("idle")

func _handle_chase(distance: float):
	var direction = sign(player.global_position.x - global_position.x)
	velocity.x = direction * chase_speed
	_face_player()
	if anim_player.current_animation != "run": anim_player.play("run")

func _handle_attack():
	velocity.x = move_toward(velocity.x, 0, chase_speed)
	_face_player()
	if attack_timer <= 0 and not is_attacking:
		_perform_bite()

func _perform_bite():
	is_attacking = true
	attack_timer = attack_cooldown
	anim_player.play("bite")
	await anim_player.animation_finished
	is_attacking = false

# --- Utilitários ---

func _force_stop_attack():
	is_attacking = false
	var caminho_hitbox = "MainScaleNode/Skeleton2D/torso/neck/head_up/head_low/Hitbox"
	if has_node(caminho_hitbox):
		get_node(caminho_hitbox).desligar_ataque()

func _face_player():
	if not player: return
	_face_direction(sign(player.global_position.x - global_position.x))

func _face_direction(dir: float):
	if dir != 0:
		var target_scale = abs(main_scale_node.scale.x) * dir
		if main_scale_node.scale.x != target_scale:
			main_scale_node.scale.x = target_scale

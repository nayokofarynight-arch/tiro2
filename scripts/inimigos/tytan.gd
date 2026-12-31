extends "res://scripts/raptor.gd" # Certifique-se que o caminho está correto

# --- Sobrescrevendo configurações para o T-Rex ---
func _ready():
	# Chama o _ready do Raptor primeiro para configurar o player e hitboxes
	super._ready()
	
	# Ajustes de "Peso" (Tytan é lento mas poderoso)
	chase_speed = 110.0       # Muito mais lento que o Raptor
	devour_speed = 40.0       # Quase uma marcha lenta
	scatter_speed = 200.0     # Ele não "foge", ele apenas se afasta
	attack_cooldown = 3.5     # Ataques mais lentos e pesados
	damage = 50               # Muito mais dano que o Raptor
	
	# Ajuste de distância para um animal gigante
	attack_range = 180.0      # Ele alcança mais longe com a cabeça
	detection_range = 700.0   # Ele vê o player de muito longe
	
	print("TYTAN: Modo T-Rex ativado. Peso e poder aumentados.")

# --- Novo Comportamento: Ataque de Pisada (Opcional) ---
# Se você quiser que ele tenha um ataque diferente além da mordida
func _perform_heavy_attack():
	is_attacking = true
	attack_timer = attack_cooldown
	anim_player.play("stomp") # Você precisará criar essa animação
	await anim_player.animation_finished
	is_attacking = false

# Sobrescrevendo o handle_attack para dar mais peso
func _handle_attack():
	velocity.x = move_toward(velocity.x, 0, chase_speed)
	_face_player()
	
	# O T-Rex só ataca se estiver bem perto ou se o cooldown permitir
	if attack_timer <= 0 and not is_attacking:
		_perform_bite() # Pode ser a mordida, mas a animação será diferente

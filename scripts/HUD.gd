extends Control

var player: CharacterBody2D

# Configurações da Barra de Vida
@export_group("Configurações da Vida")
@export var hp_bar_pos: Vector2 = Vector2(20, 20)
@export var hp_bar_size: Vector2 = Vector2(250, 25)
@export var hp_bar_color: Color = Color.GREEN
@export var hp_bar_bg_color: Color = Color(0, 0, 0, 0.6)

func _ready():
	# Busca o player no grupo para que o HUD funcione
	player = get_tree().get_first_node_in_group("player")
	
	if player:
		# Conecta o sinal de vida
		player.health_changed.connect(_on_player_health_changed)
	else:
		print("AVISO: HUD não encontrou o player no grupo 'player'")

func _on_player_health_changed(_current, _max):
	queue_redraw()

func _process(_delta):
	# Redesenha o HUD a cada frame para atualizar munição e seleção de arma
	queue_redraw()

func _draw():
	if not player: 
		return
	
	# --- 1. DESENHO DA BARRA DE VIDA ---
	var hp_ratio = player.current_health / player.max_health
	
	draw_rect(Rect2(hp_bar_pos, hp_bar_size), hp_bar_bg_color)
	
	var fill_size = Vector2(hp_bar_size.x * hp_ratio, hp_bar_size.y)
	
	var current_hp_color = hp_bar_color
	if hp_ratio < 0.3:
		current_hp_color = Color.RED
	elif hp_ratio < 0.6:
		current_hp_color = Color.YELLOW
		
	draw_rect(Rect2(hp_bar_pos, fill_size), current_hp_color)
	
	var hp_text = "HP: " + str(clamp(player.current_health, 0, player.max_health)) + "/" + str(player.max_health)
	draw_string(ThemeDB.fallback_font, hp_bar_pos + Vector2(5, -5), hp_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)


	# --- 2. DESENHO DOS SLOTS DE ARMA ---
	var sw = get_viewport_rect().size.x
	var slot_w = 115
	var slot_h = 45
	var gap = 8
	var start_x = (sw - (slot_w + gap) * 9) / 2

	for i in range(9):
		var pos = Vector2(start_x + i * (slot_w + gap), 10)
		var is_sel = (i == player.current_slot)
		
		# Desenho do Fundo do Slot
		draw_rect(Rect2(pos, Vector2(slot_w, slot_h)), Color(0, 0, 0, 0.6))
		if is_sel:
			draw_rect(Rect2(pos, Vector2(slot_w, slot_h)), Color.YELLOW, false, 2.0)
		
		if i < player.inventory.size():
			var data: WeaponData = player.inventory[i]
			if data == null: continue

			var b_type = data.bullet_type
			var ammo = player.ammo_pools.get(b_type, 0)
			
			# --- CORREÇÃO AQUI: Mudado de initial_ammo para pick_up_ammo ---
			# Mantemos a lógica de que se o valor for -1, a munição é infinita
			var is_infinite = (data.pick_up_ammo == -1)
			var ammo_txt = "INF" if is_infinite else str(ammo)
			var ammo_color = Color.YELLOW if (ammo > 0 or is_infinite) else Color.RED
			
			draw_string(ThemeDB.fallback_font, pos + Vector2(5, 18), data.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 11)
			draw_string(ThemeDB.fallback_font, pos + Vector2(5, 38), "AMMO: " + ammo_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, ammo_color)
		else:
			# Slot vazio
			draw_string(ThemeDB.fallback_font, pos + Vector2(slot_w/2 - 5, 28), "-", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1,1,1,0.2))

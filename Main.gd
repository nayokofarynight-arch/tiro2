extends Node2D

const WEAPONS_PATH = "res://weapons/"
# CAMINHO PARA A SUA CENA DO PLAYER
const PLAYER_SCENE_PATH = "res://cenas/player.tscn" 

func _ready():
	# setup_world() # Descomente se quiser o chão automático
	
	# 1. Instanciar Player através da CENA
	var player_scene = load(PLAYER_SCENE_PATH)
	if player_scene:
		var player = player_scene.instantiate()
		player.name = "Player"
		player.add_to_group("player")
		player.position = Vector2(576, 400)
		add_child(player)
		
		# 2. Carrega os Resources (.tres) para o player
		load_weapons_from_folder(player)
		
		# 3. Setup do HUD
		setup_hud(player)
	else:
		print("ERRO CRÍTICO: A cena do Player não foi encontrada em: ", PLAYER_SCENE_PATH)

func setup_hud(player):
	var canvas = CanvasLayer.new()
	add_child(canvas)
	var hud = Control.new()
	if FileAccess.file_exists("res://scripts/HUD.gd"):
		hud.set_script(load("res://scripts/HUD.gd"))
		hud.player = player
		canvas.add_child(hud)
	else:
		print("Aviso: Script do HUD não encontrado.")

# --- FUNÇÃO CORRIGIDA PARA O NOVO SISTEMA ---
func load_weapons_from_folder(player):
	var dir = DirAccess.open(WEAPONS_PATH)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		
		while file_name != "":
			# 1. Agora procuramos por arquivos .tres (Resources)
			if !dir.current_is_dir() and file_name.ends_with(".tres"):
				var full_path = WEAPONS_PATH + file_name
				
				# 2. Carregamos o arquivo diretamente
				var weapon_res = load(full_path)
				
				# 3. Verificamos se o que carregamos é realmente um WeaponData
				if weapon_res is WeaponData:
					player.receive_weapon_data(weapon_res)
					print("Arma carregada com sucesso: ", weapon_res.name)
				else:
					print("Aviso: O arquivo ", file_name, " não é um recurso do tipo WeaponData.")
					
			file_name = dir.get_next()
	else:
		print("Erro: A pasta res://weapons/ não foi encontrada!")

# A função load_json_file foi removida pois não é mais necessária

func setup_world():
	var floor_node = StaticBody2D.new()
	floor_node.position = Vector2(576, 550)
	add_child(floor_node)
	var col = CollisionShape2D.new()
	col.shape = RectangleShape2D.new()
	col.shape.size = Vector2(2000, 100)
	floor_node.add_child(col)
	var visual = Node2D.new()
	if FileAccess.file_exists("res://scripts/FloorScript.gd"):
		visual.set_script(load("res://scripts/FloorScript.gd"))
	floor_node.add_child(visual)

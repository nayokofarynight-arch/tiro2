extends Node2D

var parts = {}
var sprite_scale: float = 0.5 # Aumentei um pouco para facilitar a visualização
var hips_height: float = -450.0

func _ready():
	# Centraliza o personagem na tela
	self.position = get_viewport_rect().size / 2
	self.position.y += 200 # Ajuste para o pé ficar próximo ao centro
	
	setup_skeleton()
	_criar_interface_de_edicao()

func setup_skeleton():
	# Limpar partes antigas para não duplicar no editor
	var bicep_width = 30.0  # Ajuste para metade da largura do seu bicep
	var forearm_width = 60.0 # Ajuste para metade da largura do seu antebraço
	var arm_length = 80.0    # O quanto o antebraço se afasta do ombro
	
	var coxa_altura = 173.0 # Altura de coxa.png
	var canela_altura = 263.0 # Altura de canela.png
		
	# 1. Limpar
	for child in get_children(): 
		if child is Node2D and child.name == "MainScaleNode": child.queue_free()
	
	# 2. Criar Hierarquia
	var main = Node2D.new(); main.name = "MainScaleNode"; main.scale = Vector2(sprite_scale, sprite_scale); add_child(main)
	var hips = Node2D.new(); hips.name = "Hips"; hips.position.y = hips_height; main.add_child(hips)
	var coxa_offset_para_topo = Vector2(0, 60)
	var canela_offset_para_topo = Vector2(0, 107) # Mantive para consistência se você quiser que o pivô da canela seja o topo da canela
	var coxa_pos_relativa_hips_x = 0  # Ajuste conforme necessário para mover para os lados
	var coxa_pos_relativa_hips_y = 80  # Ajuste conforme necessário para mover para cima/baixo do Hips
	# 3. Montagem
	parts["leg_b_up"]  = create_part("LegBUp", hips, "res://sprites/player/coxa.png", Vector2(coxa_pos_relativa_hips_x, coxa_pos_relativa_hips_y), coxa_offset_para_topo, 2)
	parts["leg_b_low"] = create_part("LegBLow", parts["leg_b_up"], "res://sprites/player/canela.png", Vector2(10, coxa_altura), canela_offset_para_topo, 2)
	parts["torso"]     = create_part("Torso", hips, "res://sprites/player/torso.png", Vector2(0, 0), Vector2(0, -50), 0)
	parts["head"]      = create_part("Head", parts["torso"], "res://sprites/player/cabeca.png", Vector2(-10, -200), Vector2(0, -50), 1)
	parts["arm_b_up"]  = create_part("ArmBUp", parts["torso"], "res://sprites/player/biceps.png", Vector2(-20, -140), Vector2(30, 0), -3)
	parts["arm_b_low"] = create_part("ArmBLow", parts["arm_b_up"], "res://sprites/player/antebreco.png", Vector2(80, 0), Vector2(60, 0), -3)
	parts["leg_f_up"]  = create_part("LegFUp", hips, "res://sprites/player/coxa.png", Vector2(coxa_pos_relativa_hips_x, coxa_pos_relativa_hips_y), coxa_offset_para_topo, 2)
	parts["leg_f_low"] = create_part("LegFLow", parts["leg_f_up"], "res://sprites/player/canela.png", Vector2(10, coxa_altura), canela_offset_para_topo, 2)
	parts["arm_f_up"]  = create_part("ArmFUp", parts["torso"], "res://sprites/player/biceps.png", Vector2(-20, -140), Vector2(bicep_width, 0), 3)
	parts["arm_f_low"] = create_part("ArmFLow", parts["arm_f_up"], "res://sprites/player/antebreco.png", Vector2(arm_length, 0), Vector2(forearm_width, 0), 5)
	
	print("Esqueleto montado. Partes encontradas: ", parts.keys())

func create_part(p_name, parent, path, pos, offset, z):
	var pivot = Node2D.new(); pivot.name = p_name; pivot.position = pos; parent.add_child(pivot)
	var sprite = Sprite2D.new()
	
	if FileAccess.file_exists(path):
		sprite.texture = load(path)
	else:
		push_error("IMAGEM NÃO ENCONTRADA: " + path)
		# Cria um retângulo colorido como placeholder se a imagem falhar
		var rect = ColorRect.new()
		rect.size = Vector2(50, 50)
		rect.position = -rect.size / 2
		pivot.add_child(rect)
		
	sprite.offset = offset; sprite.z_index = z; sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pivot.add_child(sprite); return pivot

func _criar_interface_de_edicao():
	var canvas = CanvasLayer.new(); add_child(canvas)
	var scroll = ScrollContainer.new(); scroll.custom_minimum_size = Vector2(300, 600); canvas.add_child(scroll)
	var vbox = VBoxContainer.new(); scroll.add_child(vbox)
	
	for p_name in parts.keys():
		var lbl = Label.new(); lbl.text = p_name; vbox.add_child(lbl)
		var slider = HSlider.new()
		slider.min_value = -PI; slider.max_value = PI; slider.step = 0.01
		slider.value = parts[p_name].rotation
		slider.value_changed.connect(func(v): parts[p_name].rotation = v)
		vbox.add_child(slider)

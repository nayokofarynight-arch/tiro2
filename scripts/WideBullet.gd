extends Area2D
var direction = Vector2.RIGHT
var speed = 500.0

func _ready():
	# Colisão bem alta e fina
	var col = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = Vector2(20, 150) # Cobre quase a tela toda na vertical
	col.shape = shape
	add_child(col)
	
	await get_tree().create_timer(1.2).timeout
	queue_free()

func _physics_process(delta):
	position += direction * speed * delta

func _draw():
	# Desenha a barra de energia roxa
	draw_rect(Rect2(-5, -75, 10, 150), Color(0.7, 0, 1, 0.8))
	# Brilho central
	draw_rect(Rect2(-2, -75, 4, 150), Color.WHITE)
extends Area2D
var direction = Vector2.RIGHT
var speed = 0.0 # Fica parado junto ao player
var lifetime = 0.15

func _ready():
	# Colisão larga para o corte
	var col = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = Vector2(60, 80)
	col.shape = shape
	add_child(col)
	
	await get_tree().create_timer(lifetime).timeout
	queue_free()

func _draw():
	# Desenha o arco do sabre
	draw_arc(Vector2.ZERO, 40, -PI/2, PI/2, 10, Color(0, 1, 0.4, 0.8), 5.0)
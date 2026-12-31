extends Area2D
var direction = Vector2.RIGHT
var speed = 600.0

func _ready():
	var col = CollisionShape2D.new()
	var shape = CapsuleShape2D.new()
	shape.radius = 20.0
	shape.height = 120.0
	col.shape = shape
	add_child(col)
	
	await get_tree().create_timer(1.0).timeout
	queue_free()

func _physics_process(delta):
	position += direction * speed * delta

func _draw():
	# Desenha a meia-lua energética
	draw_arc(Vector2.ZERO, 50, -PI/1.5, PI/1.5, 12, Color.CYAN, 8.0)
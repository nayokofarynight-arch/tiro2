extends Area2D
var speed = 500.0
var direction = Vector2.RIGHT
var velocity = Vector2.ZERO

func _ready():
	velocity = direction * speed
	velocity.y -= 200 # Arco inicial para cima

func _physics_process(delta):
	velocity.y += 1200 * delta # Gravidade da granada
	position += velocity * delta
	rotation += 10 * delta # Gira no ar

func _draw():
	draw_rect(Rect2(-4, -4, 8, 8), Color.DARK_SLATE_GRAY)

# Ao colidir (precisa conectar o sinal body_entered no script de criação)
func explode():
	# Lógica de explosão aqui (dano em área)
	queue_free()
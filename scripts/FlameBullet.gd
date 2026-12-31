extends Area2D
var speed = 300.0
var direction = Vector2.RIGHT
var color = Color(1, 0.5, 0, 1) # Laranja
var lifetime = 0.5

func _ready():
	var tween = create_tween()
	# O fogo cresce de tamanho e fica transparente
	tween.tween_property(self, "scale", Vector2(4, 4), lifetime)
	tween.parallel().tween_property(self, "modulate:a", 0.0, lifetime)
	await tween.finished
	queue_free()

func _physics_process(delta):
	position += direction * speed * delta

func _draw():
	draw_circle(Vector2.ZERO, 6, color)
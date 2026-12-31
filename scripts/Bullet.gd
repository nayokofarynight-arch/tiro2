extends Area2D
class_name BulletScript # Recomendo usar letra maiúscula para class_name

var speed := 800.0
var direction := Vector2.RIGHT

# MUDANÇA AQUI: De String para Texture2D
var bullet_texture: Texture2D 
var bullet_size := Vector2(8, 8)

func setup(data: Dictionary):
	# Agora recebemos o objeto da textura diretamente
	direction = data.get("direction", Vector2.RIGHT)
	speed = data.get("speed", 800.0)
	bullet_texture = data.get("sprite", null) # Recebe o objeto Texture2D
	
	# Como o bullet_size no Resource já é Vector2, 
	# não precisamos mais converter de Array [x, y]
	bullet_size = data.get("size", Vector2(8, 8))

func _ready():
	# Sprite
	if bullet_texture != null:
		var spr = Sprite2D.new()
		spr.texture = bullet_texture # NÃO PRECISA DE load(), já é a textura!
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(spr)

	# Colisão
	var col = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = bullet_size
	col.shape = shape
	add_child(col)

	# 🔥 Rotação correta baseada na direção
	rotation = direction.angle()

	# 🔥 Tempo de vida
	await get_tree().create_timer(1.5).timeout
	queue_free()

func _physics_process(delta):
	global_position += direction * speed * delta

func _on_body_entered(body):
	if body.has_method("take_damage"):
		body.take_damage(1)
	queue_free()

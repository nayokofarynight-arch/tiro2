extends Node2D

func _draw():
	# Desenha um retângulo verde para o chão
	draw_rect(Rect2(-1000, -50, 2000, 100), Color.DARK_GREEN)

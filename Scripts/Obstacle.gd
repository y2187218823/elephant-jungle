extends StaticBody2D
class_name Obstacle

enum ObstacleType { TREE, ROCK }
var type: ObstacleType = ObstacleType.TREE
var forced_type: int = -1

func _ready() -> void:
	y_sort_enabled = true
	if forced_type != -1:
		type = forced_type as ObstacleType
	else:
		type = ObstacleType.TREE if randf() < 0.6 else ObstacleType.ROCK

	# Add collision shape
	var shape = CollisionShape2D.new()
	var circle = CircleShape2D.new()
	circle.radius = 20.0 if type == ObstacleType.TREE else 13.0
	shape.shape = circle
	add_child(shape)
	
	# Add to obstacles group
	add_to_group("obstacles")
	
	queue_redraw()

func _draw() -> void:
	match type:
		ObstacleType.TREE:
			_draw_tree()
		ObstacleType.ROCK:
			_draw_rock()

func _draw_tree() -> void:
	# Ground shadow
	draw_circle(Vector2(6, 18), 30, Color(0, 0, 0, 0.15))
	# Brown trunk
	draw_rect(Rect2(-5, 2, 10, 18), Color(0.40, 0.24, 0.10))
	# Dark outer canopy ring
	draw_circle(Vector2(0, -10), 28, Color(0.07, 0.26, 0.09))
	# Mid-green canopy
	draw_circle(Vector2(-5, -16), 20, Color(0.13, 0.40, 0.14))
	# Bright primary cluster
	draw_circle(Vector2(6, -20), 15, Color(0.20, 0.55, 0.18))
	# Sun-lit highlight
	draw_circle(Vector2(10, -25), 8, Color(0.34, 0.70, 0.26))
	# Tiny sparkle
	draw_circle(Vector2(14, -28), 4, Color(0.50, 0.85, 0.38))

func _draw_rock() -> void:
	# Ground shadow
	draw_circle(Vector2(4, 10), 17, Color(0, 0, 0, 0.18))
	# Main rock body
	draw_circle(Vector2(0, 2), 15, Color(0.50, 0.48, 0.44))
	# Rock mid-face
	draw_circle(Vector2(-2, 0), 10, Color(0.63, 0.60, 0.56))
	# Rock highlight
	draw_circle(Vector2(-5, -4), 5, Color(0.76, 0.74, 0.71))
	# Tiny bright spot
	draw_circle(Vector2(-6, -6), 2, Color(0.88, 0.87, 0.85))

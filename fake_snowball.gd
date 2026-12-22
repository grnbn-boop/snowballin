class_name snowbuild
extends Node2D

var radius: float

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color.WHITE, true, -1.0, false)
	pass

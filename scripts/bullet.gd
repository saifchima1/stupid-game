class_name bullet extends Node2D

@export var speed := 10000
@onready var origin := global_position

func _physics_process(delta: float) -> void:
	position += transform.x * speed*delta

	if global_position.distance_to(origin) >= 1500:
		queue_free()

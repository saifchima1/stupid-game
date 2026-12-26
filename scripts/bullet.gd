class_name Bullet extends Node2D

@export var speed := 5000
var damage := 25

@onready var particle: GPUParticles2D = $"GPUParticles2D"
@onready var origin := global_position
@onready var raycast := $"RayCast2D"

var max_range := 5000

func collision_handler(delta: float):
	particle.reparent(get_tree().root)
	particle.activated = true
	queue_free()

func _physics_process(delta: float) -> void:
	var velocity := speed*delta
	position += velocity *transform.x
	raycast.target_position = Vector2(velocity,0.0)
	raycast.force_raycast_update()
	if raycast.is_colliding() && raycast.get_collider() && not raycast.get_collider().is_in_group("non_collision"):
		var collider = raycast.get_collider()
		if collider.is_in_group("hurtbox"):
			collider.get_node("../health").damage(damage)
		collision_handler(delta)

	if global_position.distance_to(origin) >= max_range:
		queue_free()

class_name enemy extends CharacterBody2D

@onready var health:Health = $"health"
@onready var death_particle:GPUParticles2D = $"DeathParticle"
@onready var death_sfx:AudioStreamPlayer2D = $"death_sfx"

const SPEED = 300.0
const JUMP_VELOCITY = -400.0


func death_handler():
	visible = false
	death_sfx.reparent(get_tree().root)
	death_sfx.play(0.2)
	death_particle.reparent(get_tree().root)
	death_particle.emitting = true
	queue_free()


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if health.health <= 0:
		death_handler()

	move_and_slide()

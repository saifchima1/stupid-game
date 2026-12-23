extends GPUParticles2D

@export var timer := 0.45

var activated := false:
	set(value):
		if activated == value:
			return
		else:
			activated = value
		if activated:
			set_physics_process(true)
			
func _physics_process(delta: float) -> void:
	if not activated:
		set_physics_process(false)
		return
	emitting = true
	if timer > 0.0:
		timer -= delta
	else:
		queue_free()
		

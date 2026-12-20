extends Camera2D


@onready var theplayer: Player = $".."
@onready var look_ahead: float = 0.3
@onready var follow_wieght: float = 8.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.


func _physics_process(delta: float) -> void:
	if not theplayer:
		pass
	if theplayer.velocity != Vector2.ZERO:
		var target := theplayer.velocity * look_ahead
		if theplayer.state.is_dashing:
			target /= theplayer.dash.DASH_SPEED
		offset = offset.lerp(target, delta*follow_wieght)
	else:
		offset = offset.lerp(Vector2.ZERO, delta*follow_wieght)

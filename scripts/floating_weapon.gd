class_name Floaties extends RigidBody2D

@export_enum("pistol","ak_47","XM1014") var weapon_name = "pistol"
@export var infinite := false

@onready var animation_player = $"AnimationPlayer"

func _ready() -> void:
	animation_player.play("floating")

var equiped := false
@export var timer := 3.0 
@export var forever := false

func _process(delta: float) -> void:
	if equiped && not infinite:
		queue_free()
	if not forever && timer <= 0.0:
		queue_free()
	if not forever && timer > 0.0:
		timer -= delta
	#an other lazy alias sheeeesh
	if weapon_name == "gun":
		weapon_name = "pistol"

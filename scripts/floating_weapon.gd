class_name Floaties extends RigidBody2D

@export_enum("pistol") var weapon_name = "pistol"

@onready var animation_player = $"AnimationPlayer"

func _ready() -> void:
	var texture = load("res://images/weapons/"+weapon_name+".png")
	var sprite := $"weapon_sprite" as Sprite2D
	if sprite.texture != texture:
		sprite.texture = texture
		print(sprite.texture)
	
	animation_player.play("floating")

var equiped := false
@export var timer := 3.0 
@export var forever := false

func _process(delta: float) -> void:
	if equiped:
		queue_free()
	if not forever && timer <= 0.0:
		queue_free()
	if not forever && timer > 0.0:
		timer -= delta
	#an other lazy alias sheeeesh
	if weapon_name == "gun":
		weapon_name = "pistol"

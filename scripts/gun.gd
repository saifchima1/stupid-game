class_name gun extends "res://scripts/weapon.gd"

const thebullet = preload("res://scenes/bullet.tscn")


func _init() -> void:
	thename = "gun"
	theclass = "projectile"
	stats = {
		"damage" = 10,
		"firerate" = 3,#rpm
		"spray" = 0.01,
		"spread" = 0,
		"magazin cap" = 20,
		"reload time" = 2.3,#secs
	}

var debunce := 0.0

func _physics_process(delta: float) -> void:
	print(scale.x,", ",rotation_degrees)
	if debunce > 0.0:
		debunce -= delta
func fire() -> void:
	#handles cool down
	if debunce > 0.0:
		return
	#handles spawning bullets
	debunce = 1.0/stats["firerate"]
	var bullet_inst:bullet = thebullet.instantiate()
	get_tree().root.add_child(bullet_inst)
	bullet_inst.global_position = $"barrel".global_position
	#handles spray
	bullet_inst.global_rotation = global_rotation + randf_range(-stats["spray"],stats["spray"])

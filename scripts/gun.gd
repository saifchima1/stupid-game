class_name Gun extends "res://scripts/Weapon.gd"

const thebullet = preload("res://scenes/bullets/bullet.tscn")

const vfx_dur := 0.1

var vfx_timer := 0.0

@onready var shot_vfx := $"shoot_vfx" as GPUParticles2D
const shot_sfx := "res://audio/weapons/gun.mp3"

@onready var mat := shot_vfx.process_material as ParticleProcessMaterial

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

func _physics_process(delta: float) -> void:
	if debounce > 0.0:
		debounce -= delta
	if vfx_timer > 0.0:
		vfx_timer -= delta
	if vfx_timer <= 0.0 && shot_vfx.emitting:
		shot_vfx.emitting = false

func fire() -> void:
	##handles cool down
	if debounce > 0.0:
		return
	##handles spawning bullets
	#handles vfx and sfx
	handle_vfx()

	handle_sfx()

	debounce = 1.0/stats["firerate"]
	var bullet_inst:Bullet = thebullet.instantiate()
	get_tree().root.add_child(bullet_inst)
	bullet_inst.global_position = $"barrel".global_position
	#handles spray
	bullet_inst.global_rotation = $"barrel".global_rotation + randf_range(-stats["spray"],stats["spray"])

func handle_vfx() -> void:
	shot_vfx.emitting = true
	vfx_timer = vfx_dur

func handle_sfx() -> void:
	var audioplayer := AudioStreamPlayer2D.new()
	add_child(audioplayer)

	audioplayer.stream = preload(shot_sfx)
	audioplayer.finished.connect(audioplayer.queue_free)
	audioplayer.play()

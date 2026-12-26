class_name Gun extends "res://scripts/Weapon.gd"

@export_enum("bullet","ak_47_bullet","gray_pellet") var bullet_type = "bullet"

var thebullet = null

const vfx_dur := 0.1

var vfx_timer := 0.0

@onready var shot_vfx := $"shoot_vfx" as GPUParticles2D
const shot_sfx := "res://audio/weapons/gun.mp3"
@onready var reload_sfx:AudioStreamPlayer2D = $"reload_sfx"

@onready var mat := shot_vfx.process_material as ParticleProcessMaterial

@export var max_range := 5000
@export var damage := 10.0
@export var fire_rate := 5
@export var magazine := 20
@export var reload_duration := 0.5
@export var spray := 1.0
@export var spread := 1.0


var ammo := 20

func _ready() -> void:
	thebullet = load("res://scenes/bullets/"+bullet_type+".tscn")
	thename = "gun"
	theclass = "projectile"
	stats = {
		"damage" = damage,
		"firerate" = fire_rate,#rpm
		"spray" = spray,
		"spread" = spread,
		"magazin cap" = magazine,
		"reload time" = reload_duration,#secs
		"range" = max_range,
	}
	ammo = magazine

var rot_padding := 0.0

func sync_anim()-> void:
	rotation += deg_to_rad(rot_padding)


func reload_handler(delta:float)->void :
	if not reload_time:
		return
	var weight:float  = ((360.0*max(1,roundi(stats["reload time"]))) / stats["reload time"]) * delta
	rot_padding = move_toward(abs(rot_padding)*scale.x,360*scale.x*max(1,roundi(stats["reload time"])),weight)
	if abs(rot_padding) >= 360*max(1,roundi(stats["reload time"])):
		ammo = stats["magazin cap"]
		rot_padding = 0
		reload_time = false

func _physics_process(delta: float) -> void:
	reload_handler(delta)
	sync_anim()
	if debounce > 0.0:
		debounce -= delta
	if vfx_timer > 0.0:
		vfx_timer -= delta
	if vfx_timer <= 0.0 && shot_vfx.emitting:
		shot_vfx.emitting = false


var reload_time := false

func reload()-> void:
	reload_sfx.play()
	reload_time = true

func fire() -> bool:
	##handles cool down
	if debounce > 0.0 || reload_time:
		return false

	##handles empty ammo
	if ammo <= 0:
		reload()
		return false

	##handles spawning bullets
	#handles vfx and sfx
	handle_vfx()

	handle_sfx()

	ammo -= 1
	debounce = 1.0/stats["firerate"]
	for i in range(max(1,stats["spread"])):
		var bullet_inst:Bullet = thebullet.instantiate()
		get_tree().root.add_child(bullet_inst)
		bullet_inst.global_position = $"barrel".global_position
		bullet_inst.max_range = stats["range"]
		bullet_inst.damage = stats["damage"]
		#handles spray
		bullet_inst.global_rotation = $"barrel".global_rotation + deg_to_rad(randf_range(-stats["spray"],stats["spray"])) + deg_to_rad(randf_range(-stats["spread"], stats["spread"]))
	return true

func handle_vfx() -> void:
	var particles:GPUParticles2D = shot_vfx.duplicate(1)
	add_child(particles)

	particles.emitting = true
	particles.finished.connect(particles.queue_free)

func handle_sfx() -> void:
	var audioplayer := AudioStreamPlayer2D.new()
	add_child(audioplayer)

	audioplayer.stream = preload(shot_sfx)
	audioplayer.finished.connect(audioplayer.queue_free)
	audioplayer.play()

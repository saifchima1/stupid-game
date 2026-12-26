class_name enemy extends CharacterBody2D


@onready var player:CharacterBody2D = get_tree().root.get_node("main/player")

@onready var health:Health = $"health"
@onready var death_particle:GPUParticles2D = $"DeathParticle"
@onready var death_sfx:AudioStreamPlayer2D = $"death_sfx"
@onready var inventory:Node2D = $"weapon"
@onready var rayfront:RayCast2D = $"raycasts/front"
@onready var rayback:RayCast2D = $"raycasts/back"

@export_enum("gun","ak_47","XM1014") var weapon:String = "gun"

@export_range(0,100,1) var starting_hp := 100
@export var agressive := true
@export_range(0.0,1.0,0.01) var agressiveness = 0.5

@export var SPEED:float = 100
const JUMP_VELOCITY = -400.0


func _ready():
	weapon_sync()
	health.health = starting_hp


func death_handler():
	visible = false
	death_sfx.reparent(get_tree().root)
	death_sfx.play(0.2)
	death_particle.reparent(get_tree().root)
	death_particle.emitting = true

	#drop his weapon
	if weapon == "gun":
		weapon = ""
	var floaty_src = load("res://scenes/weapons/floaties/floating_weapon_"+weapon+".tscn")
	var floaty:Floaties = floaty_src.instantiate()
	get_tree().root.add_child(floaty)
	floaty.global_position = global_position
	floaty.weapon_name = weapon
	floaty.apply_central_impulse(Vector2(0,-300))

	queue_free()


func weapon_sync() -> void:
	var switch = false
	if weapon == "":
		switch = true
	for weapon_child:Node2D in inventory.get_children():
		if weapon == weapon_child.name && not switch:
			switch = true
			continue
		else:
			weapon_child.queue_free()
	if not switch:
		var weaponsrc := load("res://scenes/weapons/"+weapon+".tscn")
		var weapon_inst:Weapon = weaponsrc.instantiate()

		inventory.add_child(weapon_inst)
		if weapon_inst.theclass == "projectile":	
			var raycast = RayCast2D.new()
			var barrel:Node2D = weapon_inst.get_node("barrel")
			barrel.add_child(raycast)
			raycast.hit_from_inside = true
			raycast.name = "raycast"
			raycast.global_position = barrel.global_position
		weapon_inst.z_index = 4
	inventory.get_node(weapon).scale.y = -$"mesh".scale.x
	inventory.get_node(weapon).rotation_degrees += 180


func rotate_enemy(dir: float):
	if dir > 0:
		$"mesh".scale.x = 1

	elif dir < 0:
		$"mesh".scale.x = -1


var cd = false
var shooting_time := 1.0
var debounce := 0.0


func shooting_handler(delta:float) -> void:
	var theweapon:Weapon = inventory.get_node(weapon)
	if not theweapon:
		return
	var raycast:RayCast2D = null

	var debounce_dur:float = 0.5 + 2.5*(1.0-agressiveness)

	if debounce > 0.0:
		debounce -= delta

	if theweapon.theclass == "projectile":
		raycast = theweapon.get_node("barrel/raycast")
	theweapon.global_position = global_position
	theweapon.scale.y = -$"mesh".scale.x

	if not player:
		return
	theweapon.look_at(player.global_position)

	var direction :=  global_position.x - player.global_position.x

	if direction >= 15:
		rotate_enemy(1)
	elif direction <= -15:
		rotate_enemy(-1)

	if raycast:
		raycast.target_position = raycast.to_local(player.global_position)
		raycast.force_raycast_update()
		if raycast.is_colliding() || not agressive:
			return

		if shooting_time > 0.0:
			theweapon.fire()
			shooting_time -= delta
		if shooting_time <= 0.0 && not cd:
			cd = true
			debounce = debounce_dur

		if debounce <= 0.0 && cd:
			cd = false
			shooting_time = 2


func get_max_jump_height(jump_speed: float, gravity: float) -> float:
	#we did somthing like this in physics
	return (jump_speed * jump_speed) / (2.0 * gravity)

func jump() -> void:
	if is_on_floor():
		velocity.y = JUMP_VELOCITY
		jump_attempts -= 1


const TOTAL_ATTEMPTS:int = 3
var jump_attempts:int = 0

func is_safetowalk(dir:int):
	var jump_hight := get_max_jump_height(JUMP_VELOCITY,get_gravity().y)
	rayfront.target_position.y = jump_hight
	rayback.target_position.y = jump_hight
	if dir < 0:
		if rayfront.is_colliding():
			return true
		else:
			return  false
	elif dir > 0:
		if rayback.is_colliding():
			return true
		else:
			return false

func chase(range:float,padding:float)-> void:
	var player_dir:float = -(global_position.x - player.global_position.x) / abs(global_position.x - player.global_position.x)
	var player_distance:float = abs(global_position.x - player.global_position.x)
	if player_distance > range + padding && is_safetowalk(player_dir as int):
		velocity.x = SPEED*player_dir
		if is_on_wall() && jump_attempts > 0:
			jump()
		elif not is_on_wall():
			jump_attempts = TOTAL_ATTEMPTS
	elif player_distance < range - padding && is_safetowalk(-player_dir as int):
		velocity.x = -SPEED*player_dir
		if is_on_wall()&& jump_attempts > 0:
			jump()
		elif not is_on_wall():
			jump_attempts = TOTAL_ATTEMPTS
	else:
		velocity.x = move_toward(velocity.x,0,SPEED)

func enemy_ai():
	var theweapon:Weapon = inventory.get_node(weapon)
	if not theweapon:
		return

	if theweapon.theclass == "projectile":
		chase(100+(200*(1.0-agressiveness)),10)
	else:
		chase(10,5)

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if health.health <= 0:
		death_handler()
	
	#weapon handler
	if player:
		shooting_handler(delta)
		enemy_ai()
	else:
		velocity.x = 0

	move_and_slide()

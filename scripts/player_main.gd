extends CharacterBody2D

class_name player

#the player stats
@export var MAXSPEED = 175.0
@export var JUMP_VELOCITY = -400
@export var BASE_ACCELERATION = 25.0
var maxspeed = 175.0
const SPEED_DEPT = 35
const AIR_DEPT = 2.5
var acceleration = BASE_ACCELERATION
var BASE_GRAVITY: Vector2

class player_state:
	var is_wallrunning: bool
	var is_wallgriping: bool
	var is_wallkicking: bool
	var is_dashing: bool
	var is_sliding: bool
	var is_vaulting: bool
var state:player_state = player_state.new()

func rotate_player(dir:float):
	if dir >= 0:
		$"rootsprite".scale.x = 1
		raycast.rotation_degrees = 0
		raycast.position.x = 25
	else:
		$"rootsprite".scale.x = -1
		raycast.rotation_degrees = 180
		raycast.position.x = -25

var gravity:Vector2

class player_stance:
	var standmesh: float
	var standcoll: float
	var standsp: float

	const CROUCH_SCALE = 1.35
	var crouchmesh: float
	var crouchcoll: float
	var crouchsp: float
var stance:player_stance = player_stance.new()

class player_slide:
	@export var SLIDEDASH_DURATION:float = 0.25
	var slidedash_dir:Vector2
	var slidedash_time:float = 0
var slide := player_slide.new()	

func slidedash_init(x_velocity:float, condition:bool,slide_ref:player_slide) ->void:
	if condition:
		slide_ref.slidedash_dir = Vector2(x_velocity+x_velocity * (40.0/100.0),JUMP_VELOCITY/1.75)
		slide_ref.slidedash_time = slide_ref.SLIDEDASH_DURATION
		state.is_sliding = true
		state.is_dashing = false
		Input.action_release("down")

func slidedash(delta:float,slide_ref:player_slide)-> void:
	if slide_ref.slidedash_time > 0.0:
		velocity = slide_ref.slidedash_dir
		slide_ref.slidedash_time -= delta

var sprint = false

class player_dash:
	@export var DASH_DURATION = 0.2
	@export var DASH_SPEED = 450
	var dash_time = 0.0
	var dash_dir = Vector2.ZERO
	var dashing_left = 1
var dash := player_dash.new()	

func dashing(delta: float,direction: float, uprection: float,dash_ref:player_dash)->void:
		if Input.is_action_just_pressed("dash") && dash_ref.dash_time <= 0.0 && (direction || uprection) && dash_ref.dashing_left > 0:
			$"fart".emitting = true
			$"audio/fartsfx".play()
			dash_ref.dash_time -= 1
			dash_ref.dash_time = dash_ref.DASH_DURATION
			state.is_dashing = true
			
		if dash_ref.dash_time > 0.0 && state.is_dashing:
			dash_ref.dash_dir = Vector2(direction,uprection).normalized()
			velocity = dash_ref.dash_dir * dash_ref.DASH_SPEED
			dash_ref.dash_time -= delta
			move_and_slide()
			return
		else:
			$"fart".emitting = false
			state.is_dashing = false
			dash_ref.dash_time = 0

class player_wallrun:
	const WALLRUN_DOWNRES: float = 2
	var canwallrun = false
	var wallrunning_left = 1
var wallrun := player_wallrun.new()

class player_wallkick:
	var wallkick_time = 0.0
	var wallkick_dir = Vector2.ZERO
	const WALLKICK_DURATION = 0.25
	const WALLKICK_SPEED = 450
var wallkick := player_wallkick.new()

func wallkicking(delta:float,direction:float,condition:bool,wallkick_ref:player_wallkick)->void:
	if condition:
		rotate_player(direction)
		animation_player.play("wall_kick")
		wallkick_ref.wallkick_dir = Vector2(wallkick_ref.WALLKICK_SPEED/1.5*direction,JUMP_VELOCITY/1.45)
		wallkick_ref.wallkick_time = wallkick_ref.WALLKICK_DURATION
		state.is_dashing = false
		
	if wallkick_ref.wallkick_time > 0.0 :
		velocity = wallkick_ref.wallkick_dir
		wallkick_ref.wallkick_time -= delta
		move_and_slide()
		return


class player_vault:
	const VAULTING_DURATION= 0.35
	var vaulttime = 0.0
	var vaultdir = Vector2.ZERO
	var canvault = false
	var vaultcd = false
var vault := player_vault.new()

@onready var raycast:ShapeCast2D = $"ShapeCast2D"

class player_slowmo:
	const SLOWMO_DURATION: float = 1.45
	const SLOWMO_COOLDOWN:float = 3
	const SLOWMO_SCALE:float = 0.3
	var slowmo_dur = 0.0
	var slowmo_cd = 0.0
	var isslowmo = false
var slowmo := player_slowmo.new()

@onready var health: Health = $health
@onready var animation_player: AnimationPlayer = $rootsprite/AnimationPlayer
@onready var burp: AudioStreamPlayer2D = $audio/burp


var initialize = true

var obstacle: StaticBody2D 


func _physics_process(delta: float) -> void:
	basic_movement(delta)

func basic_movement(delta:float) -> void:
	if initialize:
		gravity = get_gravity()
		initialize = false
		stance.standcoll = $"CollisionShape2D".scale.y
		stance.crouchcoll = $"CollisionShape2D".scale.y/ stance.CROUCH_SCALE
		stance.standsp = $"rootsprite/Skeleton2D/headbone/head".scale.y
		stance.crouchsp = $"rootsprite/Skeleton2D/headbone/head".scale.y/ stance.CROUCH_SCALE
	
	if raycast.is_colliding() && raycast.get_collider(0).is_in_group("vault"):
		vault.canvault = true
	else:
		vault.canvault = false
	
	# Add the gravity.
	
#vaulting handle
	if not vault.vaultcd && vault.canvault && Input.is_action_just_pressed("jump"):
		obstacle = raycast.get_collider(0).get_parent()
		obstacle.set_collision_layer_value(1,false)
		animation_player.play("vault")
		vault.vaultcd = true
		vault.vaulttime = vault.VAULTING_DURATION
		var front = cos(raycast.rotation)*(abs(velocity.x)+100)
		vault.vaultdir = Vector2(front, JUMP_VELOCITY/2.75)
	if vault.vaulttime > 0.0:
		vault.vaulttime -= delta
		velocity = vault.vaultdir
		state.is_dashing = false
		move_and_slide()
		return
	elif vault.vaulttime <= 0.0 && vault.vaultcd:
		animation_player.play("RESET")
		vault.vaultcd = false
		obstacle.set_collision_layer_value(1,true)
		if Input.is_action_pressed("jump"):
			slidedash_init(velocity.x,true,slide)
			move_and_slide()
			return
		
		
	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		Input.action_release("jump")
		
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("left", "right")
	var uprection := Input.get_axis("up", "down")
	
	# handle crouch
	if Input.is_action_just_pressed("down"):
		$CollisionShape2D.scale.y = stance.crouchcoll
		$"rootsprite/Skeleton2D/headbone/head".scale.y = stance.crouchsp
	if Input.is_action_just_released("down"):
		$CollisionShape2D.scale.y = stance.standcoll
		$"rootsprite/Skeleton2D/headbone/head".scale.y = stance.standsp
	#sliding handling
	if Input.is_action_pressed("down") && velocity.x != 0:
		if  is_on_floor():
			state.is_sliding = true
			animation_player.play("slide")
			velocity.x = move_toward(velocity.x,0.0,delta*125)

		slidedash_init(velocity.x, (Input.is_action_just_pressed("jump") && direction * velocity.x > 0 &&  is_on_floor()),slide)
	else:
		state.is_sliding = false
	slidedash(delta,slide)
	
	# dash handle
	dashing(delta,direction,uprection,dash)
	
	#wallrun handling
	if wallrun.canwallrun && wallrun.wallrunning_left > 0 && direction != 0 && not is_on_floor() && Input.is_action_pressed("jump"):
		animation_player.play("wall_run")
		gravity = get_gravity()/wallrun.WALLRUN_DOWNRES
		state.is_wallrunning = true
	elif state.is_wallrunning:
		state.is_wallrunning = false
		gravity = get_gravity()
		wallrun.wallrunning_left -= 1
		if Input.is_action_pressed("up"):
			wallkicking(delta,direction,true,wallkick)
	else:
		gravity = get_gravity()
		
	#wallgrip
	if is_on_wall() && not wallrun.canwallrun && not is_on_floor() && not vault.canvault:
		state.is_wallgriping = true
		rotate_player(-direction)
		animation_player.play("wall_grip")
		if velocity.y >= 0:
			gravity = get_gravity()/3.5
		else:
			gravity = get_gravity()
	else:
		state.is_wallgriping = false
	
	if not is_on_floor():
		velocity += gravity * delta
	else:
		wallrun.wallrunning_left = 1
		dash.dashing_left = 1
		
	
	#wallkick handling
	wallkicking(delta,-direction, is_on_wall() && not is_on_floor() && Input.is_action_just_pressed("jump") && direction && wallkick.wallkick_time <= 0.0 && not vault.canvault,wallkick)
	if wallkick.wallkick_time > 0:
		return
	
	#sprint handling
	if Input.is_action_just_pressed("sprint"):
		sprint = !sprint
		if sprint:
			maxspeed = MAXSPEED*2
			acceleration *= 1.25
		else:
			maxspeed = MAXSPEED
			acceleration = BASE_ACCELERATION
	
	#walking
	if direction and not state.is_sliding:
		var move = direction * acceleration
		rotate_player(direction)
		if not is_on_floor():
			move /= 1.75
		if abs(velocity.x) < maxspeed || abs(velocity.x + move) < abs(velocity.x):
			if abs(velocity.x + move) < abs(velocity.x):
				velocity.x = move_toward(velocity.x,0,SPEED_DEPT)
			velocity.x += move
	elif not state.is_sliding:
		if is_on_floor():
			velocity.x = move_toward(velocity.x,0,SPEED_DEPT)
		else:
			velocity.x = move_toward(velocity.x,0,AIR_DEPT)
	if not state.is_wallrunning && not state.is_wallgriping && not state.is_sliding:
		animation_player.play("RESET")
	move_and_slide()
	
	#handle slow motion
	if Input.is_action_just_pressed("slow mo"):
		if not slowmo.isslowmo && slowmo.slowmo_cd <= 0 && slowmo.slowmo_dur <= 0:
			burp.play(0.45)
			slowmo.isslowmo = true
			slowmo.slowmo_dur = slowmo.SLOWMO_DURATION
		elif  slowmo.isslowmo && slowmo.slowmo_dur > 0:
			Engine.time_scale = 1
			slowmo.isslowmo = false
			slowmo.slowmo_dur = 0
			slowmo.slowmo_cd = slowmo.SLOWMO_COOLDOWN
		else:
			print("slowmo cd:" ,slowmo.slowmo_cd)
	if slowmo.isslowmo && slowmo.slowmo_dur > 0 && slowmo.slowmo_cd <= 0:
		slowmo.slowmo_dur -= delta
		print("slowmo time:" ,slowmo.slowmo_dur)
		Engine.time_scale = slowmo.SLOWMO_SCALE
	elif slowmo.slowmo_dur <= 0 && slowmo.isslowmo:
		burp.stop()
		slowmo.slowmo_cd = slowmo.SLOWMO_COOLDOWN
		slowmo.isslowmo = false
		Engine.time_scale = 1
	if not slowmo.isslowmo && slowmo.slowmo_cd > 0:
		slowmo.slowmo_cd -= delta

func touched_wall(area: Area2D) -> void:
	if area.is_in_group("wallrun"):
		wallrun.canwallrun = true


func exited_wall(area: Area2D) -> void:
	if area.is_in_group("wallrun"):
		wallrun.canwallrun = false

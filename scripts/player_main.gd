class_name Player extends CharacterBody2D

@onready var skeleton_2d: Skeleton2D = $rootsprite/Skeleton2D

#the player stats
@export var MAXSPEED := 175.0
@export var JUMP_VELOCITY := -350.0
@export var BASE_ACCELERATION := 25.0
var maxspeed := 175.0
const SPEED_DEPT = 35
const AIR_DEPT = 2.5
var acceleration := BASE_ACCELERATION
var BASE_GRAVITY: Vector2

class player_input:
	var direction: Vector2
	var dash: bool
	var jump: bool
	var slowmo: bool
var input: player_input = player_input.new()

class player_state:
	var onfloor: bool
	var is_wallrunning: bool
	var is_wallgriping: bool
	var is_wallkicking: bool
	var is_dashing: bool
	var is_slidedashing: bool
	var is_aiming: bool
	var is_sliding: bool
	var is_vaulting: bool
	var sprint: bool
var state:player_state = player_state.new()

func rotate_player(dir:float) -> void:
	if dir > 0:
		$"rootsprite".scale.x = 1
		raycast.rotation_degrees = 0
		raycast.position.x = 25
	elif dir < 0:
		$"rootsprite".scale.x = -1
		raycast.rotation_degrees = 180
		raycast.position.x = -25

	$"inventory".gunplayer_dir = -$"rootsprite".scale.x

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

func slidedash(x_velocity:float, condition:bool,slide_ref:player_slide,delta: float) ->void:
	if condition:
		slide_ref.slidedash_dir = Vector2(x_velocity+x_velocity * (40.0/100.0),JUMP_VELOCITY/1.75)
		slide_ref.slidedash_time = slide_ref.SLIDEDASH_DURATION
		state.is_slidedashing = true
		state.is_dashing = false
		Input.action_release("down")

	if slide_ref.slidedash_time > 0.0:
		velocity = slide_ref.slidedash_dir
		slide_ref.slidedash_time -= delta
	else:
		state.is_slidedashing = false

class player_dash:
	@export var DASH_DURATION := 0.2
	@export var DASH_SPEED := 475.0
	var dash_time := 0.0
	var dash_dir := Vector2.ZERO
	var dashing_left := 1
var dash := player_dash.new()	

func dashing(delta: float,direction: float, uprection: float,dash_ref:player_dash)->void:
		if Input.is_action_just_pressed("dash") && dash_ref.dash_time <= 0.0 && (direction || uprection) && dash_ref.dashing_left > 0:
			$"particles/fart".emitting = true
			$"audio/fartsfx".play()
			dash_ref.dashing_left -= 1
			dash_ref.dash_time = dash_ref.DASH_DURATION
			state.is_dashing = true
			
		if dash_ref.dash_time > 0.0 && state.is_dashing:
			dash_ref.dash_dir = Vector2(direction,uprection).normalized()
			velocity = dash_ref.dash_dir * dash_ref.DASH_SPEED
			dash_ref.dash_time -= delta
		else:
			$"particles/fart".emitting = false
			state.is_dashing = false
			dash_ref.dash_time = 0

class player_wallrun:
	const WALLRUN_DOWNRES: float = 2
	var canwallrun = false
	var wallrunning_left = 1
var wallrun := player_wallrun.new()

class player_wallkick:
	var canwallkick: bool
	var wallkick_time = 0.0
	var wallkick_dir = Vector2.ZERO
	const WALLKICK_DURATION = 0.25
	const WALLKICK_SPEED = 450
var wallkick := player_wallkick.new()

func wallkicking(delta:float,direction:float,condition:bool,wallkick_ref:player_wallkick)->void:
	if condition:
		state.is_wallkicking = true
		rotate_player(direction)
		wallkick_ref.wallkick_dir = Vector2(wallkick_ref.WALLKICK_SPEED/1.5*direction,JUMP_VELOCITY/1.45)
		wallkick_ref.wallkick_time = wallkick_ref.WALLKICK_DURATION
		state.is_dashing = false
		
	if wallkick_ref.wallkick_time > 0.0 :
		velocity = wallkick_ref.wallkick_dir
		wallkick_ref.wallkick_time -= delta
	else:
		state.is_wallkicking = false
		#issue


class player_vault:
	const VAULTING_DURATION= 0.35
	var vaulttime = 0.0
	var vaultdir = Vector2.ZERO
	var canvault = false
	var vaultcd = false
var vault := player_vault.new()


func vaulting(delta:float)->void:
	if not vault.vaultcd && vault.canvault && Input.is_action_just_pressed("jump"):
		obstacle = raycast.get_collider(0).get_parent()
		obstacle.set_collision_layer_value(1,false)
		state.is_vaulting = true
		vault.vaultcd = true
		vault.vaulttime = vault.VAULTING_DURATION
		var front: float= cos(raycast.rotation)*(abs(velocity.x)+100)
		vault.vaultdir = Vector2(front, JUMP_VELOCITY/2.75)

	if vault.vaulttime > 0.0:
		vault.vaulttime -= delta
		velocity = vault.vaultdir
		state.is_dashing = false
	elif vault.vaultcd:
		state.is_vaulting = false
		vault.vaultcd = false
		obstacle.set_collision_layer_value(1,true)
		if input.jump:
			slidedash(velocity.x,true,slide,delta)

@onready var raycast:ShapeCast2D = $"ShapeCast2D"

class player_slowmo:
	const SLOWMO_DURATION: float = 1.45
	const SLOWMO_COOLDOWN:float = 3
	const SLOWMO_SCALE:float = 0.3
	var slowmo_dur = 0.0
	var slowmo_cd = 0.0
	var isslowmo = false
	var canslowmo: bool
var slowmo := player_slowmo.new()

@onready var health: Health = $health
@onready var animation_player: AnimationPlayer = $rootsprite/AnimationPlayer
@onready var animation_tree: AnimationTree = $"rootsprite/AnimationTree"
@onready var burp: AudioStreamPlayer2D = $audio/burp
@onready var death_vfx:GPUParticles2D = $"particles/DeathParticle"
@onready var death_sfx:AudioStreamPlayer2D = $"audio/death_sfx"


var initialize := 0

var obstacle: StaticBody2D 

func aim()->void:
	var left_arm:Bone2D = skeleton_2d.find_child("armlbone")
	var right_arm:Bone2D = skeleton_2d.find_child("armrbone")
	var right_hand:Bone2D = skeleton_2d.find_child("handrbone")
	var left_hand:Bone2D = skeleton_2d.find_child("handlbone")
	var direction:float = get_global_mouse_position().x - left_arm.global_position.x

	if direction >= 15:
		rotate_player(1)
	elif direction <= -15:
		rotate_player(-1)

	if animation_tree:
		animation_tree.active = false

		right_arm.scale.x = -1
		right_hand.scale.x = -1
		right_hand.rotation_degrees = 95

		left_hand.scale.y = -1
		left_hand.rotation_degrees = 76

	left_arm.look_at(get_global_mouse_position())
	right_arm.look_at(get_global_mouse_position())
	left_arm.rotation_degrees -= 90
	right_arm.rotation_degrees += 90

func death_handler():
	if health.health <= 0:
		visible = false
		death_sfx.reparent(get_tree().root)
		death_sfx.play(0.2)
		death_vfx.reparent(get_tree().root)
		death_vfx.emitting = true
		queue_free()

func _physics_process(delta: float) -> void:
	input_envoirment()
	basic_movement(delta)
	animation_handler()
	death_handler()

func input_envoirment() -> void:
	if not state.is_aiming:
		animation_tree.active = true

	#input tracking
	input.direction = Vector2(Input.get_axis("left","right"),Input.get_axis("up","down"))

	if Input.is_action_pressed("jump"):
		input.jump = true
	else:
		input.jump = false
	
	if Input.is_action_just_pressed("dash"):
		input.dash = true
	else:
		input.dash = false

	if Input.is_action_just_pressed("sprint"):
		state.sprint = !state.sprint
		if state.sprint:
			maxspeed = MAXSPEED*2
			acceleration *= 1.25
		else:
			maxspeed = MAXSPEED
			acceleration = BASE_ACCELERATION
	
	if Input.is_action_just_pressed("slow mo"):
		input.slowmo = true
	else:
		input.slowmo = false
	
	#envoirment tracking
	if is_on_floor() :
		state.onfloor = true
	else:
		state.onfloor = false

	if is_on_wall() and not state.onfloor:
		state.is_wallgriping = true
	else:
		state.is_wallgriping = false
	
	if state.is_wallgriping:
		wallkick.canwallkick = true
	else:
		wallkick.canwallkick = true
	
	if raycast.is_colliding() and raycast.get_collider(0) and raycast.get_collider(0).is_in_group("vault"):
		vault.canvault = true
	else:
		vault.canvault = false



func basic_movement(delta:float) -> void:
	if initialize < 2:
		gravity = get_gravity()
		initialize += 1
		stance.standcoll = $"CollisionShape2D".scale.y
		stance.crouchcoll = $"CollisionShape2D".scale.y/ stance.CROUCH_SCALE
		stance.standsp = $"rootsprite/Skeleton2D/headbone/head".scale.y
		stance.crouchsp = $"rootsprite/Skeleton2D/headbone/head".scale.y/ stance.CROUCH_SCALE
	
	# Add the gravity.
	if not is_on_floor():
		velocity += gravity * delta
	else:
		wallrun.wallrunning_left = 1
		dash.dashing_left = 1

	#aim handling
	if state.is_aiming &&(not state.is_vaulting && not state.is_wallrunning && not state.is_wallkicking):
		aim()
	
	#vaulting handle
	vaulting(delta)
		
	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		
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
	if Input.is_action_pressed("down") && velocity.x != 0 && state.onfloor:
		state.is_sliding = true
		velocity.x = move_toward(velocity.x,0.0,delta*125)
	else:
		state.is_sliding = false

	slidedash(velocity.x, (state.is_sliding && Input.is_action_just_pressed("jump") && direction * velocity.x > 0 &&  state.onfloor),slide,delta)
	
	# dash handle
	dashing(delta,direction,uprection,dash)
	
	#wallrun handling
	if wallrun.canwallrun && wallrun.wallrunning_left > 0 && direction != 0 && not is_on_floor() && Input.is_action_just_pressed("jump"):
		gravity = get_gravity()/wallrun.WALLRUN_DOWNRES
		state.is_wallrunning = true
	elif state.is_wallrunning && (not wallrun.canwallrun || not input.jump || state.onfloor):
		state.is_wallrunning = false
		gravity = get_gravity()
		wallrun.wallrunning_left -= 1
		if Input.is_action_pressed("up"):
			wallkicking(delta,direction,true,wallkick)
	elif not state.is_wallrunning:
		gravity = get_gravity()
		
	#wallgrip
	if state.is_wallgriping && not wallrun.canwallrun && not is_on_floor() && not vault.canvault:
		var wall_dir := get_wall_normal()
		rotate_player(-wall_dir.x)
		if velocity.y >= 0:
			gravity = get_gravity()/3.5
		else:
			gravity = get_gravity()
	
	
	#wallkick handling
	wallkicking(delta,-direction, is_on_wall() && not is_on_floor() && Input.is_action_just_pressed("jump") && direction && wallkick.wallkick_time <= 0.0 && not vault.canvault,wallkick)
	
	#walking
	if direction && not state.is_wallrunning && not state.is_sliding && not state.is_vaulting && not state.is_wallkicking:
		var move := direction * acceleration
		if not state.is_aiming:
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
	#if not state.is_aiming && not state.is_wallrunning && not state.is_wallgriping && not state.is_sliding && not state.is_vaulting && not state.is_wallkicking:
	
	#handle slow motion
	if Input.is_action_just_pressed("slow mo"):
		if not slowmo.isslowmo && slowmo.slowmo_cd <= 0 && slowmo.slowmo_dur <= 0:
			burp.play(0.45)
			slowmo.isslowmo = true
			slowmo.slowmo_dur = slowmo.SLOWMO_DURATION
		elif  slowmo.isslowmo && slowmo.slowmo_dur > 0:
			burp.stop()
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

	move_and_slide()

var _prev_anim_flags = {}

func _sync_oneshot(flag_name: String, active_state: bool, param_path: String) -> void:
	var was_active: bool = _prev_anim_flags.get(flag_name, false)
	if active_state == was_active:
		return
	_prev_anim_flags[flag_name] = active_state

	var req_path := "parameters/%s/request" % param_path
	var act_path := "parameters/%s/active" % param_path
	if active_state and not animation_tree[act_path]:
		animation_tree[req_path] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
	elif not active_state and animation_tree[act_path]:
		animation_tree[req_path] = AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT

func animation_handler():
	if not animation_tree.active:
		return
	_sync_oneshot("slide", state.is_sliding, "oneshot slide")
	_sync_oneshot("vault", state.is_vaulting, "oneshot vault")
	_sync_oneshot("aim", state.is_aiming, "OneShot aim")
	_sync_oneshot("wallrun", state.is_wallrunning, "OneShot wallrun")
	_sync_oneshot("wallgrip", state.is_wallgriping, "OneShot wallgrip")
	_sync_oneshot("wallrun", state.is_wallrunning, "OneShot wallrun")
	_sync_oneshot("wallkick", state.is_wallkicking, "OneShot wallkick")

func touched_wall(area: Area2D) -> void:
	if area.is_in_group("wallrun"):
		wallrun.canwallrun = true


func exited_wall(area: Area2D) -> void:
	if area.is_in_group("wallrun"):
		wallrun.canwallrun = false

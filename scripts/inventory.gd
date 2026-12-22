class_name inventory extends Node2D

@onready var player: Player = $".."

@onready var arml: Bone2D = $"../rootsprite/Skeleton2D/headbone/armlbone"
@onready var armr: Bone2D = $"../rootsprite/Skeleton2D/headbone/armrbone"

@onready var handl: Bone2D = $"../rootsprite/Skeleton2D/headbone/armlbone/handlbone"
@onready var handr: Bone2D = $"../rootsprite/Skeleton2D/headbone/armrbone/handrbone"

@onready var handlel: Node2D = $"../rootsprite/Skeleton2D/headbone/armlbone/handlbone/handlel"
@onready var handler: Node2D = $"../rootsprite/Skeleton2D/headbone/armrbone/handrbone/handler"

@onready var animationplayer:AnimationPlayer = player.get_node("rootsprite/AnimationPlayer")

var arml_pad := 0.0
var armr_pad := 0.0

var handl_pad := 0.0
var handr_pad := 0.0

func sync_hands()-> void:
	arml.rotation +=deg_to_rad(arml_pad)
	armr.rotation += deg_to_rad(armr_pad)

	handl.rotation += deg_to_rad(handl_pad)
	handr.rotation += deg_to_rad(handr_pad)

func left_shot_anim()-> void:
	if not shotl:
		return
	arml_pad = move_toward(arml_pad, -15, 2)
	handl_pad = move_toward(handl_pad, -30, 5)
	if handl_pad == -30:
		arml_pad = 0
		handl_pad = 0
		shotl = false

func right_shot_anim()-> void:
	if not shotr:
		return
	armr_pad = move_toward(armr_pad, -15, 2)
	handr_pad = move_toward(handr_pad, -30, 5)
	if handr_pad == -30:
		armr_pad = 0
		handr_pad = 0
		shotr = false

class hands_c:
	var left: String
	var right: String
var hands := hands_c.new()

func _ready() -> void:
	hands.left = "gun"

const aim_dur := 3.0
var aim_time := 0.0
const DELAY = 0.15
var aim_delay := DELAY

var gunplayer_dir := -1

var shotl = false
var shotr = false

func left_fire(weapon:Weapon)->void:
	if not hands.left:
		return
	shotl = weapon.debounce<=0 || shotl
	weapon.fire()

func right_fire(weapon:Weapon)->void:
	if not hands.right:
		return
	shotr = weapon.debounce<=0 || shotr
	weapon.fire()

func _process(delta: float) -> void:
	sync_inventory()
	execution(delta)


func sync_inventory() -> void:
	var left_switch = false
	var right_switch = false
	if hands.left == "":
		left_switch = true
	if hands.right == "":
		right_switch = true
	for weapon_child:Node2D in get_children():
		if hands.left+"_left" == weapon_child.name && not left_switch:
			left_switch = true
			continue
		elif hands.right+"_right" == weapon_child.name && not right_switch:
			right_switch = true
			continue
		else:
			weapon_child.queue_free()
	if not left_switch:
		var left_weaponsrc := load("res://scenes/weapons/"+hands.left+".tscn")
		var left_weapon_inst:Weapon = left_weaponsrc.instantiate()
		add_child(left_weapon_inst)
		left_weapon_inst.name += "_left"
	if not right_switch:
		var right_weaponsrc := load("res://scenes/weapons/"+hands.right+".tscn")
		var right_weapon_inst:Weapon = right_weaponsrc.instantiate()
		add_child(right_weapon_inst)
		right_weapon_inst.name += "_right"



func execution(delta: float) -> void:
	var left = get_node(hands.left+"_left")
	var right = get_node(hands.right+"_right")
	left_shot_anim()
	right_shot_anim()

	sync_hands()
	var state_condition := (not player.state.is_wallgriping && not player.state.is_wallrunning && not player.state.is_vaulting && not player.state.is_wallkicking)
	if left:
		left.global_position = handlel.global_position
		left.scale.x = -player.get_node("rootsprite").scale.x

		if Input.is_action_pressed("left fire") && state_condition:
			left.global_rotation = player.skeleton_2d.find_child("armlbone").global_rotation - deg_to_rad(90)
			left.scale.y = -1
			aim_time = aim_dur
			player.state.is_aiming = true
			await get_tree().create_timer(aim_delay).timeout
			aim_delay = 0.0
			left_fire(left)

	if right:
		right.global_position = handler.global_position
		right.scale.x = -player.get_node("rootsprite").scale.x
		if Input.is_action_pressed("right fire") && state_condition:
			right.global_rotation = player.skeleton_2d.find_child("armrbone").global_rotation + deg_to_rad(90)
			right.scale.y = -1
			aim_time = aim_dur
			player.state.is_aiming = true
			await get_tree().create_timer(aim_delay).timeout
			aim_delay = 0.0
			right_fire(left)

	if aim_time >= 0:
		aim_time -= delta
		if left:
			left.global_rotation = player.skeleton_2d.find_child("armlbone").global_rotation - deg_to_rad(90)
			left.scale.y = -1
		if right:
			right.global_rotation = player.skeleton_2d.find_child("armrbone").global_rotation + deg_to_rad(90)
			right.scale.y = -1
	else:
		aim_delay = DELAY
		player.state.is_aiming = false
		if left:
			left.rotation_degrees = 25*-left.scale.x
			left.scale.y = 1
		if right:
			right.rotation_degrees = 25
			right.scale.y = 1

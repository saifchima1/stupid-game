class_name inventory extends Node2D

@onready var player: Player = $".."

@onready var handlel: Node2D = $"../rootsprite/Skeleton2D/headbone/armlbone/handlbone/handlel"
@onready var handler: Node2D = $"../rootsprite/Skeleton2D/headbone/armrbone/handrbone/handler"

class hands_c:
	var left: weapon
	var right: weapon
var hands := hands_c.new()

func _ready() -> void:
	hands.left = $"gun"

const aim_dur := 3.0
var aim_time := 0.0
const DELAY = 0.15
var aim_delay := DELAY

var gunplayer_dir := -1

func left_fire()->void:
	if not hands.left:
		return
	hands.left.fire()

func right_fire()->void:
	if not hands.right:
		return
	hands.right.fire()

func _process(delta: float) -> void:
	var state_condition := (not player.state.is_wallgriping && not player.state.is_wallrunning && not player.state.is_vaulting && not player.state.is_wallkicking)
	if hands.left:
		hands.left.global_position = handlel.global_position
		hands.left.scale.x = -player.get_node("rootsprite").scale.x

		if Input.is_action_pressed("left fire") && state_condition:
			hands.left.global_rotation = player.skeleton_2d.find_child("armlbone").global_rotation - deg_to_rad(90)
			hands.left.scale.y = -1
			aim_time = aim_dur
			player.state.is_aiming = true
			await get_tree().create_timer(aim_delay).timeout
			aim_delay = 0.0
			left_fire()

	if hands.right:
		hands.right.global_position = handler.global_position
		hands.right.scale.x = -player.get_node("rootsprite").scale.x
		if Input.is_action_pressed("right fire") && state_condition:
			hands.right.global_rotation = player.skeleton_2d.find_child("armrbone").global_rotation + deg_to_rad(90)
			hands.right.scale.y = -1
			aim_time = aim_dur
			player.state.is_aiming = true
			await get_tree().create_timer(aim_delay).timeout
			aim_delay = 0.0
			right_fire()

	if aim_time >= 0:
		aim_time -= delta
		if hands.left:
			hands.left.global_rotation = player.skeleton_2d.find_child("armlbone").global_rotation - deg_to_rad(90)
			hands.left.scale.y = -1
		if hands.right:
			hands.right.global_rotation = player.skeleton_2d.find_child("armrbone").global_rotation + deg_to_rad(90)
			hands.right.scale.y = -1
	else:
		aim_delay = DELAY
		player.state.is_aiming = false
		if hands.left:
			hands.left.rotation_degrees = 25*-hands.left.scale.x
			hands.left.scale.y = 1
		if hands.right:
			hands.right.rotation_degrees = 25
			hands.right.scale.y = 1

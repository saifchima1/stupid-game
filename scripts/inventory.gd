class_name Inventory extends Node2D

@onready var player: Player = $".."

@onready var rootsprite:Sprite2D = $"../rootsprite"

@onready var handr: Bone2D = $"../rootsprite/Skeleton2D/headbone/armrbone/handrbone"
@onready var armr: Bone2D = $"../rootsprite/Skeleton2D/headbone/armrbone"

@onready var handl: Bone2D = $"../rootsprite/Skeleton2D/headbone/armlbone/handlbone"
@onready var arml: Bone2D = $"../rootsprite/Skeleton2D/headbone/armlbone"

@onready var handlel: Node2D = $"../rootsprite/Skeleton2D/headbone/armlbone/handlbone/handlel"
@onready var handler: Node2D = $"../rootsprite/Skeleton2D/headbone/armrbone/handrbone/handler"

@onready var animationplayer:AnimationPlayer = player.get_node("rootsprite/AnimationPlayer")

var arml_pad := 0.0
var armr_pad := 0.0

var handl_pad := 0.0
var handr_pad := 0.0

func sync_hands()-> void:
	handr.rotation += deg_to_rad(handr_pad)
	armr.rotation += deg_to_rad(armr_pad)

	arml.rotation +=deg_to_rad(arml_pad)
	handl.rotation += deg_to_rad(handl_pad)

func left_shot_anim()-> void:
	if shotl:
		animl = true
	if not animl:
		return

	arml_pad = move_toward(arml_pad, -15, 2)
	handl_pad = move_toward(handl_pad, -30, 5)
	if handl_pad == -30:
		arml_pad = 0
		handl_pad = 0
		shotl = false
		animl = false

func right_shot_anim()-> void:
	if shotr:
		animr = true
	if not animr:
		return

	armr_pad = move_toward(armr_pad, -15, 2)
	handr_pad = move_toward(handr_pad, 30, 5)
	if handr_pad == 30:
		armr_pad = 0
		handr_pad = 0
		shotr = false
		animr = false

class hands_c:
	var left: String
	var right: String
var hands := hands_c.new()

const aim_dur := 3.0
var aim_time := 0.0

var gunplayer_dir := -1

var shotl = false
var animl = false
var shotr = false
var animr = false

func left_fire(weapon:Weapon)->void:
	if not weapon:
		return
	shotl = (weapon.debounce<=0 || shotl )&& weapon.fire()


func right_fire(weapon:Weapon)->void:
	if not weapon:
		return
	shotr = (weapon.debounce<=0 || shotr) && weapon.fire()

func _process(delta: float) -> void:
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
		left_weapon_inst.z_index = 4
	if not right_switch:
		var right_weaponsrc := load("res://scenes/weapons/"+hands.right+".tscn")
		var right_weapon_inst:Weapon = right_weaponsrc.instantiate()
		add_child(right_weapon_inst)
		right_weapon_inst.name += "_right"
		right_weapon_inst.z_index = 15


func throw(weapon:String):
	if weapon == "gun":
		weapon = ""

	var floaty = load("res://scenes/weapons/floaties/floating_weapon_"+weapon+".tscn")
	var floaty_inst:Floaties = floaty.instantiate()
	get_tree().root.add_child(floaty_inst)
	floaty_inst.weapon_name = weapon
	floaty_inst.global_position = player.global_position+Vector2(rootsprite.scale.x*67,-35)
	floaty_inst.apply_central_impulse(Vector2(rootsprite.scale.x*200+player.velocity.x,-300))

func throw_handler() -> void:
	if Input.is_action_just_pressed("throw left") && hands.left != "":
		throw(hands.left)
		hands.left = ""
		sync_inventory()
	if Input.is_action_just_pressed("throw right") && hands.right != "":
		throw(hands.right)
		hands.right = ""
		sync_inventory()


func reload_padding(weapon:Weapon)-> float:
	if weapon.theclass == "projectile":
		return weapon.rot_padding
	else:
		return 0

func aim_handler(left, right) -> void:
	if left:
		left.global_rotation = player.skeleton_2d.find_child("armlbone").global_rotation - deg_to_rad(90) + deg_to_rad(reload_padding(left))
		left.scale.y = -1
	if right:
		right.global_rotation = player.skeleton_2d.find_child("armrbone").global_rotation - deg_to_rad(90) + deg_to_rad(reload_padding(right))
		right.scale.y = -1
		right.scale.x = -player.get_node("rootsprite").scale.x


func execution(delta: float) -> void:
	var left:Weapon = null
	var right:Weapon = null
	if has_node(hands.left+"_left"):
		left = get_node(hands.left+"_left")
	if has_node(hands.right+"_right"):
		right = get_node(hands.right+"_right")
	left_shot_anim()
	right_shot_anim()

	sync_hands()

	throw_handler()

	var state_condition := (not player.state.is_wallgriping && not player.state.is_wallrunning && not player.state.is_vaulting && not player.state.is_wallkicking)
	if left:
		left.global_position = handlel.global_position
		left.scale.x = -player.get_node("rootsprite").scale.x

		if Input.is_action_pressed("left fire") && state_condition:
			aim_handler(left,right)
			aim_time = aim_dur
			player.state.is_aiming = true
			left_fire(left)
		if Input.is_action_just_pressed("reload") && left.theclass == "projectile":
			left.reload()

	if right:
		right.global_position = handler.global_position
		if Input.is_action_pressed("right fire") && state_condition:
			aim_handler(left,right)
			aim_time = aim_dur
			player.state.is_aiming = true
			right_fire(right)
		if Input.is_action_just_pressed("reload") && right.theclass == "projectile":
			right.reload()

	if aim_time > 0:
		aim_time -= delta
		aim_handler(left,right)
	else :
		player.state.is_aiming = false
		if right:
			right.scale.x = player.get_node("rootsprite").scale.x
			right.scale.y = 1
			right.rotation_degrees = 25*-right.scale.x - reload_padding(right)

		if left:
			left.rotation_degrees = 25*-left.scale.x - reload_padding(left)
			left.scale.y = 1
			
	if not state_condition:
		aim_time = 0


func _on_collecting_weapon(area: Area2D) -> void:
	if not area.is_in_group("floating_weapon"):
		return
	var meta:Floaties = area.get_node("..")
	var weapon_name:String = meta.weapon_name
	#lazy alias remove it later XDXDXXDDXDXDXDLDDLLOOLOLOLOLOL
	if meta.weapon_name == "pistol":
		weapon_name = "gun"
	
	if hands.left == "":
		hands.left = weapon_name
		meta.equiped = true
		sync_inventory()
	elif hands.right == "":
		hands.right = weapon_name
		meta.equiped = true
		sync_inventory()

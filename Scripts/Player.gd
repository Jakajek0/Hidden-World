extends CharacterBody3D
@onready var animPlayer: AnimationPlayer = $Main_Char/AnimationPlayer
@onready var animTree: AnimationTree = $AnimationTree

## This is our basic player movement script. Would maybe only change the speed value if necessary.
## Player speed
@export var speed : float = 5.0
const JUMP_VELOCITY = 4.5
@onready var camera: Node3D = $CameraRig/Camera3D

## Player roll variables
@export var rollSpeed: float = 8.0
@export var rollDuration: float = 0.75
var isRolling: bool = false
var rollTimer: float = 0.0
var rollDirection: Vector3 = Vector3.ZERO

## Variables for our jumping animation, since our jumping animation is broken into a jump start
## and jump land, we need these to get it all working as one solid jump.
@export var landDuration: float = 0.4
var landTimer: float = 0.0

func _physics_process(delta: float) -> void:
	 # Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	var wasOnFloor := is_on_floor()

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
#
	# Get the input direction and handle the movement/deceleration.
	# Our actual movement segment, takes in keyboard input, as well as controller input.
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (camera.global_basis * Vector3(input_dir.x, 0, input_dir.y))
	direction = Vector3(direction.x, 0, direction.z).normalized() * input_dir.length()
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()
	turnTo(direction)
	
	## Rolling section
	if Input.is_action_just_pressed("roll") and is_on_floor() and not isRolling:
		landTimer = 0.0
		isRolling = true
		rollTimer = rollDuration
		
		
		if direction.length() > 0:
			rollDirection = direction.normalized()
			
			
		else:
				rollDirection = -global_transform.basis.z
				rollDirection.y = 0
				rollDirection = rollDirection.normalized()
		animTree.set("parameters/movement/transition_request", "roll")
		
	if isRolling:
		rollTimer -= delta
		
		velocity.x = rollDirection.x * rollSpeed
		velocity.z = rollDirection.z * rollSpeed
		
		turnTo(rollDirection)
		move_and_slide()
		
		if rollTimer <= 0.0:
			isRolling = false
		return

	
	var currentSpeed:= velocity.length()
	
	# Constants to make changing the run/blend speed easier, change these values instead.
	const RUN_SPEED := 3.5
	#const BLEND_SPEED := 0.2
	
	## Our animation tree that allows for all our animations to transition from one another
	## updated to include our jump anim. Comment mess, will come back to clean up DON'T REMOVE YET.
	if not is_on_floor():
		landTimer = 0.0
		
		if velocity.y > 0:
			animTree.set("parameters/movement/transition_request", "jumpStart")
		else:
			animTree.set("parameters/movement/transition_request", "fall")
	elif not wasOnFloor:
		landTimer = landDuration
		animTree.set("parameters/movement/transition_request", "jumpLand")
	elif landTimer > 0.0:
		landTimer -= delta
	elif currentSpeed > RUN_SPEED:
		animTree.set("parameters/movement/transition_request", "sprint")
	elif currentSpeed > 0.0:
		animTree.set("parameters/movement/transition_request", "walk")
		var walkSpeed:= lerpf(0.5, 1.75, currentSpeed / RUN_SPEED)
		animTree.set("parameters/walkSpeed/scale", walkSpeed)
	else:
		animTree.set("parameters/movement/transition_request", "idle")
	## Our animations that play based on the player's speed (M&K will only change between idle and sprint).
	#if not is_on_floor():
	#	animTree.set("parameters/movement/transition_request", "fall")
	#elif currentSpeed > RUN_SPEED:
	#	animTree.set("parameters/movement/transition_request", "sprint")
	#	#animPlayer.play("AnimationLibrary_Godot_Standard/Sprint", BLEND_SPEED)
	#elif currentSpeed > 0.0:
	#	animTree.set("parameters/movement/transition_request", "walk")
	#	var walkSpeed:= lerpf(0.5, 1.75, currentSpeed / RUN_SPEED)
	#	animTree.set("parameters/walkSpeed/scale", walkSpeed)
	#	#animPlayer.play("AnimationLibrary_Godot_Standard/Walk_Formal", BLEND_SPEED, lerp(0.5, 1.75, currentSpeed/RUN_SPEED))
	#else:
	#	animTree.set("parameters/movement/transition_request", "idle")
	#	#animPlayer.play("AnimationLibrary_Godot_Standard/Idle")
	
	
func turnTo(direction: Vector3) -> void:
	if direction.length() > 0:
		var yaw:= atan2(-direction.x, -direction.z)
		yaw = lerp_angle(rotation.y, yaw, .25)
		rotation.y = yaw
	

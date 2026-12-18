extends CharacterBody3D
@onready var animPlayer: AnimationPlayer = $Main_Char/AnimationPlayer
@onready var animTree: AnimationTree = $AnimationTree

## This is our basic player movement script. Would maybe only change the speed value if necessary.
## Player speed
@export var speed : float = 5.0
const JUMP_VELOCITY = 4.5
@onready var camera: Node3D = $CameraRig/Camera3D

func _physics_process(delta: float) -> void:
	 # Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
#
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
	
	var currentSpeed:= velocity.length()
	
	# Constants to make changing the run/blend speed easier, change these values instead.
	const RUN_SPEED := 3.5
	const BLEND_SPEED := 0.2
	
	# Our animations that play based on the player's speed (M&K will only change between idle and sprint).
	if not is_on_floor():
		animTree.set("parameters/movement/transition_request", "fall")
	elif currentSpeed > RUN_SPEED:
		animTree.set("parameters/movement/transition_request", "sprint")
		#animPlayer.play("AnimationLibrary_Godot_Standard/Sprint", BLEND_SPEED)
	elif currentSpeed > 0.0:
		animTree.set("parameters/movement/transition_request", "walk")
		var walkSpeed:= lerpf(0.5, 1.75, currentSpeed / RUN_SPEED)
		animTree.set("parameters/walkSpeed/scale", walkSpeed)
		#animPlayer.play("AnimationLibrary_Godot_Standard/Walk_Formal", BLEND_SPEED, lerp(0.5, 1.75, currentSpeed/RUN_SPEED))
	else:
		animTree.set("parameters/movement/transition_request", "idle")
		#animPlayer.play("AnimationLibrary_Godot_Standard/Idle")
	
	
func turnTo(direction: Vector3) -> void:
	if direction.length() > 0:
		var yaw:= atan2(-direction.x, -direction.z)
		yaw = lerp_angle(rotation.y, yaw, .25)
		rotation.y = yaw
	

# Our camera rig system
extends SpringArm3D

@onready var camera: Camera3D = $Camera3D

# The camera sensitivity
@export var turnRate:= 200
@export var mouseSensitivity:= .08

var mouseInput : Vector2 = Vector2()
@onready var player: Node3D = get_parent()
var cameraRigHeight: float = position.y

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spring_length = camera.position.z
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

# Called every frame. 'delta' is the elapsed time since the previous frame.

# Taking our input in order to move the camera around.
func _process(delta: float) -> void:
	var lookInput:=Input.get_vector("view_right","view_left","view_down","view_up")
	lookInput = turnRate * lookInput * delta
	lookInput += mouseInput
	mouseInput = Vector2()
	
	rotation_degrees.x += lookInput.y
	rotation_degrees.y += lookInput.x
	
	# Clamp limits the rotation possible from our camera, limits it so you can not do full 360s with the camera.
	rotation_degrees.x = clampf(rotation_degrees.x, -70, 50)
	
# Allows us to essentially tab in and out of the game so that we are not locked in and unable to stop the game from running.
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		mouseInput = -event.relative * mouseSensitivity
	elif event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(_delta: float) -> void:
	position = player.position + Vector3(0,cameraRigHeight,0)

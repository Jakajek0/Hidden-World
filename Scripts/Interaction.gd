extends RayCast3D

@export var player: CharacterBody3D
@export var interactionLabel: Label
@export var interactionDistance: float = 3.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_exception(player)
	interactionLabel.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	interactionLabel.hide()

	if is_colliding():
		var object = get_collider()
		
		var distance = player.global_position.distance_to(get_collision_point())
		
		if distance <= interactionDistance:
			if object.has_method("interact"):
				interactionLabel.show()
				
				if Input.is_action_just_pressed("interact"):
					object.interact()

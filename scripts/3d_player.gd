extends CharacterBody3D

enum States {IDLE, SPRINTING, WALKING, JUMPING, FALLING}
enum StaminaStates {FULL, RECHARGING, EMPTY}

@export var SPEED : float = 5.0
@export var JUMP_VELOCITY : float = 4.5
@export var MOUSE_SENSITIVITY : float = 0.5
@export var TILT_LOWER_LIMIT := deg_to_rad(-90.0)
@export var TILT_UPPER_LIMIT := deg_to_rad(90.0)
@export var CAMERA_CONTROLLER : Camera3D
@export var stamina_recharge := 0.2
@export var stamina_threshhold := 30.0


var state: States = States.IDLE
var stamina_state: StaminaStates = StaminaStates.FULL
var _mouse_input : bool = false
var _rotation_input : float
var _tilt_input : float
var _mouse_rotation : Vector3
var _player_rotation : Vector3
var _camera_rotation : Vector3
var speed : int
var jump : int
var stamina := 100.0
var score = 0


# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func _set_state(new_state:States):
	var previous_state := state
	state = new_state
		
func _set_stamina_state():
	pass


func _unhandled_input(event: InputEvent) -> void:
	_mouse_input = event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED
	if _mouse_input:
		_rotation_input = -event.relative.x * MOUSE_SENSITIVITY
		_tilt_input = -event.relative.y * MOUSE_SENSITIVITY
		
func _input(event):
	if event.is_action_pressed("exit"):
		get_tree().quit()
		
func _update_camera(delta):
	
	# Rotates camera using euler rotation
	_mouse_rotation.x += _tilt_input * delta
	_mouse_rotation.x = clamp(_mouse_rotation.x, TILT_LOWER_LIMIT, TILT_UPPER_LIMIT)
	_mouse_rotation.y += _rotation_input * delta
	
	_player_rotation = Vector3(0.0,_mouse_rotation.y,0.0)
	_camera_rotation = Vector3(_mouse_rotation.x,0.0,0.0)

	CAMERA_CONTROLLER.transform.basis = Basis.from_euler(_camera_rotation)
	global_transform.basis = Basis.from_euler(_player_rotation)
	
	CAMERA_CONTROLLER.rotation.z = 0.0

	_rotation_input = 0.0
	_tilt_input = 0.0
	
func _ready():
	speed = SPEED
	jump = JUMP_VELOCITY
	# Get mouse input
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta):

	# escape
	if Input.is_action_just_pressed("escape"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		get_tree().change_scene_to_file("res://scenes/demo.tscn")
		soundwaveMusicManager.play_playlist("menu")

	# Update camera movement based on mouse movement
	_update_camera(delta)
	
	# Add the gravity.
	if not is_on_floor():
		velocity.y -= gravity * delta
		
	elif is_on_floor():
		_set_state(States.IDLE)
	elif not is_on_floor():
		_set_state(States.FALLING)

	else:
		_set_state(States.IDLE)
		
	
	# Jumping
	if Input.is_action_just_pressed("space") and is_on_floor():
		velocity.y = jump
		$SoundwaveSfx3D.play_sfx("jump")
	
	# Moving
	var input_dir = Input.get_vector("a", "d", "w", "s")
	
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
		
	move_and_slide()


func _on_hitbox_area_entered(area: Area3D) -> void:
	score += 1
	$HUD/score.text = str(score) + "/7 coins collected"
	$SoundwaveSfx3D.play_sfx("coin")

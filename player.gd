extends CharacterBody3D


@export var speed: float = 5.0
@export var jumpVelocity: float = 4.5

@export var coyoteTime: float = 0.12
@export var jumpBufferTime: float = 0.1
@export var coyoteTimer: float = 0.0
@export var jumpBufferTimer: float = 0.0

@export var acceleration: float = 20.0
@export var deceleration: float = 20.0
@export var airAcceleration: float = 8.0
@export var airDeceleration: float = 4.0

var grappleAnchor: Vector3 = Vector3.ZERO
var isGrappling: bool = false

@onready var debugLabel: Label = $"../CanvasLayer/DebugLabel"

func _physics_process(delta: float) -> void:
	#Track coyote time. Countdown when airborne
	if is_on_floor():
		coyoteTimer = coyoteTime
	else:
		coyoteTimer -= delta
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	#Press Space to jump!
	if Input.is_action_just_pressed("jump"):
		jumpBufferTimer = jumpBufferTime
	else:
		jumpBufferTimer -= delta
	
	# Handle jump. If buffer is active and coyote window is open
	if jumpBufferTimer > 0 and coyoteTimer > 0:
		velocity.y = jumpVelocity
		coyoteTimer = 0.0
		jumpBufferTimer = 0.0
		
	# Get the input direction and handle the movement/deceleration.
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		var accel = acceleration if is_on_floor() else airAcceleration
		velocity.x = move_toward(velocity.x, direction.x * speed, accel * delta)
		velocity.z = move_toward(velocity.z, direction.z * speed, accel * delta)
	else:
		var decel = deceleration if is_on_floor() else airDeceleration
		velocity.x = move_toward(velocity.x, 0, decel * delta)
		velocity.z = move_toward(velocity.z, 0, decel * delta)
	
	if isGrappling:
		var pullDirection = (grappleAnchor - global_position).normalized()
		velocity += pullDirection * 20.0 * delta
		
	move_and_slide()

#Game start mouse capture
func _ready() -> void:
	Input.mouse_mode= Input.MOUSE_MODE_CAPTURED

#Capture and uncapture the mouse.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseButton and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

#In game data visualization.
func _process(_delta: float) -> void:
	debugLabel.text = "coyote: %.2f\nbuffer: %.2f:" % [coyoteTimer, jumpBufferTimer]

#Here's how you'd show variables in output if needed for debugging.
#func _process(delta: float) -> void:
#	print("coyote: ", coyoteTimer, " buffer: ", jumpBufferTimer)

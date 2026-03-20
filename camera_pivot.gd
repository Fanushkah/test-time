extends Node3D

const hookScene = preload("res://hook.tscn")
var grappleAnchor: Vector3 = Vector3.ZERO
var isGrappling: bool = false
var activeHook = null

@export var sensitivity: float = 0.003

var pitch: float = 0.0
@onready var cam: Camera3D= $Camera3D

func _physics_process(delta: float) -> void:
	var hook = hookScene.instantiate()
	if Input.is_action_just_pressed("grapple"):
		var space = get_world_3d().direct_space_state
		var query = PhysicsRayQueryParameters3D.create(
			cam.global_position,
			cam.global_position + (-cam.global_transform.basis.z * 100.0)
		)
		query.exclude = [get_parent().get_rid()]
		var result = space.intersect_ray(query)
		
		get_tree().root.add_child(hook)
		hook.global_position = cam.global_position
		
		if result:
			hook.target = result.position
		else:
			hook.target = cam.global_position + (-cam.global_transform.basis.z * 100.0)
		
		hook.landed.connect(_on_hook_landed)
	
	activeHook = hook
	
	if Input.is_action_just_released("grapple"):
		if activeHook:
			activeHook.queue_free()
			activeHook = null
		get_parent().isGrappling = false
		get_parent().grappleAnchor = Vector3.ZERO
		isGrappling = false
		grappleAnchor = Vector3.ZERO

func _on_hook_landed(hookPosition: Vector3) -> void:
	grappleAnchor = hookPosition
	isGrappling = true
	get_parent().grappleAnchor = hookPosition
	get_parent().isGrappling = true


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		#Horizontal: rotate the parent (Player) on Y axis
		get_parent().rotate_y(-event.relative.x * sensitivity)
		
		#Vertical: rotate this pivot on X, clamped so no flip over.
		pitch -= event.relative.y * sensitivity
		pitch = clamp(pitch, -PI / 2.5, PI / 2.5)
		rotation.x = pitch

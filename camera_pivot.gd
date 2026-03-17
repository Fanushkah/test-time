extends Node3D

@export var sensitivity: float = 0.003

var pitch: float = 0.0

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		#Horizontal: rotate the parent (Player) on Y axis
		get_parent().rotate_y(-event.relative.x * sensitivity)
		
		#Vertical: rotate this pivot on X, clamped so no flip over.
		pitch -= event.relative.y * sensitivity
		pitch = clamp(pitch, -PI / 2.5, PI / 2.5)
		rotation.x = pitch

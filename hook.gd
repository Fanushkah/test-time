extends Area3D

var target: Vector3
@export var speed: float = 50.0

signal landed(position: Vector3)

func _physics_process(delta: float) -> void:
	var direction = (target - global_position).normalized()
	var distance = global_position.distance_to(target)
	
	if distance < 0.5:
		emit_signal("landed", global_position)
		#handle cleanup here later
	else:
		global_position += direction * speed * delta
		

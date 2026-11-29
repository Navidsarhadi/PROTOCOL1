extends CharacterBody3D
class_name GuardEnemy

@export var move_speed: float = 2.2
@export var detection_range: float = 13.0
@export var max_health: float = 45.0

var player: PlayerCharacter
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var distraction_position := Vector3.ZERO
var distraction_timer := 0.0

func investigate(position_to_check: Vector3) -> void:
	distraction_position = position_to_check
	distraction_timer = 4.0

func _physics_process(delta: float) -> void:
	if player == null:
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	var target_position := player.global_position
	if distraction_timer > 0.0:
		distraction_timer -= delta
		target_position = distraction_position
	var offset := target_position - global_position
	offset.y = 0.0
	var distance := offset.length()
	if distance > 1.5 and (distraction_timer > 0.0 or global_position.distance_to(player.global_position) < detection_range):
		var direction := offset.normalized()
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), delta * 5.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 4.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 4.0 * delta)
	move_and_slide()

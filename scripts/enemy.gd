extends CharacterBody3D
class_name GuardEnemy

signal defeated

@export var move_speed: float = 2.2
@export var detection_range: float = 13.0
@export var attack_range: float = 1.8
@export var max_health: float = 45.0

var health: float
var player: CharacterBody3D
var attack_timer := 0.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var alive := true

@onready var body_mesh: MeshInstance3D = $BodyMesh

func _ready() -> void:
	health = max_health

func _physics_process(delta: float) -> void:
	if not alive or player == null:
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	var offset := player.global_position - global_position
	offset.y = 0.0
	var distance := offset.length()
	if distance < detection_range and distance > attack_range:
		var direction := offset.normalized()
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), delta * 5.0)
	elif distance <= attack_range:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 4.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 4.0 * delta)
		attack_timer -= delta
		if attack_timer <= 0.0:
			attack_timer = 1.35
			if player.has_method("take_damage"):
				player.take_damage(8.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 2.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 2.0 * delta)
	move_and_slide()

func take_damage(amount: float) -> void:
	if not alive:
		return
	health -= amount
	body_mesh.scale = Vector3(1.18, 0.85, 1.18)
	if health <= 0.0:
		alive = false
		defeated.emit()
		queue_free()
	else:
		await get_tree().create_timer(0.12).timeout
		if is_instance_valid(body_mesh):
			body_mesh.scale = Vector3.ONE

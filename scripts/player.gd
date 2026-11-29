extends CharacterBody3D
class_name PlayerCharacter

signal attack_requested
signal health_changed(current: float, maximum: float)

@export var move_speed: float = 5.0
@export var acceleration: float = 18.0
@export var rotation_speed: float = 10.0
@export var max_health: float = 100.0

var health: float
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var attack_cooldown := 0.0
var damage_flash := 0.0
var first_person := false

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var body_mesh: MeshInstance3D = $BodyMesh

func _ready() -> void:
	health = max_health
	health_changed.emit(health, max_health)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var forward := -camera.global_basis.z
	var right := camera.global_basis.x
	forward.y = 0.0
	right.y = 0.0
	forward = forward.normalized()
	right = right.normalized()
	var direction := (right * input_vector.x + forward * -input_vector.y).normalized()

	var target_velocity := direction * move_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

	if direction.length() > 0.1:
		var target_angle := atan2(direction.x, direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, rotation_speed * delta)

	if Input.is_action_just_pressed("attack"):
		_attack()
	if Input.is_action_just_pressed("camera_toggle"):
		toggle_camera()
	if attack_cooldown > 0.0:
		attack_cooldown -= delta
	if damage_flash > 0.0:
		damage_flash -= delta
		if damage_flash <= 0.0:
			body_mesh.scale = Vector3.ONE

	move_and_slide()

func _attack() -> void:
	if attack_cooldown > 0.0:
		return
	attack_cooldown = 0.55
	body_mesh.scale = Vector3(1.12, 0.94, 1.12)
	attack_requested.emit()

func toggle_camera() -> void:
	first_person = not first_person
	$CameraPivot/SpringArm3D.spring_length = 0.05 if first_person else 4.8
	body_mesh.visible = not first_person

func take_damage(amount: float) -> void:
	health = maxf(0.0, health - amount)
	damage_flash = 0.18
	body_mesh.scale = Vector3(0.88, 1.12, 0.88)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		health = max_health
		global_position = Vector3(0, 0.1, 9)
		velocity = Vector3.ZERO
		health_changed.emit(health, max_health)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		camera_pivot.rotate_y(-event.relative.x * 0.004)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x - event.relative.y * 0.003, -0.8, 0.15)

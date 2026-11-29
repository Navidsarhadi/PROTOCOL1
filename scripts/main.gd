extends Node3D

const PLAYER_SCENE = preload("res://scenes/player.tscn")
const ENEMY_SCENE = preload("res://scenes/enemy.tscn")

var player: PlayerCharacter
var hud_label: Label
var mission_label: Label
var health_label: Label
var mentor_position := Vector3(0, 0, -11)
var letter_position := Vector3(12, 0, -27)
var mission_stage := 0
var interactables: Array[Node3D] = []
var guards: Array[GuardEnemy] = []

func _ready() -> void:
	_setup_environment()
	_build_city()
	_create_mentor()
	_create_letter()
	_create_player()
	_create_guards()
	_create_mobile_hud()
	_update_mission_text()

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact"):
		_try_interact()

func _setup_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.18, 0.31, 0.43)
	sky_mat.sky_horizon_color = Color(0.78, 0.68, 0.53)
	sky_mat.ground_bottom_color = Color(0.22, 0.19, 0.16)
	sky_mat.ground_horizon_color = Color(0.62, 0.52, 0.4)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.68, 0.66, 0.61)
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _build_city() -> void:
	_add_box("Ground", Vector3(0, -0.35, 0), Vector3(110, 0.7, 110), Color(0.55, 0.43, 0.30), true)
	_add_box("MainStreet", Vector3(0, 0.015, 0), Vector3(8, 0.04, 82), Color(0.68, 0.57, 0.43), false)
	_add_box("NorthWall", Vector3(0, 2.2, -48), Vector3(100, 4.4, 2), Color(0.57, 0.40, 0.28), true)
	_add_box("SouthWall", Vector3(0, 2.2, 48), Vector3(100, 4.4, 2), Color(0.57, 0.40, 0.28), true)
	_add_box("EastWall", Vector3(49, 2.2, 0), Vector3(2, 4.4, 96), Color(0.57, 0.40, 0.28), true)
	_add_box("WestWall", Vector3(-49, 2.2, 0), Vector3(2, 4.4, 96), Color(0.57, 0.40, 0.28), true)
	var positions := [
		Vector3(-15, 0, -18), Vector3(15, 0, -18), Vector3(-20, 0, 2),
		Vector3(19, 0, 5), Vector3(-14, 0, 22), Vector3(16, 0, 26),
		Vector3(-31, 0, -25), Vector3(31, 0, -28), Vector3(-32, 0, 20),
		Vector3(32, 0, 18), Vector3(-5, 0, -34), Vector3(9, 0, 36)
	]
	for i in range(positions.size()):
		var p: Vector3 = positions[i]
		var width := 7.0 + float(i % 3)
		var depth := 6.0 + float((i + 1) % 3)
		_add_box("MudBrickHouse_%02d" % i, p + Vector3(0, 2.0, 0), Vector3(width, 4.0, depth), Color(0.62, 0.47, 0.34), true)
		_add_box("Roof_%02d" % i, p + Vector3(0, 4.12, 0), Vector3(width + 0.35, 0.25, depth + 0.35), Color(0.42, 0.32, 0.25), false)
		_add_box("Door_%02d" % i, p + Vector3(0, 0.95, depth * 0.5 + 0.03), Vector3(1.25, 1.9, 0.12), Color(0.22, 0.14, 0.09), false)
	_add_box("CitadelBase", Vector3(0, 2.0, -39), Vector3(23, 4, 10), Color(0.50, 0.35, 0.25), true)
	for x in [-10.0, 10.0]:
		for z in [-43.0, -35.0]:
			_add_cylinder("CitadelTower", Vector3(x, 4.0, z), 2.0, 8.0, Color(0.57, 0.39, 0.27), true)
	_add_box("CitadelRoof", Vector3(0, 4.25, -39), Vector3(20, 0.5, 8), Color(0.37, 0.28, 0.22), false)
	for i in range(8):
		var x := -28.0 + float(i) * 8.0
		_add_cylinder("TreeTrunk", Vector3(x, 1.1, 10), 0.28, 2.2, Color(0.28, 0.18, 0.11), false)
		_add_sphere("TreeCanopy", Vector3(x, 2.8, 10), 1.5, Color(0.20, 0.31, 0.19))
	for i in range(5):
		var x := -17.0 + float(i) * 8.5
		_add_box("MarketAwning", Vector3(x, 3.0, -2), Vector3(5.0, 0.18, 4.0), Color(0.48, 0.20 + 0.04 * i, 0.13), false)

func _create_mentor() -> void:
	var mentor := _add_sphere("Mentor", mentor_position + Vector3(0, 1.0, 0), 0.65, Color(0.24, 0.30, 0.35))
	var label := Label3D.new()
	label.text = "استاد"
	label.position = Vector3(0, 1.2, 0)
	label.font_size = 34
	mentor.add_child(label)
	interactables.append(mentor)

func _create_letter() -> void:
	var marker := _add_sphere("LetterMarker", letter_position + Vector3(0, 0.8, 0), 0.42, Color(0.82, 0.68, 0.28))
	var label := Label3D.new()
	label.text = "نامه"
	label.position = Vector3(0, 0.9, 0)
	label.font_size = 30
	marker.add_child(label)
	marker.visible = false
	interactables.append(marker)

func _create_player() -> void:
	player = PLAYER_SCENE.instantiate()
	player.position = Vector3(0, 0.1, 9)
	add_child(player)
	player.attack_requested.connect(_on_player_attack)
	player.health_changed.connect(_on_player_health_changed)

func _create_guards() -> void:
	var positions := [Vector3(-13, 0.1, -3), Vector3(22, 0.1, -14), Vector3(-27, 0.1, 27)]
	for position in positions:
		var guard := ENEMY_SCENE.instantiate() as GuardEnemy
		guard.position = position
		guard.player = player
		add_child(guard)
		guard.defeated.connect(_on_guard_defeated)
		guards.append(guard)

func _on_player_attack() -> void:
	var forward := -player.global_basis.z
	var target: GuardEnemy = null
	var best_distance := 2.8
	for guard in guards:
		if not is_instance_valid(guard):
			continue
		var offset := guard.global_position - player.global_position
		var distance := offset.length()
		if distance < best_distance and forward.dot(offset.normalized()) > 0.15:
			best_distance = distance
			target = guard
	if target != null:
		target.take_damage(25.0)

func _on_guard_defeated() -> void:
	guards = guards.filter(func(g): return is_instance_valid(g))

func _on_player_health_changed(current: float, maximum: float) -> void:
	if health_label != null:
		health_label.text = "سلامتی: %d / %d" % [int(current), int(maximum)]

func _create_mobile_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 16)
	panel.size = Vector2(520, 126)
	layer.add_child(panel)
	var labels := VBoxContainer.new()
	panel.add_child(labels)
	hud_label = Label.new()
	hud_label.text = "PROTOCOL ZERO  |  هرات، ۱۴۸۰ میلادی"
	hud_label.add_theme_font_size_override("font_size", 22)
	labels.add_child(hud_label)
	mission_label = Label.new()
	mission_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mission_label.add_theme_font_size_override("font_size", 17)
	labels.add_child(mission_label)
	health_label = Label.new()
	health_label.add_theme_font_size_override("font_size", 17)
	labels.add_child(health_label)
	if player != null:
		health_label.text = "سلامتی: %d / %d" % [int(player.health), int(player.max_health)]
	_make_hold_button(layer, "↑", "move_forward", Vector2(38, -208), false)
	_make_hold_button(layer, "←", "move_left", Vector2(0, -148), false)
	_make_hold_button(layer, "↓", "move_back", Vector2(38, -148), false)
	_make_hold_button(layer, "→", "move_right", Vector2(76, -148), false)
	_make_hold_button(layer, "حمله", "attack", Vector2(-190, -150), true)
	var camera_button := _make_button(layer, "دوربین", Vector2(-104, -230), true)
	camera_button.pressed.connect(player.toggle_camera)
	var interact_button := _make_button(layer, "تعامل", Vector2(-104, -82), true)
	interact_button.pressed.connect(_try_interact)

func _make_hold_button(layer: CanvasLayer, caption: String, action: String, offset: Vector2, right_side: bool) -> void:
	var button := _make_button(layer, caption, offset, right_side)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	button.mouse_exited.connect(func(): Input.action_release(action))

func _make_button(layer: CanvasLayer, caption: String, offset: Vector2, right_side: bool) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(72, 64)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 19)
	if right_side:
		button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	else:
		button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	button.position = offset
	button.size = Vector2(72, 64)
	layer.add_child(button)
	return button

func _try_interact() -> void:
	if player == null:
		return
	if mission_stage == 0 and player.global_position.distance_to(mentor_position) < 3.4:
		mission_stage = 1
		interactables[1].visible = true
		_update_mission_text()
	elif mission_stage == 1 and player.global_position.distance_to(letter_position) < 3.4:
		mission_stage = 2
		interactables[1].visible = false
		_update_mission_text()
	elif mission_stage == 2 and player.global_position.distance_to(mentor_position) < 3.4:
		mission_stage = 3
		_update_mission_text()
	else:
		mission_label.text = "به هدف نزدیک‌تر شو و دوباره «تعامل» را بزن."

func _update_mission_text() -> void:
	match mission_stage:
		0:
			mission_label.text = "مأموریت: به استاد در بازار نزدیک شو و با او صحبت کن."
		1:
			mission_label.text = "مأموریت: نامه پنهان‌شده در کنار دژ را پیدا کن."
		2:
			mission_label.text = "مأموریت: نامه را به استاد بازگردان."
		3:
			mission_label.text = "مأموریت نخست تکمیل شد. هرات هنوز رازهای زیادی دارد."

func _add_box(object_name: String, pos: Vector3, dimensions: Vector3, color: Color, solid: bool) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = object_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	mesh_instance.material_override = _material(color)
	add_child(mesh_instance)
	if solid:
		var body := StaticBody3D.new()
		body.position = pos
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = dimensions
		collision.shape = shape
		body.add_child(collision)
		add_child(body)
	return mesh_instance

func _add_cylinder(object_name: String, pos: Vector3, radius: float, height: float, color: Color, solid: bool) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = object_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = _material(color)
	add_child(instance)
	if solid:
		var body := StaticBody3D.new()
		body.position = pos
		var collision := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = radius
		shape.height = height
		collision.shape = shape
		body.add_child(collision)
		add_child(body)
	return instance

func _add_sphere(object_name: String, pos: Vector3, radius: float, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = object_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = _material(color)
	add_child(instance)
	return instance

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	return material

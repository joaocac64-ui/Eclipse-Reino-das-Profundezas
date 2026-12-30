extends Node3D

const SAVE_PATH := "user://eclipse_progress.cfg"
const PLAYER_START := -8.0
const WORLD_LIMIT := 108.0
const MAX_HEALTH := 5
const GRAVITY := 24.0
const WALK_SPEED := 5.4
const JUMP_STRENGTH := 9.6
const DOUBLE_JUMP_STRENGTH := 8.7

var player: CharacterBody3D
var hero_visual: Node3D
var pulse_visual: MeshInstance3D
var camera: Camera3D
var world_root: Node3D
var ui_root: Control
var menu_overlay: ColorRect
var menu_title: Label
var menu_body: Label
var menu_primary: Button
var menu_secondary: Button
var health_label: Label
var lights_label: Label
var zone_label: Label
var boss_bar: ProgressBar
var boss_label: Label
var toast_label: Label
var pause_button: Button
var touch_root: Control

var enemies: Array = []
var pickups: Array = []
var projectiles: Array = []
var particles: Array = []
var boss: Node3D
var boss_health := 12
var boss_active := false
var boss_attack_clock := 2.0

var health := MAX_HEALTH
var lights_found := 0
var checkpoint_x := PLAYER_START
var jump_count := 0
var face_direction := 1.0
var dash_timer := 0.0
var dash_cooldown := 0.0
var pulse_timer := 0.0
var pulse_cooldown := 0.0
var invulnerability := 0.0
var game_time := 0.0
var toast_time := 0.0

var game_started := false
var game_paused := false
var game_finished := false
var menu_mode := "start"

var move_left_touch := false
var move_right_touch := false
var jump_requested := false

var mat_stone: StandardMaterial3D
var mat_stone_light: StandardMaterial3D
var mat_dark: StandardMaterial3D
var mat_armor: StandardMaterial3D
var mat_ivory: StandardMaterial3D
var mat_violet: StandardMaterial3D
var mat_teal: StandardMaterial3D
var mat_root: StandardMaterial3D
var mat_mushroom: StandardMaterial3D
var mat_gold: StandardMaterial3D
var mat_cape: StandardMaterial3D

func _ready() -> void:
	_setup_input()
	_setup_materials()
	_build_environment()
	_build_world()
	_build_player()
	_build_creatures()
	_build_pickups()
	_build_boss()
	_build_camera()
	_build_ui()
	_load_progress()
	_refresh_hud()
	_show_menu("start")

func _setup_input() -> void:
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_left", KEY_LEFT)
	_add_key_action("move_right", KEY_D)
	_add_key_action("move_right", KEY_RIGHT)
	_add_key_action("jump", KEY_SPACE)
	_add_key_action("jump", KEY_W)
	_add_key_action("jump", KEY_UP)
	_add_key_action("pulse", KEY_J)
	_add_key_action("pulse", KEY_F)
	_add_key_action("dash", KEY_K)
	_add_key_action("pause", KEY_ESCAPE)
	_add_key_action("pause", KEY_P)

func _add_key_action(action_name: String, key_code: int) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var key_event := InputEventKey.new()
	key_event.physical_keycode = key_code
	InputMap.action_add_event(action_name, key_event)

func _setup_materials() -> void:
	mat_stone = _material(Color("25283e"))
	mat_stone_light = _material(Color("46415e"))
	mat_dark = _material(Color("111426"))
	mat_armor = _material(Color("55506d"))
	mat_ivory = _material(Color("e7e0f0"))
	mat_violet = _material(Color("9870ef"), Color("7442d6"), 2.2)
	mat_teal = _material(Color("79e6d9"), Color("25b8a9"), 2.0)
	mat_root = _material(Color("1b3038"))
	mat_mushroom = _material(Color("76539a"), Color("40205e"), 0.8)
	mat_gold = _material(Color("d2b6fa"), Color("8a5bc5"), 0.8, 0.45)
	mat_cape = _material(Color("573d76"))

func _material(color: Color, emission_color: Color = Color(0, 0, 0), emission_power: float = 0.0, metalness: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.68
	material.metallic = metalness
	if emission_power > 0.0:
		material.emission_enabled = true
		material.emission = emission_color
		material.emission_energy_multiplier = emission_power
	return material

func _mesh(parent: Node, geometry: Mesh, material: Material, at: Vector3 = Vector3.ZERO, scale: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = geometry
	instance.material_override = material
	instance.position = at
	instance.scale = scale
	parent.add_child(instance)
	return instance

func _box_mesh(size: Vector3) -> BoxMesh:
	var shape := BoxMesh.new()
	shape.size = size
	return shape

func _sphere_mesh(radius: float) -> SphereMesh:
	var shape := SphereMesh.new()
	shape.radius = radius
	shape.height = radius * 2.0
	shape.radial_segments = 32
	shape.rings = 20
	return shape

func _torus_mesh(inner: float, outer: float) -> TorusMesh:
	var shape := TorusMesh.new()
	shape.inner_radius = inner
	shape.outer_radius = outer
	shape.rings = 48
	shape.ring_segments = 12
	return shape

func _cylinder_mesh(bottom: float, top: float, height: float) -> CylinderMesh:
	var shape := CylinderMesh.new()
	shape.bottom_radius = bottom
	shape.top_radius = top
	shape.height = height
	shape.radial_segments = 24
	return shape

func _build_environment() -> void:
	var environment_node := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("090b18")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("77739f")
	environment.ambient_light_energy = 0.92
	environment.glow_enabled = true
	environment.glow_intensity = 0.72
	environment.glow_strength = 1.15
	environment.glow_bloom = 0.08
	environment.glow_hdr_threshold = 0.82
	environment.fog_enabled = true
	environment.fog_light_color = Color("252442")
	environment.fog_density = 0.012
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment_node.environment = environment
	add_child(environment_node)

	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	moon.light_color = Color("b7c9ff")
	moon.light_energy = 1.45
	moon.shadow_enabled = true
	add_child(moon)

	var fill := OmniLight3D.new()
	fill.position = Vector3(12, 8, 1)
	fill.light_color = Color("7555c8")
	fill.light_energy = 2.8
	fill.omni_range = 42.0
	add_child(fill)

func _build_world() -> void:
	world_root = Node3D.new()
	world_root.name = "World3D"
	add_child(world_root)

	_add_platform(3.0, 0.0, 30.0, 8.0)
	_add_platform(35.0, 0.0, 26.0, 8.0)
	_add_platform(64.0, 0.0, 24.0, 8.0)
	_add_platform(94.0, 0.0, 28.0, 8.0)

	_add_platform(11.0, 2.0, 5.2, 4.2)
	_add_platform(19.7, 1.15, 3.8, 4.0)
	_add_platform(28.0, 1.8, 5.0, 4.0)
	_add_platform(43.0, 2.1, 5.0, 4.0)
	_add_platform(49.8, 1.2, 3.8, 4.0)
	_add_platform(58.0, 2.1, 5.2, 4.2)
	_add_platform(68.0, 3.4, 4.2, 4.0)
	_add_platform(78.0, 1.2, 3.8, 4.0)
	_add_platform(84.0, 2.0, 5.2, 4.0)
	_add_platform(97.0, 2.5, 5.0, 4.0)

	var far_wall := _mesh(world_root, _box_mesh(Vector3(140, 32, 0.8)), _material(Color("101326")), Vector3(47, 7, -8))
	far_wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	for i in range(44):
		var x := -16.0 + float(i) * 3.0
		var height := 4.0 + fmod(float(i * 13), 5.0)
		var stalactite := _mesh(world_root, _cylinder_mesh(0.65, 0.02, height), mat_stone, Vector3(x, 11.0 - height * 0.5, -5.5))
		stalactite.rotation.z = PI
		_mesh(world_root, _sphere_mesh(1.0), mat_dark, Vector3(x + 0.8, -1.0, -6.8), Vector3(1.3, 0.8, 0.7))

	for i in range(19):
		var x := -13.0 + float(i) * 6.2
		var height := 4.8 + fmod(float(i * 7), 3.4)
		_add_column(x, -5.1, height)
		if i % 2 == 0:
			_add_glow_lamp(Vector3(x, height * 0.72, -4.1))

	for i in range(13):
		var x := -10.0 + float(i) * 9.5
		var arch := _mesh(world_root, _torus_mesh(1.8, 2.05), mat_stone_light, Vector3(x, 4.1, -5.8), Vector3(1.0, 1.15, 0.55))
		arch.rotation.x = PI * 0.5
		_add_static_box(Vector3(x - 1.9, 2.0, -5.7), Vector3(0.42, 4.0, 0.7), mat_stone)
		_add_static_box(Vector3(x + 1.9, 2.0, -5.7), Vector3(0.42, 4.0, 0.7), mat_stone)

	for i in range(38):
		var x := -14.0 + float(i) * 3.2
		var root_height := 2.8 + fmod(float(i * 11), 2.5)
		var root := _mesh(world_root, _cylinder_mesh(0.16, 0.025, root_height), mat_root, Vector3(x, 7.5, -4.0))
		root.rotation.z = sin(float(i)) * 0.18

	for i in range(34):
		var x := -12.0 + float(i) * 3.6
		_add_mushroom(Vector3(x, 0.08, 3.0))

	for i in range(22):
		var x := -12.0 + float(i) * 5.1
		_add_crystal_cluster(Vector3(x, 0.18, -2.4), 0.7 + fmod(float(i * 3), 0.6))

	for i in range(70):
		var star := _mesh(world_root, _sphere_mesh(0.035), _material(Color("c6b5ff"), Color("7d66d8"), 1.0), Vector3(-14.0 + float(i) * 1.8, 2.0 + fmod(float(i * 17), 11.0), -7.0))
		star.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	_add_checkpoint_pedestal(38.0)
	_add_checkpoint_pedestal(72.0)

func _add_platform(center_x: float, top_y: float, width: float, depth: float) -> void:
	var body := StaticBody3D.new()
	body.position = Vector3(center_x, top_y - 0.28, 0.0)
	world_root.add_child(body)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(width, 0.56, depth)
	collision.shape = shape
	body.add_child(collision)

	_mesh(body, _box_mesh(Vector3(width, 0.56, depth)), mat_stone_light)
	_mesh(body, _box_mesh(Vector3(width, 0.075, depth + 0.08)), mat_stone, Vector3(0, 0.27, 0))
	for j in range(int(width / 1.4)):
		_mesh(body, _sphere_mesh(0.1), mat_violet, Vector3(-width * 0.5 + 0.7 + float(j) * 1.4, 0.25, depth * 0.5 + 0.06), Vector3(0.7, 1.25, 0.7))

func _add_static_box(at: Vector3, size: Vector3, material: Material) -> void:
	var body := StaticBody3D.new()
	body.position = at
	world_root.add_child(body)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	_mesh(body, _box_mesh(size), material)

func _add_column(x: float, z: float, height: float) -> void:
	_mesh(world_root, _box_mesh(Vector3(0.72, height, 0.8)), mat_stone, Vector3(x, height * 0.5, z))
	_mesh(world_root, _box_mesh(Vector3(1.0, 0.28, 1.08)), mat_stone_light, Vector3(x, height, z))
	_mesh(world_root, _box_mesh(Vector3(1.0, 0.26, 1.08)), mat_stone_light, Vector3(x, 0.14, z))
	for i in range(3):
		_mesh(world_root, _box_mesh(Vector3(0.05, height * 0.68, 0.04)), mat_armor, Vector3(x - 0.18 + float(i) * 0.18, height * 0.48, z + 0.42))

func _add_glow_lamp(at: Vector3) -> void:
	_mesh(world_root, _sphere_mesh(0.22), mat_violet, at, Vector3(0.8, 1.0, 0.8))
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = Color("9b72ff")
	light.light_energy = 1.15
	light.omni_range = 7.0
	world_root.add_child(light)

func _add_mushroom(at: Vector3) -> void:
	_mesh(world_root, _cylinder_mesh(0.10, 0.07, 0.52), _material(Color("78958d")), at + Vector3(0, 0.26, 0))
	var cap := _mesh(world_root, _sphere_mesh(0.3), mat_mushroom, at + Vector3(0, 0.56, 0), Vector3(1.0, 0.55, 1.0))
	cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _add_crystal_cluster(at: Vector3, factor: float) -> void:
	for i in range(3):
		var crystal := _mesh(world_root, _cylinder_mesh(0.22, 0.015, 0.9), mat_violet, at + Vector3((float(i) - 1.0) * 0.28, 0.35 + float(i % 2) * 0.18, 0.0), Vector3(0.7, factor, 0.7))
		crystal.rotation.z = (float(i) - 1.0) * 0.18

func _add_checkpoint_pedestal(x: float) -> void:
	_mesh(world_root, _cylinder_mesh(0.75, 0.9, 0.42), mat_stone_light, Vector3(x, 0.21, 0.0))
	_mesh(world_root, _torus_mesh(0.5, 0.61), mat_gold, Vector3(x, 0.48, 0.0))
	_mesh(world_root, _sphere_mesh(0.23), mat_teal, Vector3(x, 1.0, 0.0))

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Nero"
	player.position = Vector3(PLAYER_START, 0.05, 0)
	add_child(player)

	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.31
	capsule.height = 1.78
	collision.shape = capsule
	collision.position.y = 0.89
	player.add_child(collision)

	hero_visual = Node3D.new()
	player.add_child(hero_visual)

	_mesh(hero_visual, CapsuleMesh.new(), mat_dark, Vector3(0, 1.0, 0), Vector3(0.72, 0.72, 0.72))
	_mesh(hero_visual, _sphere_mesh(0.39), mat_armor, Vector3(0, 1.26, -0.015), Vector3(1.0, 1.05, 0.78))
	_mesh(hero_visual, _sphere_mesh(0.42), mat_ivory, Vector3(0, 1.88, 0), Vector3(1.0, 0.88, 0.78))
	_mesh(hero_visual, _sphere_mesh(0.28), mat_dark, Vector3(0, 1.84, -0.31), Vector3(1.0, 0.42, 0.28))
	_mesh(hero_visual, _cylinder_mesh(0.15, 0.0, 0.62), mat_ivory, Vector3(-0.37, 2.35, 0.02)).rotation.z = -0.38
	_mesh(hero_visual, _cylinder_mesh(0.15, 0.0, 0.62), mat_ivory, Vector3(0.37, 2.35, 0.02)).rotation.z = 0.38
	_mesh(hero_visual, _cylinder_mesh(0.52, 0.12, 0.55), mat_cape, Vector3(0, 0.68, 0.28), Vector3(1.0, 1.0, 0.7)).rotation.x = PI
	_mesh(hero_visual, _sphere_mesh(0.07), mat_teal, Vector3(-0.16, 1.95, -0.47))
	_mesh(hero_visual, _sphere_mesh(0.07), mat_teal, Vector3(0.16, 1.95, -0.47))
	_mesh(hero_visual, _sphere_mesh(0.2), mat_gold, Vector3(0, 1.47, -0.36))

	var focus := Node3D.new()
	focus.name = "ResonanceFocus"
	focus.position = Vector3(0.62, 1.08, -0.28)
	hero_visual.add_child(focus)
	_mesh(focus, _torus_mesh(0.22, 0.29), mat_gold)
	_mesh(focus, _sphere_mesh(0.18), mat_teal, Vector3(0, 0, -0.04))
	_mesh(focus, _torus_mesh(0.39, 0.42), mat_violet).rotation.x = PI * 0.5

	pulse_visual = _mesh(hero_visual, _torus_mesh(0.75, 0.82), mat_teal, Vector3(0.9, 0.98, -0.2), Vector3(0.1, 0.1, 0.1))
	pulse_visual.rotation.x = PI * 0.5
	pulse_visual.visible = false

func _build_creatures() -> void:
	_spawn_creature(7.0, "Eco", 4.5, 10.0, 2)
	_spawn_creature(32.0, "Vigia", 29.0, 35.0, 3)
	_spawn_creature(57.0, "Eco", 54.0, 61.0, 2)
	_spawn_creature(74.0, "Vigia", 72.0, 76.0, 3)
	_spawn_creature(88.0, "Eco", 85.0, 90.0, 2)

func _spawn_creature(x: float, kind: String, min_x: float, max_x: float, hp: int) -> void:
	var creature := Node3D.new()
	creature.name = kind
	creature.position = Vector3(x, 0.0, 0.0)
	world_root.add_child(creature)
	var body_material := _material(Color("524363")) if kind == "Vigia" else _material(Color("3c5260"))
	_mesh(creature, _sphere_mesh(0.48), body_material, Vector3(0, 0.67, 0), Vector3(1.0, 0.78, 0.82))
	_mesh(creature, _sphere_mesh(0.25), mat_dark, Vector3(0, 0.76, -0.32), Vector3(1.0, 0.56, 0.42))
	_mesh(creature, _sphere_mesh(0.075), _material(Color("ff9b9e"), Color("ff596f"), 2.0), Vector3(-0.13, 0.81, -0.49))
	_mesh(creature, _sphere_mesh(0.075), _material(Color("ff9b9e"), Color("ff596f"), 2.0), Vector3(0.13, 0.81, -0.49))
	_mesh(creature, _torus_mesh(0.4, 0.43), mat_violet, Vector3(0, 0.12, 0)).rotation.x = PI * 0.5
	if kind == "Vigia":
		_mesh(creature, _cylinder_mesh(0.12, 0.0, 0.36), mat_gold, Vector3(-0.27, 1.12, 0))
		_mesh(creature, _cylinder_mesh(0.12, 0.0, 0.36), mat_gold, Vector3(0.27, 1.12, 0))
	enemies.append({
		"node": creature,
		"kind": kind,
		"hp": hp,
		"max_hp": hp,
		"spawn_x": x,
		"min_x": min_x,
		"max_x": max_x,
		"direction": 1.0,
		"speed": 1.1 if kind == "Vigia" else 1.45,
		"phase": randf() * 6.0
	})

func _build_pickups() -> void:
	var points: Array[Vector3] = [
		Vector3(4.0, 1.35, 0.0),
		Vector3(11.0, 3.2, 0.0),
		Vector3(29.0, 2.9, 0.0),
		Vector3(43.0, 3.25, 0.0),
		Vector3(61.0, 3.25, 0.0),
		Vector3(85.0, 3.15, 0.0)
	]
	for i in range(points.size()):
		var group := Node3D.new()
		group.name = "LuzPerdida_%d" % (i + 1)
		world_root.add_child(group)
		_mesh(group, _sphere_mesh(0.25), mat_teal)
		_mesh(group, _torus_mesh(0.34, 0.39), mat_gold).rotation.x = PI * 0.5
		_mesh(group, _sphere_mesh(0.08), mat_ivory, Vector3(0, 0, -0.14))
		group.position = points[i]
		pickups.append({
			"node": group,
			"base_y": points[i].y,
			"phase": randf() * 6.0,
			"collected": false
		})

func _build_boss() -> void:
	boss = Node3D.new()
	boss.name = "GuardiaoDoEclipse"
	boss.position = Vector3(97.0, 0.0, 0.0)
	world_root.add_child(boss)

	_mesh(boss, _sphere_mesh(1.0), _material(Color("40364e"), Color("20132e"), 0.3), Vector3(0, 1.9, 0), Vector3(1.15, 1.22, 0.82))
	_mesh(boss, _sphere_mesh(0.68), mat_dark, Vector3(0, 3.05, 0), Vector3(1.0, 1.08, 0.8))
	_mesh(boss, _box_mesh(Vector3(0.78, 0.28, 0.22)), mat_armor, Vector3(0, 3.0, -0.61))
	_mesh(boss, _sphere_mesh(0.13), _material(Color("ffa6ec"), Color("ff62c9"), 2.0), Vector3(-0.22, 3.06, -0.76))
	_mesh(boss, _sphere_mesh(0.13), _material(Color("ffa6ec"), Color("ff62c9"), 2.0), Vector3(0.22, 3.06, -0.76))
	_mesh(boss, _cylinder_mesh(0.2, 0.0, 0.95), mat_gold, Vector3(-0.57, 3.68, 0)).rotation.z = -0.4
	_mesh(boss, _cylinder_mesh(0.2, 0.0, 0.95), mat_gold, Vector3(0.57, 3.68, 0)).rotation.z = 0.4
	_mesh(boss, _torus_mesh(0.78, 0.9), mat_violet, Vector3(0, 2.38, 0), Vector3(1.0, 1.0, 0.6)).rotation.x = PI * 0.5
	_mesh(boss, _sphere_mesh(0.33), mat_teal, Vector3(0, 2.0, -0.7))

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.name = "GameCamera"
	camera.position = Vector3(0, 5.5, 18.0)
	camera.fov = 44.0
	camera.current = true
	add_child(camera)
	camera.look_at(Vector3(0, 2.2, 0), Vector3.UP)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)

	ui_root = Control.new()
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_PASS
	layer.add_child(ui_root)

	var brand := Label.new()
	brand.text = "E C L I P S E\nO ÚLTIMO FOCO"
	brand.position = Vector2(22, 16)
	brand.add_theme_font_size_override("font_size", 15)
	brand.add_theme_color_override("font_color", Color("eee8ff"))
	ui_root.add_child(brand)

	zone_label = Label.new()
	zone_label.position = Vector2(22, 70)
	zone_label.add_theme_font_size_override("font_size", 12)
	zone_label.add_theme_color_override("font_color", Color("c1b8dd"))
	ui_root.add_child(zone_label)

	lights_label = Label.new()
	lights_label.anchor_left = 1.0
	lights_label.anchor_right = 1.0
	lights_label.offset_left = -210
	lights_label.offset_right = -20
	lights_label.offset_top = 18
	lights_label.offset_bottom = 48
	lights_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lights_label.add_theme_font_size_override("font_size", 14)
	lights_label.add_theme_color_override("font_color", Color("e1d6ff"))
	ui_root.add_child(lights_label)

	health_label = Label.new()
	health_label.anchor_left = 1.0
	health_label.anchor_right = 1.0
	health_label.offset_left = -210
	health_label.offset_right = -20
	health_label.offset_top = 48
	health_label.offset_bottom = 74
	health_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	health_label.add_theme_font_size_override("font_size", 14)
	health_label.add_theme_color_override("font_color", Color("f3b6dc"))
	ui_root.add_child(health_label)

	boss_label = Label.new()
	boss_label.anchor_left = 0.5
	boss_label.anchor_right = 0.5
	boss_label.offset_left = -135
	boss_label.offset_right = 135
	boss_label.offset_top = 16
	boss_label.offset_bottom = 38
	boss_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_label.text = "GUARDIÃO DO ECLIPSE"
	boss_label.add_theme_font_size_override("font_size", 11)
	boss_label.visible = false
	ui_root.add_child(boss_label)

	boss_bar = ProgressBar.new()
	boss_bar.anchor_left = 0.5
	boss_bar.anchor_right = 0.5
	boss_bar.offset_left = -125
	boss_bar.offset_right = 125
	boss_bar.offset_top = 40
	boss_bar.offset_bottom = 50
	boss_bar.max_value = 12
	boss_bar.value = 12
	boss_bar.show_percentage = false
	boss_bar.visible = false
	ui_root.add_child(boss_bar)

	toast_label = Label.new()
	toast_label.anchor_left = 0.5
	toast_label.anchor_right = 0.5
	toast_label.anchor_top = 0.2
	toast_label.anchor_bottom = 0.2
	toast_label.offset_left = -220
	toast_label.offset_right = 220
	toast_label.offset_top = 0
	toast_label.offset_bottom = 34
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.add_theme_font_size_override("font_size", 20)
	toast_label.add_theme_color_override("font_color", Color("eadcff"))
	toast_label.visible = false
	ui_root.add_child(toast_label)

	pause_button = Button.new()
	pause_button.text = "Ⅱ"
	pause_button.anchor_left = 1.0
	pause_button.anchor_right = 1.0
	pause_button.offset_left = -66
	pause_button.offset_right = -16
	pause_button.offset_top = 82
	pause_button.offset_bottom = 132
	pause_button.add_theme_font_size_override("font_size", 22)
	ui_root.add_child(pause_button)
	pause_button.pressed.connect(_toggle_pause)

	var help := Label.new()
	help.anchor_left = 0.5
	help.anchor_right = 0.5
	help.anchor_top = 1.0
	help.anchor_bottom = 1.0
	help.offset_left = -230
	help.offset_right = 230
	help.offset_top = -30
	help.offset_bottom = -8
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.text = "A / D mover   •   ESPAÇO pular   •   J luz   •   K esquiva"
	help.add_theme_font_size_override("font_size", 10)
	help.add_theme_color_override("font_color", Color("b7b1ce"))
	ui_root.add_child(help)

	_build_touch_controls()

	menu_overlay = ColorRect.new()
	menu_overlay.color = Color(0.025, 0.025, 0.065, 0.93)
	menu_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	ui_root.add_child(menu_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(330, 285)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("111326")
	panel_style.border_color = Color("9e83cf")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(18)
	panel_style.content_margin_left = 26
	panel_style.content_margin_right = 26
	panel_style.content_margin_top = 25
	panel_style.content_margin_bottom = 25
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 12)
	panel.add_child(stack)

	menu_title = Label.new()
	menu_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_title.add_theme_font_size_override("font_size", 31)
	menu_title.add_theme_color_override("font_color", Color("eee5ff"))
	stack.add_child(menu_title)

	menu_body = Label.new()
	menu_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	menu_body.custom_minimum_size = Vector2(275, 82)
	menu_body.add_theme_font_size_override("font_size", 13)
	menu_body.add_theme_color_override("font_color", Color("c8c1dc"))
	stack.add_child(menu_body)

	menu_primary = Button.new()
	menu_primary.custom_minimum_size = Vector2(0, 48)
	menu_primary.add_theme_font_size_override("font_size", 15)
	menu_primary.pressed.connect(_on_primary_pressed)
	stack.add_child(menu_primary)

	menu_secondary = Button.new()
	menu_secondary.text = "RECOMEÇAR DO INÍCIO"
	menu_secondary.custom_minimum_size = Vector2(0, 42)
	menu_secondary.add_theme_font_size_override("font_size", 13)
	menu_secondary.pressed.connect(_on_secondary_pressed)
	stack.add_child(menu_secondary)

func _build_touch_controls() -> void:
	touch_root = Control.new()
	touch_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	touch_root.mouse_filter = Control.MOUSE_FILTER_PASS
	ui_root.add_child(touch_root)
	touch_root.visible = OS.has_feature("mobile")

	var left := _touch_button("◀", false, 18, -112, 86, -44)
	left.button_down.connect(_set_left.bind(true))
	left.button_up.connect(_set_left.bind(false))
	var right := _touch_button("▶", false, 94, -112, 162, -44)
	right.button_down.connect(_set_right.bind(true))
	right.button_up.connect(_set_right.bind(false))

	var pulse := _touch_button("✦", true, -224, -112, -156, -44)
	pulse.pressed.connect(_do_pulse)
	var dash := _touch_button("➤", true, -148, -112, -80, -44)
	dash.pressed.connect(_start_dash)
	var jump := _touch_button("↑", true, -72, -112, -4, -44)
	jump.pressed.connect(_request_jump)

func _touch_button(caption: String, right_side: bool, left_offset: float, top_offset: float, right_offset: float, bottom_offset: float) -> Button:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 23)
	button.add_theme_color_override("font_color", Color("f6f0ff"))
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.15, 0.14, 0.25, 0.86)
	style.border_color = Color(0.78, 0.69, 0.97, 0.72)
	style.set_border_width_all(1)
	style.set_corner_radius_all(34)
	button.add_theme_stylebox_override("normal", style)
	var pressed_style := style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = Color(0.36, 0.26, 0.53, 0.96)
	button.add_theme_stylebox_override("pressed", pressed_style)
	button.add_theme_stylebox_override("hover", pressed_style)
	if right_side:
		button.anchor_left = 1.0
		button.anchor_right = 1.0
	else:
		button.anchor_left = 0.0
		button.anchor_right = 0.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = left_offset
	button.offset_top = top_offset
	button.offset_right = right_offset
	button.offset_bottom = bottom_offset
	touch_root.add_child(button)
	return button

func _set_left(value: bool) -> void:
	move_left_touch = value

func _set_right(value: bool) -> void:
	move_right_touch = value

func _request_jump() -> void:
	jump_requested = true

func _show_menu(mode: String) -> void:
	menu_mode = mode
	menu_overlay.visible = true
	match mode:
		"start":
			menu_title.text = "ECLIPSE"
			menu_body.text = "A última luz está desaparecendo. Atravesse ruínas esquecidas, reúna os seis focos e descubra o segredo que dorme no coração do Eclipse."
			menu_primary.text = "COMEÇAR A JORNADA"
			menu_secondary.visible = false
		"pause":
			menu_title.text = "PAUSADO"
			menu_body.text = "Sua jornada está parada. Retorne quando estiver pronto."
			menu_primary.text = "CONTINUAR"
			menu_secondary.text = "RECOMEÇAR DO INÍCIO"
			menu_secondary.visible = true
		"gameover":
			menu_title.text = "A LUZ SE APAGOU"
			menu_body.text = "Você chegou ao limite desta tentativa. O último ponto de luz continua salvo."
			menu_primary.text = "TENTAR NOVAMENTE"
			menu_secondary.visible = false
		"victory":
			menu_title.text = "REINO ILUMINADO"
			menu_body.text = "O Guardião se acalmou e a luz voltou ao coração das profundezas. Jornada concluída!"
			menu_primary.text = "JOGAR NOVAMENTE"
			menu_secondary.visible = false

func _on_primary_pressed() -> void:
	match menu_mode:
		"start":
			_begin_game()
		"pause":
			_begin_game()
		"gameover":
			_respawn_at_checkpoint()
			_begin_game()
		"victory":
			_reset_game()
			_begin_game()

func _on_secondary_pressed() -> void:
	if menu_mode == "pause":
		_reset_game()
		_begin_game()

func _begin_game() -> void:
	game_started = true
	game_paused = false
	menu_overlay.visible = false
	_show_toast("Explore as profundezas.")

func _toggle_pause() -> void:
	if not game_started or game_finished:
		return
	if game_paused:
		_begin_game()
	else:
		game_paused = true
		_show_menu("pause")

func _reset_game() -> void:
	health = MAX_HEALTH
	lights_found = 0
	checkpoint_x = PLAYER_START
	jump_count = 0
	face_direction = 1.0
	player.velocity = Vector3.ZERO
	player.position = Vector3(PLAYER_START, 0.05, 0)
	game_finished = false
	boss_active = false
	boss_health = 12
	boss_attack_clock = 2.0
	boss.position = Vector3(97, 0, 0)
	boss.visible = true
	boss_bar.visible = false
	boss_label.visible = false
	for enemy in enemies:
		var node: Node3D = enemy["node"]
		node.visible = true
		node.position.x = enemy["spawn_x"]
		enemy["hp"] = enemy["max_hp"]
		enemy["direction"] = 1.0
	for pickup in pickups:
		pickup["collected"] = false
		pickup["node"].visible = true
	for projectile in projectiles:
		projectile["node"].queue_free()
	projectiles.clear()
	_save_progress()
	_refresh_hud()

func _respawn_at_checkpoint() -> void:
	health = MAX_HEALTH
	player.position = Vector3(checkpoint_x, 0.05, 0)
	player.velocity = Vector3.ZERO
	jump_count = 0
	invulnerability = 1.5
	game_finished = false
	_refresh_hud()

func _show_toast(message: String) -> void:
	toast_label.text = message
	toast_label.visible = true
	toast_time = 1.8

func _refresh_hud() -> void:
	if is_instance_valid(health_label):
		health_label.text = "Luz: " + "◆ ".repeat(health)
	if is_instance_valid(lights_label):
		lights_label.text = "FRAGMENTOS  %d / 6" % lights_found
	if is_instance_valid(boss_bar):
		boss_bar.value = boss_health

func _update_zone_label() -> void:
	if not is_instance_valid(zone_label) or not is_instance_valid(player):
		return
	var x := player.position.x
	if x < 22.0:
		zone_label.text = "ENTRADA DAS RUÍNAS"
	elif x < 52.0:
		zone_label.text = "PASSAGEM DOS ECOS"
	elif x < 80.0:
		zone_label.text = "JARDIM SUBMERSO"
	else:
		zone_label.text = "SANTUÁRIO DO ECLIPSE"

func _physics_process(delta: float) -> void:
	if not game_started or game_paused or game_finished:
		return
	game_time += delta

	if Input.is_action_just_pressed("pause"):
		_toggle_pause()
		return
	if Input.is_action_just_pressed("pulse"):
		_do_pulse()
	if Input.is_action_just_pressed("dash"):
		_start_dash()

	var direction := 0.0
	if Input.is_action_pressed("move_left") or move_left_touch:
		direction -= 1.0
	if Input.is_action_pressed("move_right") or move_right_touch:
		direction += 1.0
	if direction != 0.0:
		face_direction = sign(direction)

	if player.is_on_floor():
		jump_count = 0
	if not player.is_on_floor():
		player.velocity.y -= GRAVITY * delta

	if dash_timer > 0.0:
		dash_timer = maxf(0.0, dash_timer - delta)
		player.velocity.x = face_direction * 13.0
		player.velocity.y = minf(player.velocity.y, 1.0)
	else:
		player.velocity.x = move_toward(player.velocity.x, direction * WALK_SPEED, 25.0 * delta)

	var wants_jump := jump_requested or Input.is_action_just_pressed("jump")
	jump_requested = false
	if wants_jump and jump_count < 2:
		player.velocity.y = JUMP_STRENGTH if jump_count == 0 else DOUBLE_JUMP_STRENGTH
		jump_count += 1

	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	pulse_cooldown = maxf(0.0, pulse_cooldown - delta)
	pulse_timer = maxf(0.0, pulse_timer - delta)
	invulnerability = maxf(0.0, invulnerability - delta)

	player.move_and_slide()
	player.position.x = clampf(player.position.x, -12.0, WORLD_LIMIT)
	if player.position.y < -7.0:
		_respawn_at_checkpoint()

	_update_enemies(delta)
	_update_pickups(delta)
	_update_checkpoints()
	_update_boss(delta)
	_update_projectiles(delta)
	_update_particles(delta)
	_update_zone_label()
	_refresh_hud()

func _process(delta: float) -> void:
	if is_instance_valid(player) and is_instance_valid(camera):
		var portrait := get_viewport().get_visible_rect().size.y > get_viewport().get_visible_rect().size.x
		var desired_x := clampf(player.position.x + 3.1, -1.0, 101.0)
		var desired_y := 5.5 if not portrait else 5.8
		camera.position = camera.position.lerp(Vector3(desired_x, desired_y + player.position.y * 0.14, 18.0 if not portrait else 22.0), minf(1.0, delta * 3.0))
		camera.fov = 44.0 if not portrait else 51.0
		camera.look_at(Vector3(camera.position.x - 1.1, 2.15, 0), Vector3.UP)

	if is_instance_valid(hero_visual) and is_instance_valid(player):
		hero_visual.position.y = sin(game_time * 11.0) * 0.035 if absf(player.velocity.x) > 0.7 and player.is_on_floor() else sin(game_time * 2.2) * 0.018
		hero_visual.rotation.y = 0.0 if face_direction > 0.0 else PI
		hero_visual.rotation.z = -0.12 * face_direction if pulse_timer > 0.0 else move_toward(hero_visual.rotation.z, 0.0, delta * 2.0)

	if is_instance_valid(pulse_visual):
		pulse_visual.visible = pulse_timer > 0.0
		if pulse_timer > 0.0:
			var pulse_scale := 0.65 + (0.30 - pulse_timer) * 5.0
			pulse_visual.scale = Vector3.ONE * pulse_scale

	for pickup in pickups:
		if not pickup["collected"]:
			var node: Node3D = pickup["node"]
			node.rotation.y += delta * 1.5
			node.position.y = pickup["base_y"] + sin(game_time * 2.2 + pickup["phase"]) * 0.14

	if toast_time > 0.0:
		toast_time -= delta
		if toast_time <= 0.0:
			toast_label.visible = false

func _do_pulse() -> void:
	if not game_started or game_paused or game_finished or pulse_cooldown > 0.0:
		return
	pulse_cooldown = 0.42
	pulse_timer = 0.30
	_play_tone(620.0, 0.08)
	for enemy in enemies:
		var node: Node3D = enemy["node"]
		if not node.visible:
			continue
		var dx: float = node.position.x - player.position.x
		if absf(dx) < 2.6 and sign(dx) == face_direction and absf(node.position.y - player.position.y) < 2.2:
			enemy["hp"] -= 1
			_spawn_burst(node.global_position + Vector3(0, 0.8, 0), Color("b496ff"))
			if enemy["hp"] <= 0:
				node.visible = false
				_show_toast("Criatura dispersada!")
	if boss_active and boss_health > 0:
		var boss_dx: float = boss.position.x - player.position.x
		if absf(boss_dx) < 3.2 and sign(boss_dx) == face_direction and player.position.y < 2.0:
			boss_health -= 1
			_spawn_burst(boss.global_position + Vector3(0, 2.1, 0), Color("7be6dc"))
			boss.position.x += face_direction * 0.12
			_refresh_hud()
			if boss_health <= 0:
				boss.visible = false
				game_finished = true
				boss_bar.visible = false
				boss_label.visible = false
				_show_menu("victory")
	hero_visual.rotation.z = -0.3 * face_direction

func _start_dash() -> void:
	if not game_started or game_paused or game_finished or dash_cooldown > 0.0:
		return
	dash_timer = 0.22
	dash_cooldown = 0.72
	invulnerability = maxf(invulnerability, 0.30)
	_spawn_burst(player.global_position + Vector3(0, 0.8, 0), Color("a58aff"), 6)

func _update_enemies(delta: float) -> void:
	for enemy in enemies:
		var node: Node3D = enemy["node"]
		if not node.visible:
			continue
		enemy["phase"] += delta * 4.0
		node.position.x += float(enemy["direction"]) * float(enemy["speed"]) * delta
		if node.position.x < float(enemy["min_x"]) or node.position.x > float(enemy["max_x"]):
			enemy["direction"] = -float(enemy["direction"])
		node.position.y = sin(float(enemy["phase"])) * 0.07
		node.rotation.z = sin(float(enemy["phase"]) * 0.5) * 0.045
		if absf(node.position.x - player.position.x) < 0.88 and player.position.y < 1.35:
			_damage_player()

func _update_pickups(_delta: float) -> void:
	var player_center := player.position + Vector3(0, 1.0, 0)
	for pickup in pickups:
		if pickup["collected"]:
			continue
		var node: Node3D = pickup["node"]
		if player_center.distance_to(node.position) < 1.15:
			pickup["collected"] = true
			node.visible = false
			lights_found += 1
			_spawn_burst(node.global_position, Color("7cebdd"), 18)
			_show_toast("Foco de luz encontrado!")
			_play_tone(830.0, 0.18)
			_save_progress()
			_refresh_hud()

func _update_checkpoints() -> void:
	for point in [38.0, 72.0]:
		if player.position.x >= point and checkpoint_x < point:
			checkpoint_x = point + 1.0
			health = MAX_HEALTH
			_save_progress()
			_show_toast("Ponto de luz ativado!")
			_play_tone(740.0, 0.16)

func _update_boss(delta: float) -> void:
	if player.position.x > 89.0 and not boss_active and boss_health > 0:
		boss_active = true
		boss_bar.visible = true
		boss_label.visible = true
		_show_toast("O Guardião despertou!")
		_play_tone(130.0, 0.35)
	if not boss_active or boss_health <= 0:
		return
	boss_attack_clock -= delta
	boss.position.y = sin(game_time * 2.0) * 0.12
	boss.rotation.z = sin(game_time * 1.4) * 0.035
	if boss_attack_clock <= 0.0:
		boss_attack_clock = 2.25
		var direction := -1.0 if player.position.x < boss.position.x else 1.0
		_spawn_projectile(boss.global_position + Vector3(direction * 1.0, 1.15, 0), direction)
	if absf(boss.position.x - player.position.x) < 1.55 and player.position.y < 2.3:
		_damage_player()

func _spawn_projectile(at: Vector3, direction: float) -> void:
	var orb := _mesh(world_root, _sphere_mesh(0.25), mat_violet, at)
	orb.add_child(_new_omni_light(Color("a77cff"), 1.1, 3.2))
	projectiles.append({"node": orb, "direction": direction, "life": 4.0})

func _update_projectiles(delta: float) -> void:
	for i in range(projectiles.size() - 1, -1, -1):
		var projectile = projectiles[i]
		var node: MeshInstance3D = projectile["node"]
		projectile["life"] -= delta
		node.position.x += float(projectile["direction"]) * 6.8 * delta
		node.rotation.x += delta * 2.0
		node.rotation.y += delta * 3.0
		var target := player.position + Vector3(0, 1.0, 0)
		if node.global_position.distance_to(target) < 0.72:
			_damage_player()
			projectile["life"] = 0.0
		if float(projectile["life"]) <= 0.0:
			node.queue_free()
			projectiles.remove_at(i)

func _damage_player() -> void:
	if invulnerability > 0.0 or game_finished or game_paused:
		return
	health -= 1
	invulnerability = 1.15
	player.velocity.y = 4.8
	player.velocity.x = -face_direction * 3.8
	_spawn_burst(player.global_position + Vector3(0, 1.0, 0), Color("ff9eb6"), 8)
	_refresh_hud()
	_show_toast("A criatura tocou em você!")
	if health <= 0:
		game_finished = true
		_show_menu("gameover")

func _spawn_burst(at: Vector3, color: Color, count: int = 10) -> void:
	for i in range(count):
		var material := _material(color, color, 1.4)
		var node := _mesh(world_root, _sphere_mesh(0.045 + randf() * 0.04), material, at)
		var velocity := Vector3(randf_range(-3.0, 3.0), randf_range(1.0, 4.5), randf_range(-0.8, 0.8))
		particles.append({"node": node, "velocity": velocity, "life": 0.55})

func _update_particles(delta: float) -> void:
	for i in range(particles.size() - 1, -1, -1):
		var particle = particles[i]
		var node: MeshInstance3D = particle["node"]
		particle["life"] -= delta
		particle["velocity"].y -= 7.0 * delta
		node.position += particle["velocity"] * delta
		if float(particle["life"]) <= 0.0:
			node.queue_free()
			particles.remove_at(i)

func _save_progress() -> void:
	var config := ConfigFile.new()
	var collected: Array[bool] = []
	for pickup in pickups:
		collected.append(bool(pickup["collected"]))
	config.set_value("progress", "checkpoint", checkpoint_x)
	config.set_value("progress", "collected", collected)
	config.save(SAVE_PATH)

func _load_progress() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	checkpoint_x = float(config.get_value("progress", "checkpoint", PLAYER_START))
	player.position = Vector3(checkpoint_x, 0.05, 0)
	var saved: Array = config.get_value("progress", "collected", [])
	for i in range(mini(saved.size(), pickups.size())):
		if bool(saved[i]):
			pickups[i]["collected"] = true
			pickups[i]["node"].visible = false
	lights_found = 0
	for pickup in pickups:
		if pickup["collected"]:
			lights_found += 1

func _new_omni_light(color: Color, energy: float, distance: float) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = energy
	light.omni_range = distance
	return light

func _play_tone(frequency: float, duration: float) -> void:
	var sample_rate := 22050
	var frame_count := maxi(1, int(sample_rate * duration))
	var samples := PackedByteArray()
	samples.resize(frame_count * 2)
	for i in range(frame_count):
		var fade := 1.0 - float(i) / float(frame_count)
		var sample := sin(TAU * frequency * float(i) / float(sample_rate)) * 0.12 * fade
		var signed_sample := int(clampf(sample, -1.0, 1.0) * 32767.0)
		samples[i * 2] = signed_sample & 255
		samples[i * 2 + 1] = (signed_sample >> 8) & 255
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = samples
	var audio_player := AudioStreamPlayer.new()
	audio_player.stream = stream
	add_child(audio_player)
	audio_player.finished.connect(audio_player.queue_free)
	audio_player.play()

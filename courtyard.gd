extends "res://layout_accents.gd"

const SKY := preload("res://finish/reference_dusk.gdshader")
const CAMERA_YAW := -0.545
const CAMERA_Y := 1.62
const CAMERA_VERTICAL_FOV := 58.80

# Keep the SDR courtyard's midtones and contrast while using the display's
# additional luminance for the brightest parts of the lamps and windows.
const HDR_EXPOSURE := 1.65
const HDR_WHITE := 4.4
const HDR_CONTRAST := 1.22

var env_map: Environment
var directional: DirectionalLight3D
var player: CharacterBody3D
var head: Node3D
var eye: Camera3D

func _ready() -> void:
	rng.seed = 5316073
	world = group(self,Vector3.ZERO,0,"CourtyardArchitecture")
	set_palette()
	mortar_floor()
	pass_block()
	kitchen_block()
	porch_block()
	horizon()
	distant_tower()
	stone_edge_accents()
	build_world_lights()
	configure_display_output()
	build_player()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func build_atmosphere() -> void:
	env_map = Environment.new()
	env_map.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_shader := ShaderMaterial.new()
	sky_shader.shader = SKY
	sky.sky_material = sky_shader
	env_map.sky = sky
	env_map.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env_map.ambient_light_sky_contribution = 0
	env_map.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env_map.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var atmosphere := WorldEnvironment.new()
	atmosphere.environment = env_map
	add_child(atmosphere)
	directional = DirectionalLight3D.new()
	directional.shadow_enabled = true
	add_child(directional)

func build_world_lights() -> void:
	build_atmosphere()

func configure_display_output() -> void:
	var window := get_window()
	if "--sdr" in OS.get_cmdline_user_args():
		window.hdr_output_requested = false
	window.output_max_linear_value_changed.connect(_on_output_range_changed)
	refresh_display_output()

func _on_output_range_changed(_output_max: float) -> void:
	refresh_display_output()

func refresh_display_output() -> void:
	var window := get_window()
	var hdr_active := DisplayServer.window_is_hdr_output_enabled(window.get_window_id())
	window.use_hdr_2d = hdr_active
	env_map.tonemap_mode = Environment.TONE_MAPPER_AGX if hdr_active else Environment.TONE_MAPPER_FILMIC
	env_map.tonemap_exposure = HDR_EXPOSURE if hdr_active else 1.0
	env_map.tonemap_agx_white = HDR_WHITE
	env_map.tonemap_agx_contrast = HDR_CONTRAST
	var mode := "HDR" if hdr_active else "SDR"
	var title: String = ProjectSettings.get_setting("application/config/name")
	window.title = "%s [%s]" % [title, mode]
	print("Courtyard display: %s | %s | output headroom %.2f" %
		[mode, RenderingServer.get_current_rendering_driver_name(), window.get_output_max_linear_value()])

func build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "WalkableView"
	player.floor_snap_length = .42
	player.floor_max_angle = deg_to_rad(49.0)
	player.rotation.y = CAMERA_YAW
	var capsule := CapsuleShape3D.new()
	capsule.height = 1.66
	capsule.radius = .22
	var body := CollisionShape3D.new()
	body.shape = capsule
	body.position = Vector3.UP*.833
	player.add_child(body)
	add_child(player)
	head = group(player,Vector3.UP*CAMERA_Y)
	eye = Camera3D.new()
	eye.fov = CAMERA_VERTICAL_FOV
	eye.near = .07
	eye.far = 130.0
	head.add_child(eye)
	eye.current = true

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F10:
		var window := get_window()
		window.hdr_output_requested = not window.hdr_output_requested
		refresh_display_output()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		player.rotate_y(-event.relative.x*.0022)
		head.rotation.x = clampf(head.rotation.x-event.relative.y*.0022,-1.38,1.38)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
	var drive := Vector2.ZERO
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		drive = Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),
			float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	move_player(drive,delta)

func move_player(drive: Vector2, delta: float) -> void:
	var motion := player.basis*Vector3(drive.x,0,drive.y).limit_length()
	player.velocity.x = motion.x*2.28
	player.velocity.z = motion.z*2.28
	player.velocity.y = maxf(-14.0,player.velocity.y-18.0*delta) if not player.is_on_floor() else -.45
	player.move_and_slide()

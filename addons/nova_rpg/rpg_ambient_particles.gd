class_name RpgAmbientParticles
extends CPUParticles2D
## Partículas de luz flotando en el aire del mapa (polen, motas; de noche, luciérnagas): aparecen alrededor de la cámara,
## suben despacio y se apagan, ancladas al mundo (no se mueven con la pantalla). Flag
## shader_particles (menú DEBUG > Shaders); RpgMap las pone y las quita (refresh_post_fx).

var map: RpgMap


func _init(m: RpgMap = null) -> void:
	map = m
	name = "AmbientParticles"
	amount = 56
	lifetime = 7.0
	preprocess = 7.0
	local_coords = false
	z_as_relative = false
	z_index = 3900
	emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	emission_rect_extents = Vector2(220, 130)
	direction = Vector2(0.3, -1)
	spread = 50.0
	gravity = Vector2(4, -3)
	initial_velocity_min = 3.0
	initial_velocity_max = 9.0
	scale_amount_min = 0.6
	scale_amount_max = 1.4
	texture = _dot_texture()
	set_night(false)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat


## De día, motas cálidas que suben despacio; de noche, luciérnagas verdosas que parpadean.
func set_night(night: bool) -> void:
	var ramp := Gradient.new()
	if night:
		var c := Color(0.75, 1.0, 0.45)
		ramp.set_color(0, Color(c, 0.0))
		ramp.set_color(1, Color(c, 0.0))
		for i in 6:
			var t := 0.12 + i * 0.15
			ramp.add_point(t, Color(c, 0.95 if i % 2 == 0 else 0.15))
		initial_velocity_min = 2.0
		initial_velocity_max = 6.0
		gravity = Vector2(0, 0)
		spread = 180.0
	else:
		ramp.set_color(0, Color(1, 0.95, 0.75, 0.0))
		ramp.set_color(1, Color(1, 0.95, 0.75, 0.0))
		ramp.add_point(0.25, Color(1, 0.96, 0.8, 0.85))
		ramp.add_point(0.75, Color(1, 0.92, 0.72, 0.7))
		initial_velocity_min = 3.0
		initial_velocity_max = 9.0
		gravity = Vector2(4, -3)
		spread = 50.0
	color_ramp = ramp


static func _dot_texture() -> Texture2D:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 10
	t.height = 10
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	return t


func _process(_delta: float) -> void:
	if map != null and is_instance_valid(map) and map.camera != null:
		global_position = map.camera.get_screen_center_position()

extends Node3D

const STONE = preload("res://limestone.gdshader")
const WOOD = preload("res://painted_wood.gdshader")
const CERAMIC = preload("res://ceramic.gdshader")

var rng := RandomNumberGenerator.new()
var palette: Dictionary = {}

func standard(color: Color, roughness := 0.94, emission := 0.0, unlit := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic_specular = 0.19
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = emission
	if unlit:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

func paint(key: String, shader: Shader, color: Color, params: Dictionary, roughness := 0.94) -> void:
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("roughness", roughness)
	m.set_shader_parameter("body" if shader == CERAMIC else "base", color)
	for param in params:
		m.set_shader_parameter(param, params[param])
	palette[key] = m

func set_palette() -> void:
	paint("ochre", STONE, Color("#c69b6a"), {"exposed":Color("#9e8a76"),"wear":0.68,"patch_scale":2.2,"patch_cut":0.63})
	paint("lime", STONE, Color("#bda587"), {"exposed":Color("#8c7f74"),"wear":0.65,"patch_scale":2.1,"patch_cut":0.63})
	paint("upper", STONE, Color("#a7a092"), {"exposed":Color("#7d8181"),"wear":0.52,"patch_scale":1.5,"patch_cut":0.62})
	paint("interior", STONE, Color("#d3b496"), {"exposed":Color("#a09276"),"wear":0.36,"patch_scale":3.2})
	paint("trim", STONE, Color("#9d8b79"), {"exposed":Color("#777681"),"wear":0.42,"patch_scale":9.0})
	paint("mortar", STONE, Color("#60584f"), {"exposed":Color("#74716b"),"wear":0.28,"patch_scale":7.0})
	for i in 10:
		var c := Color("#727078").lerp(Color("#a2978b"), i / 9.0)
		paint("paver%d"%i, STONE, c, {"exposed":c.lerp(Color("#7e6d61"),0.54),"wear":0.67,"patch_scale":8.1,"patch_cut":0.57,"light_flatten":0.58})
	for i in 5:
		var c := Color("#3c563f").lerp(Color("#718361"), i / 4.0)
		paint("green%d"%i, WOOD, c, {"undercoat":Color("#88785a"),"wear":0.51,"light_flatten":0.64})
	paint("oldbeam", WOOD, Color("#543c36"), {"undercoat":Color("#8b614c"),"wear":0.27})
	paint("oak", WOOD, Color("#765442"), {"undercoat":Color("#9c7856"),"wear":0.37})
	paint("barn", WOOD, Color("#89534b"), {"undercoat":Color("#89745a"),"wear":0.46})
	paint("blue", WOOD, Color("#394e72"), {"undercoat":Color("#6c6661"),"wear":0.28})
	paint("bowl", CERAMIC, Color("#e2c291"), {"glaze":Color("#3a5675"),"band":0.045}, 0.79)
	paint("plate", CERAMIC, Color("#f1dcbb"), {"glaze":Color("#636d64"),"band":0.041,"painted_mark":0.0}, 0.82)
	paint("urn", CERAMIC, Color("#ad6650"), {"glaze":Color("#75554b"),"band":0.12,"painted_mark":0.0}, 0.88)
	paint("jug", CERAMIC, Color("#9f8773"), {"glaze":Color("#4d7166"),"band":0.18,"painted_mark":0.36}, 0.85)
	var colors := {
		"iron":"393038","roofbase":"48353c","tile0":"905244","tile1":"a4614d","tile2":"764644","tile3":"aa674e","tile4":"855047",
		"linen":"cabbab","selvedge":"888b9d","cloth":"cfb999","stripe":"974a4d","copper":"ae683e","brass":"b89960","glass":"ffb85f","bulb":"ffd298",
		"basil":"4e5e38","leaf0":"364738","leaf1":"53603c","leaf2":"6d7043","leaf3":"827c46","leaf4":"929458",
		"lemon":"e6b741","tomato":"bc513c","bread":"b77946","meal":"cd8d4f","char":"73553d","paper":"ddc79b",
		"poster_ink":"405a44","poster_sun":"e3aa36","poster_red":"b85545","shadow":"49434b","stove":"5b5660","tilewall":"dcc7a9"
	}
	for key in colors:
		var e := 0.0
		if key == "glass" or key == "bulb":
			e = 0.95 if key == "glass" else 2.0
		palette[key] = standard(Color("#" + colors[key]), 0.9, e)
	for i in 3:
		palette["pane%d"%i] = standard(Color("#e8a765").lerp(Color("#ffd38c"), i/2.0),0.91,0.64+0.09*i)

func group(parent: Node3D, p := Vector3.ZERO, yaw := 0.0, title := "") -> Node3D:
	var node := Node3D.new()
	if not title.is_empty():
		node.name = title
	node.position = p
	node.rotation.y = yaw
	parent.add_child(node)
	return node

func solid(parent: Node3D, pos: Vector3, shape: Shape3D) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)
	parent.add_child(body)
	return body

func hit_box(parent: Node3D, pos: Vector3, size: Vector3) -> StaticBody3D:
	var shape := BoxShape3D.new()
	shape.size = size
	return solid(parent,pos,shape)

func mesh_node(parent: Node3D, part: Mesh, pos: Vector3, key: String, label := "") -> MeshInstance3D:
	var node := MeshInstance3D.new()
	if not label.is_empty():
		node.name = label
	node.mesh = part
	node.position = pos
	var material: Material = palette[key]
	if material is ShaderMaterial:
		node.set_meta("surface_key", key)
	node.material_override = material
	parent.add_child(node)
	return node

func box(parent: Node3D, pos: Vector3, size: Vector3, key: String, collider := false) -> MeshInstance3D:
	var part := BoxMesh.new()
	part.size = size
	if collider:
		hit_box(parent,pos,size)
	return mesh_node(parent, part, pos, key)

func ball(parent: Node3D, pos: Vector3, size: Vector3, key: String, segments := 7) -> MeshInstance3D:
	var part := SphereMesh.new()
	part.radial_segments = segments
	part.rings = 3
	var node := mesh_node(parent,part,pos,key)
	node.scale = size * 2.0
	return node

func cylinder(parent: Node3D, pos: Vector3, h: float, a: float, b: float, key: String, segments := 12) -> MeshInstance3D:
	var part := CylinderMesh.new()
	part.radial_segments = segments
	part.rings = 0
	part.top_radius = a
	part.bottom_radius = b
	part.height = h
	return mesh_node(parent, part, pos, key)

func beam(parent: Node3D, a: Vector3, b: Vector3, width: float, depth: float, key: String) -> MeshInstance3D:
	var direction := b - a
	var node := box(parent,(a+b)*0.5,Vector3(width,direction.length(),depth),key)
	var right := direction.normalized().cross(Vector3.FORWARD).normalized()
	if right.length_squared() < 0.01:
		right = direction.normalized().cross(Vector3.RIGHT).normalized()
	node.basis = Basis(right, direction.normalized(), right.cross(direction.normalized()))
	return node

func triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, uv_a := Vector2.ZERO, uv_b := Vector2.ZERO, uv_c := Vector2.ZERO) -> void:
	var normal := (c-a).cross(b-a).normalized()
	st.set_normal(normal)
	st.set_uv(uv_a)
	st.add_vertex(a)
	st.set_uv(uv_b)
	st.add_vertex(b)
	st.set_uv(uv_c)
	st.add_vertex(c)

func quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	triangle(st,a,b,c)
	triangle(st,a,c,d)

func slab(parent: Node3D, p: Vector3, w: float, d: float, h: float, key: String, amp := 0.10) -> void:
	var c := minf(w,d) * amp
	var edge := PackedVector3Array([
		Vector3(-w/2+c,0,-d/2),Vector3(w/2-c,0,-d/2),Vector3(w/2,0,-d/2+c),
		Vector3(w/2,0,d/2-c),Vector3(w/2-c,0,d/2),Vector3(-w/2+c,0,d/2),
		Vector3(-w/2,0,d/2-c),Vector3(-w/2,0,-d/2+c)])
	for i in edge.size():
		edge[i] += Vector3(rng.randf_range(-c,c),0,rng.randf_range(-c,c)) * 0.26
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in edge.size():
		var a := edge[i]
		var b := edge[(i+1) % edge.size()]
		var inner := 1.0 - minf(0.15,0.025/minf(w,d))
		var at := a*inner
		var bt := b*inner
		var bevel := Vector3.DOWN * minf(0.020,h*0.32)
		triangle(st,Vector3.ZERO,at,bt)
		quad(st,at,a+bevel,b+bevel,bt)
		quad(st,a+bevel,a+Vector3.DOWN*h,b+Vector3.DOWN*h,b+bevel)
	mesh_node(parent,st.commit(),p,key)

func ramp(parent: Node3D, p: Vector3, width: float, length: float, rise: float, yaw := 0.0) -> void:
	var support := group(parent,p,yaw)
	# Near edge stays at the courtyard floor. Back edge meets the raised slab.
	var shape := ConvexPolygonShape3D.new()
	var x := width*0.5
	var z := length*0.5
	shape.points = PackedVector3Array([
		Vector3(-x,-0.24,z),Vector3(x,-0.24,z),Vector3(-x,-0.24,-z),Vector3(x,-0.24,-z),
		Vector3(-x,0,z),Vector3(x,0,z),Vector3(-x,rise,-z),Vector3(x,rise,-z)])
	solid(support,Vector3.ZERO,shape)

func lathe(parent: Node3D, pos: Vector3, profile: PackedVector2Array, key: String, count := 20, pattern_end := 0) -> MeshInstance3D:
	# Profile starts under the foot, then follows outer wall, lip and then interior.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rim := profile[pattern_end].y
	for sid in count:
		var f := float(sid)/count
		var g := float(sid+1)/count
		var a := Vector3(cos(f*TAU),0,sin(f*TAU))
		var b := Vector3(cos(g*TAU),0,sin(g*TAU))
		for i in range(profile.size()-1):
			var lo := profile[i]
			var hi := profile[i+1]
			var u := clampf(lo.y/rim,0.0,1.0)
			var v := clampf(hi.y/rim,0.0,1.0)
			var p0 := a*lo.x + Vector3.UP*lo.y
			var p1 := a*hi.x + Vector3.UP*hi.y
			var p2 := b*hi.x + Vector3.UP*hi.y
			var p3 := b*lo.x + Vector3.UP*lo.y
			triangle(st,p0,p2,p1,Vector2(f,u),Vector2(g,v),Vector2(f,v))
			triangle(st,p0,p3,p2,Vector2(f,u),Vector2(g,u),Vector2(g,v))
	return mesh_node(parent,st.commit(),pos,key)

func bowl(parent: Node3D, pos: Vector3, radius: float, height: float, key := "bowl") -> MeshInstance3D:
	var profile := PackedVector2Array([
		Vector2(0.002,0),Vector2(radius*0.50,0),Vector2(radius*0.51,height*0.14),
		Vector2(radius*0.72,height*0.24),Vector2(radius*0.94,height*0.69),Vector2(radius,height*0.95),
		Vector2(radius*0.98,height),Vector2(radius*0.90,height*0.93),Vector2(radius*0.84,height*0.66),
		Vector2(radius*0.58,height*0.27),Vector2(0.002,height*0.27)])
	return lathe(parent,pos,profile,key,22,6)

func pot(parent: Node3D, p: Vector3, r: float, h: float, key: String, handle := false) -> void:
	var profile := PackedVector2Array([
		Vector2(0.003,0.008),Vector2(r*0.55,0.008),Vector2(r*0.69,h*0.10),Vector2(r,h*0.39),
		Vector2(r*0.96,h*0.65),Vector2(r*0.63,h*0.80),Vector2(r*0.49,h*0.86),Vector2(r*0.54,h),
		Vector2(r*0.45,h),Vector2(r*0.43,h*0.85),Vector2(r*0.44,h*0.77),Vector2(0.003,h*0.69)])
	lathe(parent,p,profile,key,18,7)
	if handle:
		tube(parent,p+Vector3(r*0.7,h*0.62,0),h*0.50,r*0.11,key)

func tube(parent: Node3D, p: Vector3, rad: float, thick: float, key: String) -> void:
	var torus := TorusMesh.new()
	torus.inner_radius = rad-thick
	torus.outer_radius = rad+thick
	torus.rings = 12
	torus.ring_segments = 7
	var handle := mesh_node(parent,torus,p,key)
	handle.rotation.x = PI/2

func lamp_light(parent: Node3D, p: Vector3, color: Color, energy: float, radius: float, shadow: bool, title: String) -> OmniLight3D:
	var lamp := OmniLight3D.new()
	lamp.name = title
	lamp.position = p
	lamp.light_color = color
	lamp.light_energy = energy
	lamp.omni_range = radius
	lamp.omni_attenuation = 1.35
	lamp.shadow_enabled = shadow
	lamp.shadow_bias = 0.065
	lamp.shadow_normal_bias = 0.8
	lamp.light_specular = 0.18
	parent.add_child(lamp)
	return lamp

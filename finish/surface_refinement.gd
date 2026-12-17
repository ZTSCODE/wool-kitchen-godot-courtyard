extends "res://courtyard.gd"

const STONE_GEOMETRY = preload("res://finish/stone_geometry.gd")
const SET_STONE = preload("res://finish/worn_set_stone.gdshader")
const LIME_COAT = preload("res://finish/exposed_plaster.gdshader")
const GRAIN = preload("res://finish/brushed_timber.gdshader")
const SLATE_MASK = preload("res://finish/textures/slate_wear.png")
const LIME_MASK = preload("res://finish/textures/lime_wear.png")
const WOOD_MASK = preload("res://finish/textures/timber_wear.png")

var finish_rng := RandomNumberGenerator.new()
var laid_count := 0

func set_palette() -> void:
	super.set_palette()
	finish_rng.seed = 901827
	var slate := ["615962","6d625f","665d65","736968","6e666e","7d7067","645f67"]
	for i in slate.size():
		paint("set%d" % i, SET_STONE, Color("#"+slate[i]), {
			"brush_mask":SLATE_MASK, "wear_tone":Color("#a3876e"),
			"wear_strength":0.69, "scratch_strength":0.53, "rim_strength":0.53, "light_flatten":0.50,
		}, 0.99)
	var dressed := ["a58872","b0927d","9d8275","b49a82","a9958c","9e8c82"]
	for i in dressed.size():
		paint("dress%d"%i, SET_STONE, Color("#"+dressed[i]), {
			"brush_mask":SLATE_MASK, "wear_tone":Color("#7e6f64"),
			"wear_strength":0.77, "scratch_strength":0.68, "rim_strength":0.38, "light_flatten":0.44,
		},0.97)
	var footing := ["ab8d74","b59780","a68c79","ac9079","b99e87","b69279"]
	for i in footing.size():
		paint("foot%d"%i,SET_STONE,Color("#"+footing[i]), {
			"brush_mask":SLATE_MASK,"wear_tone":Color("#8f725c"),"scratch_strength":.54,
			"plaster_trace":.28,"historic_plaster":Color("#b78f6c"),"rim_strength":.29,
		},.98)
	paint("joint_bed", STONE, Color("#79624f"), {
		"exposed":Color("#62584d"),"wear":0.32,"patch_scale":21.0,"patch_cut":0.51,"light_flatten":0.48,
	},0.99)
	paint("wall_bedding", STONE, Color("#8c7465"), {
		"exposed":Color("#786458"),"wear":0.37,"patch_scale":14.0,"patch_cut":0.57,
	},0.98)
	paint("front_ochre", LIME_COAT, Color("#c99a67"), {
		"brush_mask":LIME_MASK, "exposed":Color("#a48975"),"pale":Color("#d5af86"),
		"origin":AXES.WING_ORIGIN,"wing_x":Vector3.RIGHT.rotated(Vector3.UP,AXES.WING_YAW),
		"light_flatten":0.45,
	},0.99)
	for i in 5:
		var c := Color("#3c563f").lerp(Color("#718361"),i/4.0)
		paint("green%d"%i,GRAIN,c, {
			"brush_mask":WOOD_MASK,"exposed":Color("#88785a"),"wear":0.43,"light_flatten":0.61,
		},0.96)
		paint("louver%d"%i,GRAIN,c, {
			"brush_mask":WOOD_MASK,"exposed":Color("#827451"),"wear":0.33,"follow_x":true,"light_flatten":0.58,
		},0.96)
	for paint_set in [["oldbeam","#583d34","#90664a"],["oak","#795744","#a08060"],
			["barn","#89534b","#89745a"],["blue","#394e72","#6c6661"]]:
		paint(paint_set[0],GRAIN,Color(paint_set[1]), {
			"brush_mask":WOOD_MASK,"exposed":Color(paint_set[2]),"wear":0.44,
		},0.95)
	for i in 5:
		var c: Color = [Color("#b98c3f"),Color("#d4a347"),Color("#a66e32"),Color("#dba862"),Color("#a68043")][i]
		palette["dry_leaf%d"%i] = standard(c,0.98)
	palette["twigs"] = standard(Color("#7e653d"),0.97)

func mortar_floor() -> void:
	var ground := group(world,Vector3.ZERO,0,"SetSlateCourtyard")
	hit_box(ground,Vector3(3.38,-0.165,-3.22),Vector3(10.7,0.29,10.4))
	box(ground,Vector3(3.38,floor_bedding_height()-.117,-3.22),Vector3(10.7,0.234,10.4),"joint_bed")
	var front := 1.88
	while front > -8.21:
		var run := finish_rng.randf_range(0.39,0.65)
		var back := front-run if front-run > -7.96 else -8.22
		var left := -1.89
		while left < 8.66:
			var span := finish_rng.randf_range(0.44,1.02)
			var right := left+span if left+span < 8.38 else 8.67
			var seed := finish_rng.randi()
			var contour := paving_outline(left,right,back,front,seed,finish_rng.randf_range(0.008,0.017))
			var grade := Vector2(finish_rng.randf_range(-0.006,0.006),finish_rng.randf_range(-0.005,0.005))
			var mesh := STONE_GEOMETRY.stone(contour,seed%4,finish_rng.randf_range(0.0016,0.0032),0.038,grade)
			var height := finish_rng.randf_range(0.0003,0.0028)
			mesh_node(ground,mesh,Vector3(0,height,0),"set%d"%finish_rng.randi_range(0,6))
			laid_count += 1
			left = right
		front = back
	for data in [
		[Vector3(3.37,0.75,1.99),Vector3(10.7,1.55,0.15)],
		[Vector3(8.71,0.75,-3.25),Vector3(0.15,1.50,10.35)],
		[Vector3(-1.91,0.75,-3.30),Vector3(0.15,1.50,10.35)],
	]:
		hit_box(ground,data[0],data[1])

func floor_bedding_height() -> float:
	return -.007

func paving_outline(left: float, right: float, back: float, front: float, seed: int, gap: float) -> PackedVector2Array:
	return STONE_GEOMETRY.laid_outline(left,right,back,front,seed,gap,0.0105)

func facade_box(g: Node3D, x0: float, x1: float, y0: float, y1: float, depth: float, key: String, front := 0.0, collider := true) -> void:
	var painted_key := "front_ochre" if g.name == "ProjectingServiceWing" and key == "ochre" and absf(front) < .003 else key
	super.facade_box(g,x0,x1,y0,y1,depth,painted_key,front,collider)

func stone_facing(g: Node3D, contour: PackedVector2Array, face: float, key: String, lip := 0.0037, depth := 0.054) -> MeshInstance3D:
	var mapped := PackedVector2Array()
	for i in range(contour.size()-1,-1,-1):
		mapped.append(Vector2(contour[i].x,-contour[i].y))
	var seed := finish_rng.randi_range(0,3)
	var mesh: ArrayMesh = STONE_GEOMETRY.stone(mapped,seed,lip,depth,Vector2(0.002,-0.004),0.016)
	var face_node := mesh_node(g,mesh,Vector3(0,0,face),key)
	face_node.rotation.x = PI*0.5
	return face_node

func plinth(g: Node3D, x0: float, x1: float, face: float, height: float) -> void:
	var foreground := g.name == "ProjectingServiceWing"
	var start := -2.015 if foreground else x0
	var end := .827 if foreground else x1
	var seeds := [-2.02,-1.38,-0.80,-0.34,0.216,0.608,0.827] if foreground else []
	laid_foundation(g,start,end,0.010 if foreground else face,front_foundation_height(height) if foreground else height,seeds,foreground)

func front_foundation_height(height: float) -> float:
	return height

func laid_foundation(g: Node3D, x0: float, x1: float, surface: float, h: float, authored_joints: Array, mix_mortar := false) -> void:
	var frame := group(g,Vector3.ZERO,0,"RecessedFoundationFacing")
	foundation_bedding(frame,x0,x1,surface,h,mix_mortar)
	var left := x0
	var i := 0
	while left < x1-0.001:
		var rand_span := minf(x1-left,finish_rng.randf_range(.37,.61))
		var right: float = authored_joints[i+1] if not authored_joints.is_empty() else minf(left+rand_span,x1)
		if right-left<0.043:
			break
		if authored_joints.is_empty() and x1-right<0.12:
			right = x1
		var tallest := h + finish_rng.randf_range(-.032,.054)
		if mix_mortar:
			tallest = h + [0.028,0.051,0.038,0.005,0.029,0.061][i]+finish_rng.randf_range(-.009,.016)
		var low := -0.014
		var c0 := left+.005
		var c1 := right-.006
		var corner := finish_rng.randf_range(.009,.029)
		var contour := PackedVector2Array([
			Vector2(c0+corner,low),Vector2(c1-corner,low),
			Vector2(c1,low+.027),Vector2(c1+finish_rng.randf_range(-.013,.003),tallest*.60),
			Vector2(c1-.014,tallest-.017),Vector2(lerpf(c0,c1,.81),tallest+.006),
			Vector2(lerpf(c0,c1,.44),tallest+finish_rng.randf_range(-.023,.012)),
			Vector2(c0+.028,tallest-.009),Vector2(c0-.001,tallest*.76),Vector2(c0+.004,low+.058),
		])
		var tone := ("foot%d" if mix_mortar else "dress%d")%finish_rng.randi_range(0,5)
		stone_facing(frame,contour,surface+finish_rng.randf_range(-.001,.0045),tone,0.0028,0.049)
		left = right
		i += 1

func foundation_bedding(frame: Node3D, x0: float, x1: float, surface: float, h: float, foreground: bool) -> void:
	if not foreground:
		box(frame,Vector3((x0+x1)*.5,h*.43,surface-.022),Vector3(x1-x0,h*.86,.043),"wall_bedding")

func wing_return_base(g: Node3D) -> void:
	var turn := group(g,Vector3(.904,0,-.143),PI/2.0,"ReturnCourse")
	laid_foundation(turn,0.007,3.56,.008,.27,[])

func dry_leaf_mesh() -> ArrayMesh:
	var shape := PackedVector3Array([
		Vector3(-.46,.014,-.08),Vector3(-.29,.002,-.10),Vector3(-.30,.022,-.25),
		Vector3(-.12,.027,-.193),Vector3(-.067,.039,-.38),Vector3(.08,.027,-.27),
		Vector3(.20,.002,-.22),Vector3(.45,.033,-.08),Vector3(.37,.023,.01),
		Vector3(.21,.006,.10),Vector3(.19,.014,.28),Vector3(.04,.031,.19),
		Vector3(-.11,.018,.26),Vector3(-.155,.005,.128),Vector3(-.376,.014,.115),
	])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fold := Vector3(-.12,.057,-.036)
	for i in shape.size():
		var j := (i+1)%shape.size()
		triangle(st,fold,shape[i],shape[j])
		triangle(st,fold,shape[j],shape[i])
	return st.commit()

func stone_edge_accents() -> void:
	var bed := group(world,Vector3.ZERO,0,"LeafLitterAtJoints")
	var autumn_leaf := dry_leaf_mesh()
	for i in 34:
		var p := AXES.wing_point(Vector3(finish_rng.randf_range(.45,1.39),.008,finish_rng.randf_range(.05,1.15)))
		if i >= 24:
			p = Vector3(finish_rng.randf_range(.82,2.05),.008,finish_rng.randf_range(-5.61,-3.42))
		var part := mesh_node(bed,autumn_leaf,p,"dry_leaf%d"%finish_rng.randi_range(0,4))
		var s := finish_rng.randf_range(.039,.082)
		part.scale = Vector3(s,s*0.83,s*finish_rng.randf_range(.76,1.16))
		part.rotation.y = finish_rng.randf_range(-PI,PI)
		if i%7 == 0:
			beam(part,Vector3(-.43,.012,-.07),Vector3(-.66,.006,-.065),.012,.012,"twigs")
	for p in [
		AXES.wing_point(Vector3(.752,.006,.083)),
		AXES.wing_point(Vector3(.862,.005,.141)),
		AXES.wing_point(Vector3(.476,.008,.035)),
		porch_to_world(Vector3(4.30,.004,-3.98)),
		porch_to_world(Vector3(4.24,.006,-2.78)),
	]:
		joint_growth(bed,p)

func joint_growth(bed: Node3D, start: Vector3) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 13:
		var a := finish_rng.randf()*TAU
		var out := Vector3(cos(a),0,sin(a))
		var h := finish_rng.randf_range(.029,.128)
		var p := out*finish_rng.randf_range(.002,.028)
		var normal := Vector3.UP.cross(out)
		var mid := p+out*h*.28+Vector3.UP*h*.56
		var tip := p+out*h*.76+Vector3.UP*h*.82
		var width := finish_rng.randf_range(.006,.012)
		quad(st,p-normal*width,mid-normal*width*.57,mid+normal*width*.57,p+normal*width)
		quad(st,p+normal*width,mid+normal*width*.57,mid-normal*width*.57,p-normal*width)
		triangle(st,mid-normal*width*.57,tip,mid+normal*width*.57)
		triangle(st,mid+normal*width*.57,tip,mid-normal*width*.57)
	mesh_node(bed,st.commit(),start,"leaf%d"%finish_rng.randi_range(1,2))

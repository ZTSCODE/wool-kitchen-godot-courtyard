extends "res://setting.gd"

const AXES = preload("res://courtyard_axes.gd")
const KITCHEN_ORIGIN := Vector3(1.85, 0, -6.62)
const PORCH_EDGE := 4.48
const PORCH_Y := 0.34
const KITCHEN_YAW := 0.112
const TERRACE_YAW := -0.162
const TERRACE_PIVOT := Vector3(4.50,0,-3.30)

func porch_to_world(point: Vector3) -> Vector3:
	return TERRACE_PIVOT + (point-TERRACE_PIVOT).rotated(Vector3.UP,TERRACE_YAW)

func kitchen_to_world(point: Vector3) -> Vector3:
	return KITCHEN_ORIGIN + point.rotated(Vector3.UP,KITCHEN_YAW)

func mortar_floor() -> void:
	var g := group(world,Vector3.ZERO,0,"CourtyardPaving")
	box(g,Vector3(3.38,-0.165,-3.22),Vector3(10.7,0.29,10.4),"mortar",true)
	var zz := 1.85
	while zz > -8.13:
		var d := minf(zz+8.20,rng.randf_range(0.37,0.72))
		var x := -1.85
		while x < 8.52:
			var w := minf(8.62-x,rng.randf_range(0.35,0.92))
			var p := Vector3(x+w*0.50,rng.randf_range(-0.012,0.014),zz-d*0.5)
			var color := "paver%d" % rng.randi_range(1,7)
			slab(g,p,w-0.017,d-0.016,0.103,color,rng.randf_range(0.055,0.215))
			x += w
		zz -= d
	for index in 14:
		var p := Vector3(rng.randf_range(0.44,0.85),0.022,rng.randf_range(-4.6,-2.2))
		var piece := box(g,p,Vector3(0.03,0.006,0.064),"leaf%d"%rng.randi_range(2,4))
		piece.rotation.y = rng.randf_range(-PI,PI)
	for data in [
		[Vector3(3.37,0.75,1.99),Vector3(10.7,1.55,0.15)],
		[Vector3(8.71,0.75,-3.25),Vector3(0.15,1.50,10.35)],
		[Vector3(-1.91,0.75,-3.30),Vector3(0.15,1.50,10.35)]]:
		hit_box(g,data[0],data[1])

func plinth(g: Node3D, x0: float, x1: float, face: float, height: float) -> void:
	var n := maxi(1,roundi((x1-x0)/0.45))
	for i in n:
		var w := (x1-x0)/n
		slab(g,Vector3(x0+w*(i+0.5),height+rng.randf_range(-0.012,0.009),face),w-0.012,0.17,height+0.038,"paver%d"%rng.randi_range(3,7),0.065)

func facade_box(g: Node3D, x0: float, x1: float, y0: float, y1: float, depth: float, key: String, front := 0.0, collider := true) -> void:
	box(g,Vector3((x0+x1)*0.5,(y0+y1)*0.5,front-depth/2.0),Vector3(x1-x0,y1-y0,depth),key,collider)

func masonry_arch(g: Node3D, half_span: float, spring: float, rise: float, foot: float, thickness: float, z: float, key: String) -> void:
	var scaling := group(g,Vector3(0,spring,0))
	scaling.scale.y = rise/half_span
	var outer := half_span+thickness
	var n := 13
	for i in n:
		var a := PI * i/n
		var b := PI * (i+1)/n
		var front := z+rng.randf_range(-0.007,0.008)
		arch_front_piece(scaling,front,0.216,half_span,outer+rng.randf_range(-0.003,0.016),0,a+0.006,b-0.006,"paver%d"%rng.randi_range(4,8))
	for s in [-1.0,1.0]:
		var h := foot
		while h < spring-0.001:
			var next := minf(spring,h+rng.randf_range(0.18,0.34))
			var w := thickness+rng.randf_range(-0.017,0.027)
			box(g,Vector3(s*(half_span+w*0.5),(h+next)*0.5,z-0.066),Vector3(w,next-h-0.009,0.24),"paver%d"%rng.randi_range(4,8))
			h = next

func elliptical_infill(g: Node3D, half_span: float, spring: float, rise: float, top: float, depth: float, key: String) -> void:
	var part := group(g,Vector3(0,spring,0))
	part.scale.y = rise/half_span
	arch_infill(part,half_span,0,(top-spring)/part.scale.y,depth,0.008,key)

func curved_shutter(g: Node3D, p: Vector3, width: float, h: float, side: float, yaw: float) -> void:
	var s := group(g,p,yaw,"LouverLeaf")
	var edge := side*width
	var inner := side*0.036
	var outer := edge-side*0.043
	for x in [inner,outer]:
		var height := h + 0.085*(1.0-absf(x)/width)
		box(s,Vector3(x,height*0.5,0.009),Vector3(0.081,height,0.10),"green3")
	for y in [0.051,0.79,1.63]:
		box(s,Vector3(edge*0.5,y,0.009),Vector3(width,0.094,0.110),"green2")
	for i in 33:
		var y := 0.12+i*0.071
		if y > h-0.055 or absf(y-0.79) < 0.062 or absf(y-1.63) < 0.062:
			continue
		var slat := box(s,Vector3(edge*0.5,y,0.0),Vector3(width-0.114,0.046,0.079),"green%d"%rng.randi_range(0,3))
		slat.rotation.x = -0.48
	var last := Vector3(0,h+0.097,0.026)
	for i in 6:
		var t := (i+1)/6.0
		var here := Vector3(edge*t,h+0.095*(1.0-t*t),0.026)
		beam(s,last,here,0.095,0.067,"green3")
		last = here
	for y in [0.278,1.805]:
		box(s,Vector3(side*0.106,y,0.071),Vector3(0.20,0.044,0.019),"iron")
		for x in [0.052,0.159]:
			ball(s,Vector3(side*x,y,0.085),Vector3(0.011,0.011,0.008),"iron",7)
	var knob := Vector3(edge-side*0.11,1.00,0.080)
	box(s,knob,Vector3(0.055,0.132,0.021),"iron")
	tube(s,knob+Vector3(0,0.012,0.018),0.035,0.007,"iron")
	hit_box(s,Vector3(edge*0.50,h*0.50,0),Vector3(width,h,0.09))

func transom(g: Node3D, r: float, y: float, rise: float) -> void:
	var last := Vector3(r,y,0.065)
	for j in 15:
		var a := PI*(j+1)/15.0
		var p := Vector3(r*cos(a),y+rise*sin(a),0.065)
		beam(g,last,p,0.085,0.079,"oldbeam")
		last = p
	box(g,Vector3(0,y,0.062),Vector3(r*2,0.086,0.096),"oldbeam")
	for v in [-0.46,0.0,0.46]:
		var h := rise*sqrt(1.0-v*v)
		box(g,Vector3(v*r,y+h*0.5,0.064),Vector3(0.046,h,0.065),"oak")
	box(g,Vector3(0,y+rise*0.31,0.068),Vector3(r*1.86,0.053,0.068),"oldbeam")

func pass_block() -> void:
	var g := group(world,AXES.WING_ORIGIN,AXES.WING_YAW,"ProjectingServiceWing")
	var opening := service_opening()
	var l := opening.x
	var r := opening.y
	var head := opening.z
	var sill := opening.w
	facade_box(g,-2.02,l,-0.05,4.83,0.40,"ochre")
	facade_box(g,r,0.826,-0.05,4.83,0.42,"ochre")
	bevel_wing_corner(g)
	facade_box(g,l,r,-0.05,sill-0.03,0.38,"ochre")
	facade_box(g,l,r,head,4.83,0.40,"ochre")
	box(g,Vector3(0.752,2.38,-1.953),Vector3(0.30,4.84,3.60),"ochre",true)
	wing_return_base(g)
	plinth(g,r,0.90,0.029,0.31)
	for x in [l-0.015,r+0.019]:
		box(g,Vector3(x,(head+sill)*0.5,0.009),Vector3(0.067,head-sill,0.138),"oldbeam")
		box(g,Vector3(x,(head+sill)*0.5,-0.34),Vector3(0.063,head-sill,0.050),"oak")
	box(g,Vector3((l+r)*.5,head-0.04,0.035),Vector3(r-l+.171,0.075,0.180),"oldbeam")
	var z := 0.135
	for i in 3:
		var x := -0.309+i*0.230
		slab(g,Vector3(x,sill,z),0.226,0.436,0.17,"paver%d"%(i+4),0.07)
	box(g,Vector3(-0.079,sill-0.109,0.069),Vector3(0.70,0.066,0.32),"trim")
	facade_box(g,l-0.14,r+0.20,sill-0.02,head+0.095,0.15,"oldbeam",-0.90,false)
	for x in [l-0.14,r+0.12]:
		box(g,Vector3(x,1.713,-0.46),Vector3(0.15,1.43,0.99),"oldbeam")
	box(g,Vector3(-0.064,2.41,-0.46),Vector3(0.94,0.125,0.98),"oldbeam")
	for y in [1.45,1.92]:
		box(g,Vector3(-0.075,y,-0.675),Vector3(0.76,0.052,0.47),"oak")
		for x in [-0.24,0.24]:
			beam(g,Vector3(x,y-0.17,-0.86),Vector3(x,y-0.01,-0.40),0.036,0.044,"oldbeam")
	pot(g,Vector3(-0.31,1.95,-0.55),0.136,0.28,"urn",true)
	for i in 5:
		bowl(g,Vector3(-0.135+i*0.007,1.477+0.021*i,-0.54),0.121,0.042,"plate")
	display_service_wares(g,sill)
	var awning := service_awning()
	var canopy := group(g,awning["origin"],0,"ServiceAwning")
	canopy.rotation.z = awning["roll"]
	roof(canopy,Vector3.ZERO,awning["width"],awning["depth"],awning["pitch"],true)
	for x in awning["brackets"]:
		beam(canopy,Vector3(x,-0.45,-0.274),Vector3(x,-0.115,0.354),0.098,0.106,"oldbeam")
		beam(canopy,Vector3(x,-0.114,-0.30),Vector3(x,-0.114,0.31),0.086,0.082,"oak")
	service_corner_ivy(g)
	upper_pass(g)
	lamp_light(g,Vector3(0.04,1.94,-0.50),Color("#ffb575"),0.34,1.22,false,"ServiceShelfWarmth")

func service_corner_ivy(g: Node3D) -> void:
	var corner_ivy := group(g,Vector3(0.856,0.026,0.053))
	corner_ivy.scale = Vector3(0.51,0.86,0.76)
	ivies(corner_ivy,Vector3.ZERO,2.08,0.35,71)
	ivies(corner_ivy,Vector3(0.020,1.98,0.019),3.54,0.58,147)

func service_opening() -> Vector4:
	return Vector4(-.335,.224,2.48,1.032)

func display_service_wares(g: Node3D, sill: float) -> void:
	var stack := group(g,Vector3(0.075,sill+0.007,0.17))
	bowl(stack,Vector3.ZERO,0.169,0.10)
	bowl(stack,Vector3(-0.006,0.083,-0.012),0.159,0.10)
	bowl(stack,Vector3(-0.019,0.165,-0.028),0.151,0.093)
	bowl(g,Vector3(-0.112,sill+0.006,0.225),0.105,0.069)
	linens(group(g,Vector3(-0.203,0,0.196)),Vector2(0.31,0.343),0.28,sill+0.007,"cloth",true)
	var poster := group(g,Vector3(0.490,1.558,0.034))
	poster.scale = Vector3(0.57,0.91,1.0)
	citrus_print(poster,Vector3.ZERO)

func service_awning() -> Dictionary:
	return {"origin":Vector3(-.305,2.771,.28),"roll":-.205,"width":1.56,"depth":.68,"pitch":.37,"brackets":[-.665,.543]}

func wing_return_base(g: Node3D) -> void:
	box(g,Vector3(0.897,0.149,-1.88),Vector3(0.044,0.388,3.64),"trim")

func bevel_wing_corner(g: Node3D) -> void:
	var hull := PackedVector3Array([Vector3(0.813,-0.05,0.0),Vector3(0.904,-0.05,-0.143),Vector3(0.903,-0.05,-0.359),Vector3(0.809,-0.05,-0.359)])
	var all := hull.duplicate()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in hull.size():
		var p := hull[i]
		var q := hull[(i+1)%hull.size()]
		var rise := Vector3.UP*4.90
		quad(st,q,p,p+rise,q+rise)
		all.append(p+rise)
	mesh_node(g,st.commit(),Vector3.ZERO,"ochre")
	var body := ConvexPolygonShape3D.new()
	body.points = all
	solid(g,Vector3.ZERO,body)

func upper_pass(g: Node3D) -> void:
	var recess := group(g,Vector3(0.48,3.53,0.033),0,"UpperServiceShutters")
	window_entry(recess,0.45,0.95,true,false)
	facade_box(g,-2.02,0.901,0,4.84,0.32,"ochre",-3.47)
	box(g,Vector3(-1.89,2.43,-1.78),Vector3(0.258,4.84,3.58),"ochre",true)
	box(g,Vector3(-0.50,4.89,-1.85),Vector3(2.86,0.33,3.65),"upper")
	roof(g,Vector3(-0.56,5.15,-0.773),2.98,2.33,0.29)
	roof(g,Vector3(-0.56,5.15,-2.944),2.98,2.33,-0.29)
	var towel := group(g,Vector3(0.165,1.984,-0.455))
	beam(towel,Vector3(-0.10,0.19,0),Vector3(0.075,0.19,0),0.019,0.020,"iron")
	for i in 4:
		var x := -0.066+i*0.045
		var a := box(towel,Vector3(x,-0.01,0.013+0.015*i),Vector3(0.048,0.383-i*0.017,0.024),"cloth")
		a.rotation.z = -0.06+0.033*i

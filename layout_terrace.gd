extends "res://layout_kitchen.gd"

func porch_block() -> void:
	var rotated := group(world,TERRACE_PIVOT,TERRACE_YAW,"IndependentTerraceAxis")
	var deck := group(rotated,-TERRACE_PIVOT,0,"RaisedTerrace")
	const START := -6.04
	const END := 0.43
	box(deck,Vector3(6.57,0.116,(START+END)*0.5),Vector3(4.16,0.414,END-START),"mortar",true)
	terrace_bedding(deck,START,END)
	for i in 13:
		for j in 8:
			var x := 4.53+(j+0.5)*0.507
			var z := START+(i+0.5)*0.497
			slab(deck,Vector3(x,PORCH_Y+rng.randf_range(-0.009,0.010),z),0.489,0.483,0.092,"paver%d"%rng.randi_range(4,8),0.085)
	var support := group(deck,Vector3.ZERO,0,"SlateSteps")
	terrace_steps(support)
	terrace_step_collider(support)
	var stair := terrace_step_range()
	terrace_wall(deck,4.54,-4.03,stair.x-.014,0.77)
	terrace_wall(deck,4.55,stair.y-.005,0.41,0.80)
	var spur := group(deck,Vector3(4.57,0,-4.07),-0.13,"ParapetReturn")
	terrace_wall(spur,0.03,-1.98,0.02,0.48)
	terrace_wall(deck,8.54,START,END,0.65)
	terrace_wall(deck,8.18,-5.95,-5.49,0.72)
	ivies(group(deck,Vector3(4.32,0.018,-2.81),-PI/2.0),Vector3.ZERO,0.68,0.41,78)
	ivies(group(deck,Vector3(4.35,0.017,-3.99),-PI/2.0),Vector3.ZERO,0.75,0.41,77)
	porch_arches(deck)
	dress_terrace_tables(deck)
	planter(deck,Vector3(8.10,0.34,-2.77),1.02)
	planter(deck,Vector3(4.48,0.49,-4.32),0.59)
	lamp_light(deck,Vector3(5.35,1.60,-2.00),Color("#ffc58f"),0.24,1.68,false,"TableBouncedFill")

func dress_terrace_tables(deck: Node3D) -> void:
	for p in [Vector3(5.65,PORCH_Y,-4.77),Vector3(5.48,PORCH_Y,-2.22),Vector3(7.28,PORCH_Y,-3.71)]:
		set_table(deck,p,-0.09 if p.z < -4.0 else 0.12,p.z > -3.0)
	var near := group(deck,Vector3(5.85,PORCH_Y,-.52),.11)
	near.scale.y = .94
	set_table(near,Vector3.ZERO,-.19)

func terrace_wall(deck: Node3D, x: float, za: float, zb: float, h: float) -> void:
	box(deck,Vector3(x,h*0.44,(za+zb)*0.5),Vector3(0.39,h*0.88,zb-za),"mortar",true)
	var n := maxi(2,roundi((zb-za)/0.32))
	for row in 3:
		var lift := h*0.279*(row+1)
		for i in n:
			var z := lerpf(za,zb,(i+0.5)/n)
			var w := (zb-za)/n-0.010
			slab(deck,Vector3(x+rng.randf_range(-0.028,0.015),lift,z),0.42+rng.randf_range(-0.012,0.026),w,0.237,"paver%d"%rng.randi_range(3,7),0.075)
	for i in n:
		var z := lerpf(za,zb,(i+0.5)/n)
		slab(deck,Vector3(x,h,z),0.50,(zb-za)/n-0.009,0.118,"paver%d"%rng.randi_range(5,8),0.077)

func porch_arches(deck: Node3D) -> void:
	var g := group(deck,Vector3.ZERO,0,"ArcadeStructure")
	const AXIS := 5.39
	var stops := terrace_arch_stops()
	for z in stops:
		terrace_pier(g,AXIS,z)
	for i in range(stops.size()-1):
		var za: float = stops[i]
		var zb: float = stops[i+1]
		var h := 2.58+0.018*((za+zb)*0.5+3.23)
		var half := (zb-za)*0.5
		var arch_root := group(g,Vector3(AXIS,1.745,(za+zb)*0.5),-PI*0.5)
		var scal := group(arch_root)
		scal.scale.y = minf(0.64,h-1.86)/half
		arch_infill(scal,half,0,(h-1.745)/scal.scale.y,0.33,0.174,"lime")
		for piece in 11:
			arch_front_piece(scal,0.192,0.365,half-0.053,half+0.047,0,PI*piece/11+0.005,PI*(piece+1)/11-0.005,"paver%d"%rng.randi_range(4,7))
		for z in [za,zb]:
			box(g,Vector3(AXIS,(1.77+h)*0.5,z),Vector3(0.35,h-1.77,0.34),"lime")
		beam(g,Vector3(AXIS,h,za-0.12),Vector3(AXIS,h+0.065,zb+0.11),0.23,0.235,"oldbeam")
	terrace_roof(g)
	terrace_roof_frame(g)
	terrace_pendants(g)

func terrace_arch_stops() -> Array[float]:
	return [-6.01,-4.91,-3.34,-1.05,.31]

func terrace_roof_frame(g: Node3D) -> void:
	for i in 16:
		var z := -6.31+i*0.455
		var y := terrace_rafter_y(z)
		beam(g,Vector3(4.48,y,z),Vector3(8.75,y+0.85,z),0.112,0.119,"oak")
		beam(g,Vector3(4.43,y+0.095,z),Vector3(4.66,y+0.12,z),0.12,0.117,"oldbeam")
	for z in [-5.95,-4.08,-2.17,0.11]:
		var h: float = 3.20+0.018*(z+3.01)
		box(g,Vector3(8.45,(h+PORCH_Y)*0.5,z),Vector3(0.173,h-PORCH_Y,0.192),"oldbeam",true)
		beam(g,Vector3(8.45,h-0.61,z),Vector3(7.77,h-0.11,z),0.10,0.115,"oldbeam")
	beam(g,Vector3(8.44,3.13,-6.06),Vector3(8.44,3.27,0.39),0.20,0.182,"oldbeam")

func terrace_roof(g: Node3D) -> void:
	var r := group(g,Vector3(6.68,2.936,-2.82),-PI*0.5,"TerracottaLeanTo")
	r.rotate_object_local(Vector3.BACK,0.018)
	roof(r,Vector3.ZERO,6.64,4.47,0.21)

func terrace_pendants(g: Node3D) -> void:
	for p in [Vector3(5.80,1.78,-4.18),Vector3(6.13,1.84,-3.23),Vector3(6.48,2.07,-1.33)]:
		beam(g,p+Vector3.UP*.19,p+Vector3.UP*.63,.019,.019,"iron")
		lantern(g,p,.80 if p.z < -2 else .97)
		lamp_light(g,p-Vector3.UP*.10,Color("#ffc187"),1.38,3.33,true,"TerracePendant")

func terrace_bedding(_deck: Node3D, _start: float, _end: float) -> void:
	pass

func terrace_step_range() -> Vector2:
	return Vector2(-2.041,-.145)

func terrace_step_collider(support: Node3D) -> void:
	ramp(support,Vector3(4.14,0,-1.11),1.90,.82,PORCH_Y,-PI*.5)

func terrace_steps(support: Node3D) -> void:
	for i in 3:
		var x := 3.73+(i+0.5)*0.264
		var rise := 0.111*(i+1)
		for j in 4:
			var z := -2.04+(j+0.5)*0.474
			slab(support,Vector3(x,rise,z),0.279,0.461,0.135,"paver%d"%rng.randi_range(4,7),0.060)

func terrace_pier(g: Node3D, x: float, z: float) -> void:
	var col := group(g,Vector3(x,0,z),0,"SquareStonePier")
	slab(col,Vector3(0,0.437,0),0.458,0.438,0.112,"paver6",0.065)
	slab(col,Vector3(0,0.517,0),0.408,0.401,0.08,"paver7",0.065)
	box(col,Vector3(0,1.075,0),Vector3(0.336,1.13,0.33),"lime",true)
	for section in 3:
		var height := 0.344+section*0.38
		box(col,Vector3(0,height+0.262,0),Vector3(0.349,0.276,0.344),"paver%d"%(5+section%2))
	slab(col,Vector3(0,1.663,0),0.415,0.414,0.077,"paver7",0.075)
	slab(col,Vector3(0,1.719,0),0.460,0.444,0.066,"trim",0.067)
	box(col,Vector3(0,1.766,0),Vector3(0.388,0.088,0.37),"paver7")

func terrace_rafter_y(z: float) -> float:
	return 2.49+0.018*(z+3.01)

func horizon() -> void:
	var landscape := group(world,Vector3(3.0,0,-3.9),0,"LayeredForest")
	for layer in 4:
		var depth: float = [17.8,29.4,43.0,63.0][layer]
		var col: Color = [Color("#263b50"),Color("#34465f"),Color("#444d69"),Color("#574f72")][layer]
		var key := "distant%02d"%layer
		palette[key] = standard(col,1,0,true)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 192:
			var a := contour(TAU*i/192,layer,depth)
			var b := contour(TAU*(i+1)/192,layer,depth)
			var ba := a*Vector3(0.59,0,0.59)+Vector3.DOWN*18
			var bb := b*Vector3(0.59,0,0.59)+Vector3.DOWN*18
			quad(st,a,b,bb,ba)
			quad(st,b,a,ba,bb)
		mesh_node(landscape,st.commit(),Vector3.ZERO,key).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for tone in 3:
			var tree_key := "forest%d_%d"%[layer,tone]
			palette[tree_key] = standard(col.lerp(Color("#17283d"),0.09+tone*0.12),1,0,true)
			var batches := SurfaceTool.new()
			batches.begin(Mesh.PRIMITIVE_TRIANGLES)
			for i in 255:
				var a := TAU*(i+rng.randf())/255.0
				var s := contour(a,layer,depth)
				var inset := rng.randf_range(0.15,3.8)
				var grade := (s.y+18.0)/(Vector2(s.x,s.z).length()*0.41)
				s -= Vector3(cos(a)*inset,grade*inset+0.06,sin(a)*inset)
				var height := rng.randf_range(0.47,1.46)*(1.0+0.13*layer)
				spruce_batch(batches,s,height)
			mesh_node(landscape,batches.commit(),Vector3.ZERO,tree_key).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func contour(a: float, index: int, dist: float) -> Vector3:
	var radius := dist+1.55*sin(4*a+index)+1.09*cos(11*a)
	var base: float = [-1.23,3.54,8.27,13.5][index]
	var relief := 0.49+0.25*sin(3.0*a+index*0.88)+0.15*cos(9*a-1.48*index)+0.051*sin(19*a)
	var y := base+(3.75+index*2.04)*relief
	var shoulder := absf(wrapf(a+0.48,-PI,PI))
	y += float(index)*1.58*exp(-pow(shoulder/0.33,2))
	return Vector3(cos(a)*radius,y,sin(a)*radius)

func spruce_batch(st: SurfaceTool,p: Vector3,h: float) -> void:
	var rotation_offset := rng.randf()*TAU
	for crown in 3:
		var y := h*(0.096+crown*0.219)
		var radius := h*(0.268-crown*0.056)*rng.randf_range(0.84,1.12)
		var peak := p+Vector3(rng.randf_range(-0.055,0.045),y+h*0.59,rng.randf_range(-0.058,0.07))
		for i in 5:
			var a := TAU*i/5+rotation_offset
			var b := TAU*(i+1)/5+rotation_offset
			var corner_a := p+Vector3(cos(a)*radius,y,sin(a)*radius)
			var corner_b := p+Vector3(cos(b)*radius,y-h*0.019,sin(b)*radius)
			triangle(st,corner_a,peak,corner_b)

extends "res://finish/surface_refinement.gd"

func set_palette() -> void:
	super.set_palette()
	for i in 6:
		var clay: Color = [Color("#955446"),Color("#a5614e"),Color("#84483d"),Color("#96604e"),Color("#75443b"),Color("#a66853")][i]
		paint("roof_clay%d"%i,SET_STONE,clay, {
			"brush_mask":SLATE_MASK,"wear_tone":Color("#866750"),"wear_strength":0.55,
			"scratch_strength":0.32,"rim_strength":0.15,"light_flatten":0.50,
		},0.98)
	paint("shutter_reveal",GRAIN,Color("#3a4938"),{"brush_mask":WOOD_MASK,"exposed":Color("#746b51"),"wear":.22},.97)
	paint("pier_render",STONE,Color("#b8a28c"), {
		"exposed":Color("#92847a"),"wear":0.55,"patch_scale":4.1,"patch_cut":0.61,"light_flatten":0.48,
	},0.99)

func slab(parent: Node3D, p: Vector3, w: float, d: float, h: float, key: String, amp := 0.10) -> void:
	var name_hint := parent.name
	if name_hint != "RaisedTerrace" and name_hint != "ProjectingServiceWing" and name_hint != "RecessedKitchenBlock":
		super.slab(parent,p,w,d,h,key,amp)
		return
	var seed := finish_rng.randi()
	var relief := 0.0034 if name_hint == "RaisedTerrace" else 0.0041
	var outline := STONE_GEOMETRY.laid_outline(-w*.5,w*.5,-d*.5,d*.5,seed,.003,relief)
	var piece := STONE_GEOMETRY.stone(outline,seed%4,0.0028,h,Vector2.ZERO,0.021)
	var tone := "set%d"%finish_rng.randi_range(2,6) if name_hint == "RaisedTerrace" else "dress%d"%finish_rng.randi_range(0,5)
	var seat := p
	if name_hint == "RaisedTerrace":
		seat.y = PORCH_Y+finish_rng.randf_range(-.0016,.0018)
	mesh_node(parent,piece,seat,tone)

func roof(owner: Node3D, origin: Vector3, width: float, depth: float, pitch: float, short_roof := false) -> void:
	var g := group(owner,origin,0,"TaperedTerracottaAndFascia")
	g.rotation.x = pitch
	box(g,Vector3(0,-0.064,0),Vector3(width+0.069,0.132,depth),"roofbase")
	var end := depth*.5
	var fascia := board_mesh(width+.166,.142,.124,.007)
	mesh_node(g,fascia,Vector3(0,-.131,end-.006),"oldbeam")
	var moulding := board_mesh(width+.18,.047,.095,.004)
	mesh_node(g,moulding,Vector3(0,-.055,end+.04),"oak")
	var drip := board_mesh(width+.186,.032,.055,.003)
	mesh_node(g,drip,Vector3(0,-.017,end+.063),"roofbase")
	var cols := maxi(3,roundi(width / (0.158 if short_roof else 0.192)))
	var rows := maxi(2,roundi(depth / 0.358))
	var column_width := width/cols
	var row_depth := depth/rows
	var radius := column_width*.47
	var cover := clay_piece(row_depth+.092,radius,true)
	var pan := clay_piece(row_depth+.079,radius*1.08,false)
	var batches: Array[SurfaceTool] = []
	for i in 6:
		var set := SurfaceTool.new()
		set.begin(Mesh.PRIMITIVE_TRIANGLES)
		batches.append(set)
	for i in cols:
		var x := -width*.5+(i+.5)*column_width
		var run_shade := finish_rng.randi_range(0,5)
		for j in rows:
			var z := -depth*.5+(j+.52)*row_depth
			var skew := finish_rng.randf_range(-.025,.025)
			var transform := Transform3D(Basis(Vector3.UP,skew),Vector3(x+finish_rng.randf_range(-.008,.008),.011+finish_rng.randf_range(-.004,.008),z))
			var k := run_shade if finish_rng.randf()<.67 else finish_rng.randi_range(0,5)
			batches[k].append_from(cover,0,transform)
			if i < cols-1:
				transform.origin += Vector3(column_width*.5,-.009,-.026)
				batches[(k+2)%6].append_from(pan,0,transform)
		if i%3 == 1:
			var tail := board_mesh(.072,.123,.237,.005)
			mesh_node(g,tail,Vector3(x,-.169,end-.061),"oldbeam")
	for i in batches.size():
		var combined := batches[i].commit()
		if combined != null and combined.get_surface_count()>0:
			mesh_node(g,combined,Vector3.ZERO,"roof_clay%d"%i)

func clay_piece(length: float, radius: float, cover: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var z := length*.5
	var low := Vector2(-radius,-z)
	var size := Vector2(radius*2,length)
	for i in 9:
		var a := lerpf(.14,PI-.14,i/9.0)
		var b := lerpf(.14,PI-.14,(i+1)/9.0)
		var ha := sin(a)*.058 if cover else pow(absf(cos(a)),1.50)*.037
		var hb := sin(b)*.058 if cover else pow(absf(cos(b)),1.50)*.037
		var near_a := Vector3(cos(a)*radius,ha,z)
		var near_b := Vector3(cos(b)*radius,hb,z)
		var far_a := Vector3(near_a.x*.91,ha*.91,-z)
		var far_b := Vector3(near_b.x*.91,hb*.91,-z)
		var lip := Vector3.DOWN*.011
		STONE_GEOMETRY.plate_quad(st,near_a,near_b,far_b,far_a,low,size,2,Vector4(.12,.12,.84,.84))
		STONE_GEOMETRY.plate_quad(st,near_b,near_a,near_a+lip,near_b+lip,low,size,2,Vector4.ZERO)
		STONE_GEOMETRY.plate_quad(st,far_a,far_b,far_b+lip,far_a+lip,low,size,2,Vector4.ZERO)
		STONE_GEOMETRY.plate_quad(st,far_a+lip,far_b+lip,near_b+lip,near_a+lip,low,size,2,Vector4.ONE)
	return st.commit()

func board_mesh(width: float, height: float, depth: float, bevel: float) -> ArrayMesh:
	var w := width*.5
	var h := height*.5
	var d := depth*.5
	var corners := PackedVector2Array([
		Vector2(-w+bevel,-h),Vector2(w-bevel,-h),Vector2(w,-h+bevel),Vector2(w,h-bevel),
		Vector2(w-bevel,h),Vector2(-w+bevel,h),Vector2(-w,h-bevel),Vector2(-w,-h+bevel),
	])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var inner := Vector2((w-bevel*.72)/w,(h-bevel*.72)/h)
	for i in corners.size():
		var a := corners[i]
		var b := corners[(i+1)%corners.size()]
		var r := a*inner
		var s := b*inner
		var fa := Vector3(r.x,r.y,d)
		var fb := Vector3(s.x,s.y,d)
		var oa := Vector3(a.x,a.y,d-bevel)
		var ob := Vector3(b.x,b.y,d-bevel)
		var ta := Vector3(a.x,a.y,-d)
		var tb := Vector3(b.x,b.y,-d)
		triangle(st,Vector3(0,0,d),fb,fa)
		quad(st,fa,fb,ob,oa)
		quad(st,oa,ob,tb,ta)
		triangle(st,Vector3(0,0,-d),ta,tb)
	return st.commit()

func masonry_arch(g: Node3D, half_span: float, spring: float, rise: float, foot: float, thickness: float, z: float, _key: String) -> void:
	masonry_bedding(g,half_span,spring,rise,foot,thickness,z)
	var n := 13
	var vert := rise/half_span
	for i in n:
		var a := PI*i/n+0.0038
		var b := PI*(i+1)/n-0.0038
		var outer := half_span+thickness+finish_rng.randf_range(-0.009,0.010)
		if i == 6:
			outer += .014
		var p0 := Vector2(half_span*cos(a),spring+vert*half_span*sin(a))
		var p1 := Vector2(outer*cos(a),spring+vert*outer*sin(a))
		var p2 := Vector2(outer*cos(b),spring+vert*outer*sin(b))
		var p3 := Vector2(half_span*cos(b),spring+vert*half_span*sin(b))
		var points := PackedVector2Array([
			p0.lerp(p1,.055),p1.lerp(p0,.029),p1.lerp(p2,.083),p2.lerp(p1,.043),
			p2.lerp(p3,.045),p3.lerp(p2,.047),p3.lerp(p0,.073),p0.lerp(p3,.051),
		])
		var stone_key: String = "dress%d"%[1,4,2,0,3,2,3,1,5,0,1,2,4][i]
		stone_facing(g,points,z+finish_rng.randf_range(-.003,.005),stone_key,.0042,.216)
	for s in [-1.0,1.0]:
		var h := foot
		while h < spring-.001:
			var course := minf(spring,h+finish_rng.randf_range(.20,.34))
			if spring-course < .10:
				course = spring
			var x: float = s*(half_span+thickness*.49)
			var width := thickness+finish_rng.randf_range(-.011,.017)
			var seed := finish_rng.randi()
			var face := STONE_GEOMETRY.laid_outline(x-width*.5,x+width*.5,h,course,seed,.0055,.0037)
			stone_facing(g,face,z+finish_rng.randf_range(-.0030,.0030),"dress%d"%finish_rng.randi_range(0,5),.0031,.210)
			h = course

func masonry_bedding(_g: Node3D, _span: float, _spring: float, _rise: float, _foot: float, _depth: float, _z: float) -> void:
	pass

func curved_shutter(g: Node3D, p: Vector3, width: float, h: float, side: float, yaw: float) -> void:
	var s := group(g,p,yaw,"FittedLouverAndIronwork")
	var edge := side*width
	var rise := shutter_free_edge_rise(side)
	for x in [side*.036,edge-side*.044]:
		var t := absf(x)/width
		var height := shutter_top(h,t,rise) if rise > 0.0 else h+.085*(1.0-t)
		var stave := board_mesh(.087,height,.095,.0042)
		mesh_node(s,stave,Vector3(x,height*.5,.009),"green3")
		var front := board_mesh(.032,height-.087,.014,.0026)
		mesh_node(s,front,Vector3(x,height*.5,.056),"green2")
	for y in [.051,.79,1.63]:
		var rail := board_mesh(width,.092,.105,.0053)
		mesh_node(s,rail,Vector3(edge*.5,y,.010),"louver3")
		var inset := board_mesh(width-.090,.030,.017,.0035)
		mesh_node(s,inset,Vector3(edge*.5,y,.061),"louver2")
	var vane := board_mesh(width-.105,.050,.078,.0024)
	mesh_node(s,board_mesh(width-.106,h-.061,.012,.003),Vector3(edge*.5,(h-.061)*.5+.027,-.052),"shutter_reveal")
	shutter_crown(s,edge,h,rise)
	for i in (39 if rise > 0.0 else 33):
		var y := .12+i*.071
		if y > h+rise-.055 or absf(y-.79)<.062 or absf(y-1.63)<.062:
			continue
		var key := "louver%d"%finish_rng.randi_range(1,3)
		var inset := .052
		var vanes := vane
		if rise > 0.0 and y+.052 > h:
			var fraction := clampf((y+.052-h)/rise,0.0,.995)
			inset = maxf(.052,(1.0-sqrt(1.0-fraction*fraction))*width)
			vanes = board_mesh(width-.055-inset,.050,.078,.0024)
		var slat := mesh_node(s,vanes,Vector3(side*((width-.053+inset)*.5),y,0),key)
		slat.rotation.x = -.48
	var last := Vector3(0,h+.097 if is_zero_approx(rise) else h,.026)
	for i in 8:
		var t := (i+1)/8.0
		var tip := Vector3(edge*t,shutter_top(h,t,rise),.026)
		beam(s,last,tip,.082,.072,"green3")
		last = tip
	for y in [.278,1.805]:
		var metal := board_mesh(.206,.036,.011,.003)
		mesh_node(s,metal,Vector3(side*.103,y,.070),"iron")
		cylinder(s,Vector3(side*.020,y,.068),.066,.017,.017,"iron",11)
		for x in [.051,.121,.177]:
			ball(s,Vector3(side*x,y,.078),Vector3(.007,.007,.006),"iron",9)
	var pull := Vector3(edge-side*.109,1.003,.075)
	mesh_node(s,board_mesh(.048,.119,.014,.004),pull,"iron")
	tube(s,pull+Vector3(0,.012,.024),.030,.004,"iron")
	for y in [-.044,.048]:
		ball(s,pull+Vector3(0,y,.011),Vector3.ONE*.0058,"iron",9)
	hit_box(s,Vector3(edge*.5,h*.5,0),Vector3(width,h,.09))

func shutter_free_edge_rise(_side: float) -> float:
	return 0.0

func shutter_top(height: float, t: float, rise: float) -> float:
	if rise > 0.0:
		return height+rise*sqrt(maxf(0.0,1.0-(1.0-t)*(1.0-t)))
	return height+.095*(1.0-t*t)

func shutter_crown(s: Node3D, edge: float, height: float, rise: float) -> void:
	var crest := SurfaceTool.new()
	crest.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 8:
		var a := i/8.0
		var b := (i+1)/8.0
		var base_a := Vector3(edge*a,height-.046,-.045)
		var base_b := Vector3(edge*b,height-.046,-.045)
		var crown_a := shutter_top(height,a,rise)-.035
		var crown_b := shutter_top(height,b,rise)-.035
		var coping_a := Vector3(edge*a,crown_a,-.045)
		var coping_b := Vector3(edge*b,crown_b,-.045)
		quad(crest,base_a,base_b,coping_b,coping_a)
		quad(crest,coping_a,coping_b,base_b,base_a)
	mesh_node(s,crest.commit(),Vector3.ZERO,"shutter_reveal")

func bakery_alcove(g: Node3D) -> void:
	super.bakery_alcove(g)
	facade_box(g,-.554,.551,2.47,2.925,.16,"shadow",-.649,false)
	box(g,Vector3(0,2.552,-.378),Vector3(1.077,.079,.632),"oldbeam")
	for x in [-.42,.42]:
		box(g,Vector3(x,2.498,-.361),Vector3(.033,.027,.587),"oak")

func terrace_bedding(deck: Node3D, start: float, finish: float) -> void:
	box(deck,Vector3(6.57,.323,(start+finish)*.5),Vector3(4.145,.017,finish-start),"joint_bed")
	var edge := group(deck,Vector3(4.488,0,0),-PI*.5,"TerraceFoundation")
	var open := terrace_step_range()
	laid_foundation(edge,start,open.x-.020,.008,.326,[])
	laid_foundation(edge,open.y-.001,finish,.008,.326,[])

func terrace_pier(g: Node3D, x: float, z: float) -> void:
	var col := group(g,Vector3(x,0,z),0,"DressedStonePier")
	box(col,Vector3(0,1.075,0),Vector3(.336,1.13,.33),"pier_render",true)
	for data in [[.412,.446,.089],[.503,.398,.102],[1.657,.400,.069],[1.708,.453,.054],[1.761,.392,.061]]:
		var h: float = data[0]
		var w: float = data[1]
		var depth: float = data[2]
		var outline := STONE_GEOMETRY.laid_outline(-w*.5,w*.5,-w*.489,w*.489,finish_rng.randi(),.002,.0028)
		var dressed := STONE_GEOMETRY.stone(outline,finish_rng.randi_range(0,3),.0048,depth)
		mesh_node(col,dressed,Vector3(0,h,0),"dress%d"%finish_rng.randi_range(0,5))
	for face in [0.0,-PI*.5]:
		var finish := group(col,Vector3.ZERO,face)
		var edge := PackedVector2Array([
			Vector2(-.160,.481),Vector2(.159,.481),Vector2(.163,.647),Vector2(.129,.683),
			Vector2(.033,.672),Vector2(-.059,.690),Vector2(-.155,.658),
		])
		stone_facing(finish,edge,.166,"dress2",.0023,.013)

func terrace_rafter_y(z: float) -> float:
	return super.terrace_rafter_y(z)-.114

func terrace_tread_span() -> Vector2:
	return Vector2(3.73,.264)

func tread_bedding_dimensions() -> Vector2:
	return Vector2(.153,.244)

func terrace_steps(support: Node3D) -> void:
	var open := terrace_step_range()
	var span := terrace_tread_span()
	var bedding := tread_bedding_dimensions()
	var run_scale := span.y/.264
	for tread in 3:
		var left := span.x+tread*span.y
		var level := .111*(tread+1)
		box(support,Vector3(left+bedding.x*run_scale,level-.075,(open.x+open.y)*.5),
			Vector3(bedding.y*run_scale,.137,open.y-open.x-.005),"wall_bedding")
		var fractions := [0.0,.243,.523,.751,1.0] if tread%2==0 else [0.0,.164,.443,.688,1.0]
		for row in range(fractions.size()-1):
			var start := lerpf(open.x,open.y,fractions[row])
			var end := lerpf(open.x,open.y,fractions[row+1])
			var outline := STONE_GEOMETRY.laid_outline(left-.006*run_scale,left+.278*run_scale,start,end,finish_rng.randi(),.0048,.004)
			var tread_mesh := STONE_GEOMETRY.stone(outline,finish_rng.randi_range(0,3),.004,.131,Vector2.ZERO,.018)
			mesh_node(support,tread_mesh,Vector3(0,level,0),"dress%d"%finish_rng.randi_range(0,5))

func terrace_wall(deck: Node3D, x: float, za: float, zb: float, height: float) -> void:
	var middle := (za+zb)*.5
	var length := zb-za
	box(deck,Vector3(x,height*.443,middle),Vector3(.388,height*.894,length),"wall_bedding",true)
	for s in [-1,1]:
		var exterior := group(deck,Vector3(x+s*.194,0,middle),s*PI*.5,"BondedFacing")
		for course in 3:
			var floor_y := height*.294*course
			var top_y := height*.294*(course+1)
			var left := -length*.5
			var i := 0
			while left < length*.5-.003:
				var w: float = finish_rng.randf_range(.28,.47) if i>0 else [.38,.23,.42][course]
				var right := minf(left+w,length*.5)
				if length*.5-right < .20:
					right = length*.5
				var seed := finish_rng.randi()
				var border := STONE_GEOMETRY.laid_outline(left,right,floor_y,top_y,seed,.006,.0047)
				stone_facing(exterior,border,.007+finish_rng.randf_range(-.003,.006),"dress%d"%finish_rng.randi_range(0,5),.0035,.041)
				left = right
				i += 1
	for end in [za,zb]:
		var heading: float = 0.0 if end == zb else PI
		var edge := group(deck,Vector3(x,0,end),heading,"ReturnBond")
		for course in 3:
			var outline := STONE_GEOMETRY.laid_outline(-.193,.193,height*.294*course,height*.294*(course+1),finish_rng.randi(),.006,.0035)
			stone_facing(edge,outline,.004,"dress%d"%finish_rng.randi_range(0,5),.0033,.03)
	var count := maxi(2,roundi(length/.435))
	for i in count:
		var z0 := lerpf(za,zb,i/float(count))
		var z1 := lerpf(za,zb,(i+1)/float(count))
		var outline := STONE_GEOMETRY.laid_outline(x-.224,x+.224,z0,z1,finish_rng.randi(),.0047,.0041)
		var cap := STONE_GEOMETRY.stone(outline,finish_rng.randi_range(0,3),.0058,height*.125+.015)
		mesh_node(deck,cap,Vector3(0,height,0),"dress%d"%finish_rng.randi_range(0,5))

extends "res://finish/joinery_refinement.gd"

const POSTER = preload("res://finish/textures/orchard_print.png")
const LINEN = preload("res://finish/dyed_linen.gdshader")
var ivy_profile: ArrayMesh

func set_palette() -> void:
	super.set_palette()
	var print_stock := standard(Color.WHITE,0.99)
	print_stock.albedo_texture = POSTER
	print_stock.metallic_specular = 0
	palette["orchard_ink"] = print_stock
	paint("serving_cloth",LINEN,Color("#d4bb98"),{
		"pigment":Color("#9b4b48"),"light_flatten":.42,
	},.99)
	for i in 5:
		var leaf: StandardMaterial3D = palette["leaf%d"%i]
		leaf.vertex_color_use_as_albedo = true

func citrus_print(parent: Node3D, p: Vector3) -> void:
	var g := group(parent,p,0,"PrintedOrchardBroadside")
	g.rotation.z = -.035
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in 12:
		for u in 8:
			var a := Vector2(u/8.0,v/12.0)
			var b := Vector2((u+1)/8.0,v/12.0)
			var c := Vector2((u+1)/8.0,(v+1)/12.0)
			var d := Vector2(u/8.0,(v+1)/12.0)
			triangle(st,paper_point(a),paper_point(b),paper_point(c),a,b,c)
			triangle(st,paper_point(a),paper_point(c),paper_point(d),a,c,d)
	mesh_node(g,st.commit(),Vector3.ZERO,"orchard_ink")
	for mark in [Vector2(.051,.044),Vector2(.943,.043),Vector2(.062,.952),Vector2(.946,.949)]:
		ball(g,paper_point(mark)+Vector3.BACK*.004,Vector3(.007,.006,.004),"iron",11)

func paper_point(uv: Vector2) -> Vector3:
	var x := (uv.x-.5)*.63 + .003*sin(uv.y*30.0+uv.x*13.0)
	var y := (.5-uv.y)*.88+.003*sin(uv.x*23.0)
	var wrinkle := .00135*sin(uv.x*19+uv.y*9.7) + .00098*sin(uv.x*34-uv.y*19)
	var edge := maxf(0,absf(uv.x-.5)-.39)*maxf(0,uv.y-.70)*.50
	return Vector3(x,y,.012+wrinkle+edge)

func linens(owner: Node3D, size: Vector2, drop: float, y: float, key := "linen", stripes := false) -> void:
	if not stripes:
		super.linens(owner,size,drop,y,key,stripes)
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w := size.x*.5
	var d := size.y*.5
	for i in 21:
		var u := i/21.0
		var next := (i+1)/21.0
		for j in 16:
			var v := j/16.0
			var follow := (j+1)/16.0
			var a := Vector2(u,v)
			var b := Vector2(next,v)
			var c := Vector2(next,follow)
			var e := Vector2(u,follow)
			triangle(st,cloth_point(a,w,d,drop),cloth_point(b,w,d,drop),cloth_point(c,w,d,drop),a,b,c)
			triangle(st,cloth_point(a,w,d,drop),cloth_point(c,w,d,drop),cloth_point(e,w,d,drop),a,c,e)
	mesh_node(owner,st.commit(),Vector3.UP*y,"serving_cloth","WovenApron")

func cloth_point(uv: Vector2, w: float, d: float, drop: float) -> Vector3:
	var fold := sin(uv.x*TAU*3.0+.3)*.006 + sin(uv.x*TAU*5.0-.4)*.0024
	var x := (uv.x*2.0-1.0)*w
	if uv.y < .53:
		var t := uv.y/.53
		return Vector3(x, .007 + fold * t * t,lerpf(-d,d-.013,t))
	var t := (uv.y-.53)/.47
	var hem := sin(uv.x*8.3+1.1)*.016+sin(uv.x*13.1)*.005
	var curve := (1.0-exp(-t*7.1))*.027
	return Vector3(x + .009*sin(uv.x*13.0)*t, .007-(drop+hem)*t, d-.013+curve+fold*(.4+t)*2.0)

func bowl(parent: Node3D, pos: Vector3, radius: float, height: float, key := "bowl") -> MeshInstance3D:
	var profile := PackedVector2Array([
		Vector2(.002,0.0),Vector2(.449*radius,0.0),Vector2(.507*radius,.025*height),
		Vector2(.518*radius,.112*height),Vector2(.553*radius,.157*height),
		Vector2(.68*radius,.224*height),Vector2(.79*radius,.38*height),
		Vector2(.876*radius,.552*height),Vector2(.942*radius,.72*height),
		Vector2(.988*radius,.91*height),Vector2(radius,.963*height),
		Vector2(.993*radius,height),Vector2(.960*radius,height),
		Vector2(.925*radius,.937*height),Vector2(.900*radius,.824*height),
		Vector2(.828*radius,.630*height),Vector2(.706*radius,.435*height),
		Vector2(.560*radius,.332*height),Vector2(.330*radius,.270*height),
		Vector2(.002,.248*height),
	])
	return lathe(parent,pos,profile,key,40,12)

func pot(parent: Node3D, p: Vector3, r: float, h: float, key: String, handle := false) -> void:
	var profile := PackedVector2Array([
		Vector2(.002,.007),Vector2(r*.476,.007),Vector2(r*.54,h*.036),Vector2(r*.57,h*.086),
		Vector2(r*.67,h*.126),Vector2(r*.83,h*.22),Vector2(r*.943,h*.333),Vector2(r,h*.445),
		Vector2(r*.99,h*.553),Vector2(r*.897,h*.663),Vector2(r*.761,h*.746),
		Vector2(r*.621,h*.803),Vector2(r*.50,h*.849),Vector2(r*.456,h*.909),
		Vector2(r*.501,h*.941),Vector2(r*.530,h*.971),Vector2(r*.51,h),
		Vector2(r*.440,h),Vector2(r*.419,h*.950),Vector2(r*.399,h*.883),
		Vector2(r*.456,h*.804),Vector2(r*.43,h*.736),Vector2(.003,h*.66),
	])
	lathe(parent,p,profile,key,40,17)
	if handle:
		pitcher_handle(parent,p,r,h,key)

func lathe(parent: Node3D, pos: Vector3, profile: PackedVector2Array, key: String, count := 20, pattern_end := 0) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var crest := maxf(.003,profile[pattern_end].y)
	for band in range(profile.size()-1):
		var lo := profile[band]
		var hi := profile[band+1]
		var cross_section := profile_normal(lo,hi)
		var low_normal := cross_section
		var high_normal := cross_section
		if band > 0:
			var before := profile_normal(profile[band-1],lo)
			if before.dot(cross_section) > .55:
				low_normal = (before+cross_section).normalized()
		if band < profile.size()-2:
			var after := profile_normal(hi,profile[band+2])
			if after.dot(cross_section) > .55:
				high_normal = (cross_section+after).normalized()
		for i in count:
			var a := i/float(count)
			var b := (i+1)/float(count)
			for corner in [[lo,low_normal,a],[hi,high_normal,b],[hi,high_normal,a],
					[lo,low_normal,a],[lo,low_normal,b],[hi,high_normal,b]]:
				lathe_vertex(st,corner[0],corner[1],corner[2],crest)
	return mesh_node(parent,st.commit(),pos,key)

func profile_normal(a: Vector2, b: Vector2) -> Vector2:
	var ray := (b-a).normalized()
	return Vector2(ray.y,-ray.x)

func lathe_vertex(st: SurfaceTool, p: Vector2, normal: Vector2, u: float, crest: float) -> void:
	var theta := u*TAU
	var radial := Vector3(cos(theta),0,sin(theta))
	st.set_normal(radial*normal.x+Vector3.UP*normal.y)
	st.set_uv(Vector2(u,clampf(p.y/crest,0,1)))
	st.add_vertex(radial*p.x+Vector3.UP*p.y)

func pitcher_handle(owner: Node3D, pos: Vector3, r: float, h: float, key: String) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 18:
		for j in 10:
			var a := handle_point(i/18.0,j/10.0,r,h)
			var b := handle_point((i+1)/18.0,j/10.0,r,h)
			var c := handle_point((i+1)/18.0,(j+1)/10.0,r,h)
			var d := handle_point(i/18.0,(j+1)/10.0,r,h)
			triangle(st,a,c,b,Vector2(j/10.0,.52),Vector2((j+1)/10.0,.54),Vector2(j/10.0,.54))
			triangle(st,a,d,c,Vector2(j/10.0,.52),Vector2((j+1)/10.0,.52),Vector2((j+1)/10.0,.54))
	mesh_node(owner,st.commit(),pos,key,"ThrownLoopHandle")

func handle_point(t: float, fraction: float, r: float, h: float) -> Vector3:
	var ang := PI*t
	var center := Vector3(r*(lerpf(.62,.81,t)+.66*sin(ang)),h*(lerpf(.81,.30,t)+.035*sin(ang)),0)
	var path := Vector3(r*(.19+.66*PI*cos(ang)),h*(-.51+.035*PI*cos(ang)),0).normalized()
	var outward := path.cross(Vector3.BACK)
	var radius := r*(.09+.045*sin(ang))
	return center+(cos(fraction*TAU)*outward+sin(fraction*TAU)*Vector3.BACK)*radius

func leaf_mesh() -> ArrayMesh:
	if ivy_profile != null:
		return ivy_profile
	var rim := PackedVector3Array([
		Vector3(0,-.60,-.045),Vector3(-.105,-.35,-.022),Vector3(-.278,-.22,-.018),
		Vector3(-.423,.018,-.039),Vector3(-.466,.15,-.037),Vector3(-.353,.247,-.028),
		Vector3(-.332,.345,-.017),Vector3(-.206,.426,-.007),Vector3(-.090,.374,.011),
		Vector3(0,.287,.033),Vector3(.102,.413,.008),Vector3(.235,.426,-.004),
		Vector3(.343,.311,-.026),Vector3(.413,.174,-.048),Vector3(.397,.047,-.034),
		Vector3(.28,-.142,-.027),Vector3(.128,-.343,-.006),
	])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rib := Vector3(-.015,-.016,.071)
	for i in rim.size():
		var j := (i+1)%rim.size()
		st.set_color(Color(.92,.94,.88) if i<9 else Color(.79,.81,.70))
		triangle(st,rib,rim[i],rim[j])
		st.set_color(Color(.73,.78,.67))
		triangle(st,rib,rim[j],rim[i])
	st.set_color(Color(.95,.94,.73))
	var crown := Vector3(0,.275,.036)
	triangle(st,Vector3(-.023,-.043,.074),crown,Vector3(.005,-.025,.074))
	triangle(st,Vector3(-.017,-.047,.074),Vector3(.006,-.04,.074),Vector3(-.012,-.50,-.027))
	ivy_profile = st.commit()
	return ivy_profile

func ivies(owner: Node3D, origin: Vector3, h: float, width: float, count: int) -> void:
	var branch := group(owner,origin,0,"IvyAlongMasonry")
	var leaf := leaf_mesh()
	for i in 3:
		var last := ivy_stem(0,i,h,width)
		for k in 18:
			var t := (k+1)/18.0
			var tip := ivy_stem(t,i,h,width)
			var bark := lerpf(.011,.0042,t)
			beam(branch,last,tip,bark,bark*.86,"twigs")
			last = tip
	for i in count:
		var t := (i+finish_rng.randf())/float(count)
		var stem := ivy_stem(t,i%3,h,width)
		var side := -.97 if i%2==0 else 1.0
		var reach := finish_rng.randf_range(.014,.095)+width*.056
		var p := stem + Vector3(side*reach,finish_rng.randf_range(-.015,.034),finish_rng.randf_range(.002,.066))
		if i%4==0:
			beam(branch,stem,p,.0038,.0042,"twigs")
		var n := mesh_node(branch,leaf,p,"leaf%d"%finish_rng.randi_range(0,4))
		var size := finish_rng.randf_range(.065,.163)
		n.scale = Vector3(size*finish_rng.randf_range(.88,1.22),size,size)
		n.rotation = Vector3(finish_rng.randf_range(-.49,.61),finish_rng.randf_range(-.61,.71),side*finish_rng.randf_range(.03,1.27))

func ivy_stem(t: float, i: int, height: float, width: float) -> Vector3:
	return Vector3((i-1)*width*.22 + sin(t*7.0+i*1.84)*width*.17,t*height,.029+.016*sin(t*10.1+i))

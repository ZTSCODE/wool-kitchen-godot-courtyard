extends "res://structure.gd"

func linens(owner: Node3D, size: Vector2, drop: float, y: float, key := "linen", stripes := false) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w := size.x*0.5
	var d := size.y*0.5
	var a := Vector3(-w,0,-d)
	var b := Vector3(w,0,-d)
	var c := Vector3(w,0,d)
	var e := Vector3(-w,0,d)
	quad(st,a,b,c,e)
	for side in [[a,e],[e,c],[c,b],[b,a]]:
		var start: Vector3 = side[0]
		var finish: Vector3 = side[1]
		for i in 10:
			var f := float(i)/10.0
			var g := float(i+1)/10.0
			var p := start.lerp(finish,f)
			var q := start.lerp(finish,g)
			var br := Vector3(q.x,-drop*(0.93+0.045*cos(g*TAU*3.0)),q.z)*(1.0-0.024*sin(g*31.0))
			var bl := Vector3(p.x,-drop*(0.93+0.045*cos(f*TAU*3.0)),p.z)*(1.0-0.024*sin(f*31.0))
			quad(st,q,p,bl,br)
			quad(st,p,q,br,bl)
	mesh_node(owner,st.commit(),Vector3.UP*y,key)
	if stripes:
		for offset in [0.088,0.113]:
			box(owner,Vector3(w-offset,y+0.001,0),Vector3(0.011,0.003,d*2.0),"stripe")
			beam(owner,Vector3(w-offset,y,d+0.003),Vector3(w-offset,y-drop*0.94,d+0.004),0.013,0.004,"stripe")

func poster_shape(owner: Node3D, layer: float, key: String, points: Array) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(1,points.size()-1):
		var a: Vector2 = points[0]
		var b: Vector2 = points[i]
		var c: Vector2 = points[i+1]
		triangle(st,Vector3(a.x,a.y,layer),Vector3(b.x,b.y,layer),Vector3(c.x,c.y,layer))
		triangle(st,Vector3(a.x,a.y,layer),Vector3(c.x,c.y,layer),Vector3(b.x,b.y,layer))
	mesh_node(owner,st.commit(),Vector3.ZERO,key)

func ellipse_points(x: float, y: float, rx: float, ry: float, tilt: float, n := 14) -> Array:
	var points := []
	for i in n:
		var a := TAU*i/n
		points.append(Vector2(x,y)+Vector2(cos(a)*rx,sin(a)*ry).rotated(tilt))
	return points

func print_label(owner: Node3D, pos: Vector3, words: String, height: float, color: Color) -> void:
	var tag := Label3D.new()
	tag.position = pos
	tag.text = words
	tag.font_size = 56
	tag.pixel_size = height / 56.0
	tag.modulate = color
	tag.outline_size = 0
	tag.shaded = true
	owner.add_child(tag)

func citrus_print(parent: Node3D, p: Vector3) -> void:
	var g := group(parent,p,0,"OrchardPrint")
	g.rotation.z = -0.035
	box(g,Vector3.ZERO,Vector3(0.63,0.88,0.018),"paper")
	var corners := [Vector2(-0.27,-0.36),Vector2(0.27,0.37),Vector2(-0.27,0.37),Vector2(0.27,-0.36)]
	for c in corners:
		ball(g,Vector3(c.x,c.y,0.014),Vector3(0.009,0.009,0.009),"iron")
	poster_shape(g,0.011,"poster_ink",[Vector2(-0.24,0.22),Vector2(-0.09,0.24),Vector2(0.02,0.18),Vector2(-0.07,0.16)])
	poster_shape(g,0.011,"poster_ink",[Vector2(0.07,0.31),Vector2(0.24,0.27),Vector2(0.25,0.13),Vector2(0.16,0.18)])
	poster_shape(g,0.013,"poster_sun",ellipse_points(-0.10,0.045,0.10,0.179,-0.55))
	poster_shape(g,0.013,"poster_sun",ellipse_points(0.125,0.16,0.088,0.152,0.29))
	for i in 5:
		var a := float(i)*TAU/5
		var p2 := Vector2(0.11+cos(a)*0.07,-0.169+sin(a)*0.07)
		poster_shape(g,0.014,"poster_red",ellipse_points(p2.x,p2.y,0.061,0.04,a,7))
	poster_shape(g,0.016,"paper",ellipse_points(0.11,-0.169,0.029,0.025,0,8))
	print_label(g,Vector3(0,-0.329,0.018),"AGRUMI DEL MONTE",0.041,Color("#4e5840"))

func dress_pass(g: Node3D) -> void:
	var apron := group(g,Vector3(-0.38,0,0.38))
	linens(apron,Vector2(0.49,0.42),0.30,1.130,"cloth",true)
	bowl(g,Vector3(0.19,1.13,0.32),0.215,0.125)
	bowl(g,Vector3(0.19,1.244,0.34),0.202,0.111)
	bowl(g,Vector3(0.155,1.348,0.318),0.192,0.105)
	bowl(g,Vector3(-0.14,1.132,0.51),0.116,0.089,"plate")
	pot(g,Vector3(0.69,1.13,0.29),0.12,0.25,"jug",true)
	pot(g,Vector3(0.60,2.028,-0.65),0.16,0.35,"urn",true)
	pot(g,Vector3(0.20,2.028,-0.69),0.156,0.26,"jug")
	for i in 6:
		bowl(g,Vector3(0.40+i*0.016,1.50+i*0.041,-0.56),0.151,0.050,"plate")
	beam(g,Vector3(-0.98,2.41,-0.59),Vector3(-0.44,2.41,-0.59),0.025,0.03,"iron")
	var linen := box(g,Vector3(-0.77,2.05,-0.58),Vector3(0.26,0.66,0.046),"cloth")
	linen.rotation.z = 0.10
	citrus_print(g,Vector3(1.80,1.84,0.039))
	ivies(g,Vector3(2.38,0.11,0.085),2.08,0.63,83)
	ivies(g,Vector3(2.45,2.12,0.16),2.02,0.96,122)
	lantern(g,Vector3(-1.37,2.36,0.28),0.77)
	lamp_light(g,Vector3(-0.88,2.25,0.85),Color("#ffb477"),1.23,3.22,true,"Pass_WallLantern")
	lamp_light(g,Vector3(0.40,1.89,-0.43),Color("#ffba85"),0.40,1.46,false,"Pass_InteriorBounce")

func lantern(owner: Node3D, p: Vector3, scale_size := 1.0) -> void:
	var g := group(owner,p,0,"Lantern")
	g.scale = Vector3.ONE*scale_size
	box(g,Vector3.ZERO,Vector3(0.198,0.29,0.198),"glass").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for y in [-0.17,0.17]:
		box(g,Vector3(0,y,0),Vector3(0.235,0.041,0.235),"iron")
	for x in [-0.108,0.108]:
		for z in [-0.108,0.108]:
			box(g,Vector3(x,0,z),Vector3(0.018,0.34,0.018),"iron")
	cylinder(g,Vector3(0,0.212,0),0.08,0.032,0.155,"iron",4).rotation.y = PI/4
	tube(g,Vector3(0,0.257,0),0.041,0.007,"iron")

func leaf_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a := Vector3(0,-0.44,0)
	var b := Vector3(-0.43,-0.02,0)
	var c := Vector3(-0.31,0.24,-0.09)
	var d := Vector3(0,0.48,-0.03)
	var e := Vector3(0.31,0.24,-0.09)
	var f := Vector3(0.43,-0.02,0)
	var rib := Vector3(0,0.01,0.13)
	for edge in [[a,b],[b,c],[c,d],[d,e],[e,f],[f,a]]:
		triangle(st,rib,edge[0],edge[1])
		triangle(st,rib,edge[1],edge[0])
	return st.commit()

func ivies(owner: Node3D, origin: Vector3, h: float, width: float, count: int) -> void:
	var branch := group(owner,origin,0,"Ivy")
	var leaf := leaf_mesh()
	var vines := 4
	for i in vines:
		var offset := (i-1.5)*width*0.16
		var last := Vector3(offset,0,0.01)
		for k in 10:
			var t := (k+1)*0.1
			var here := Vector3(offset+sin(t*TAU+i*1.17)*width*0.28,t*h,0.032+t*0.10)
			beam(branch,last,here,0.011,0.012,"leaf0")
			last = here
	for i in count:
		var t := rng.randf()
		var spread := width*(0.30+cos(t*6.0+0.3)*0.12)
		var p := Vector3(sin(t*5.0)*0.14+rng.randf_range(-spread,spread),t*h,rng.randf_range(0.052,0.21))
		var n := mesh_node(branch,leaf,p,"leaf%d"%rng.randi_range(0,4))
		var s := rng.randf_range(0.095,0.228)
		n.scale = Vector3(s*rng.randf_range(0.76,1.25),s,s)
		n.rotation = Vector3(rng.randf_range(-0.62,0.77),rng.randf_range(-0.75,0.75),rng.randf_range(-2.8,2.8))

func planter(owner: Node3D, p: Vector3, size: float) -> void:
	pot(owner,p,0.20*size,0.32*size,"urn")
	var leaf := leaf_mesh()
	for i in 29:
		var a := rng.randf()*TAU
		var r := rng.randf_range(0.045,0.26)*size
		var top := p+Vector3(cos(a)*r,rng.randf_range(0.32,0.64)*size,sin(a)*r)
		if i%3==0:
			beam(owner,p+Vector3.UP*0.25*size,top,0.008,0.009,"leaf0")
		var l := mesh_node(owner,leaf,top,"leaf%d"%rng.randi_range(1,4))
		l.rotation = Vector3(rng.randf_range(-0.95,0.95),a,rng.randf_range(-1.55,1.55))
		l.scale = Vector3.ONE*rng.randf_range(0.11,0.25)*size
		if i%9==0:
			ball(owner,top+Vector3.UP*0.037,Vector3.ONE*0.031,"lemon")

func crate(owner: Node3D, p: Vector3, seed_fruit: String, yaw: float) -> void:
	var g := group(owner,p,yaw)
	for y in [0.049,0.126,0.204]:
		for z in [-0.218,0.218]:
			box(g,Vector3(0,y,z),Vector3(0.67,0.066,0.032),"oak")
	for x in [-0.322,0.322]:
		for y in [0.050,0.126,0.201]:
			box(g,Vector3(x,y,0),Vector3(0.033,0.063,0.43),"oak")
		for z in [-0.209,0.209]:
			box(g,Vector3(x,y_min(),z),Vector3(0.066,0.262,0.061),"oldbeam")
	box(g,Vector3(0,0.132,0),Vector3(0.60,0.032,0.41),"oldbeam")
	for i in 21:
		var center := Vector3(rng.randf_range(-0.275,0.275),rng.randf_range(0.162,0.26),rng.randf_range(-0.17,0.17))
		var fruit := ball(g,center,Vector3(0.057,0.062,0.057),seed_fruit)
		fruit.rotation.z = rng.randf_range(-PI,PI)

func y_min() -> float:
	return 0.119

func meal(owner: Node3D, p: Vector3, radius := 0.18) -> void:
	bowl(owner,p,radius,0.052,"plate")
	for i in 8:
		var a := i*TAU/8.0
		var v := p+Vector3(cos(a)*0.077,0.041+(i%2)*0.013,sin(a)*0.077)
		var bite := ball(owner,v,Vector3(0.063,0.028,0.045),"meal" if i%3 else "tomato")
		bite.rotation.y = -a
	for i in 7:
		var pos := p+Vector3(rng.randf_range(-0.097,0.097),0.074,rng.randf_range(-0.087,0.087))
		var herb := ball(owner,pos,Vector3(0.025,0.010,0.012),"basil")
		herb.rotation.y = rng.randf_range(-PI,PI)

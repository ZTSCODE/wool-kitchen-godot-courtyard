extends "res://craft.gd"

var world: Node3D

func make_ground() -> void:
	var path := group(world,Vector3.ZERO,0,"StoneCourtyard")
	box(path,Vector3(0.6,-0.20,1.6),Vector3(10.0,0.35,14.7),"mortar",true)
	for row in 25:
		var z := 8.55 - 0.56*row
		var x := -3.27
		while x < 5.55:
			var w := minf(5.76-x,rng.randf_range(0.43,1.04))
			var shade := rng.randi_range(1,8)
			slab(path,Vector3(x+w*0.5,rng.randf_range(-0.017,0.018),z),w-0.022,0.539+rng.randf_range(-0.014,0.012),0.10,"paver%d"%shade,rng.randf_range(0.045,0.16))
			x += w
	for i in 24:
		var z := 8.36-i*0.54
		slab(path,Vector3(-2.99,0.037,z),0.42,0.525,0.13,"trim",0.11)
	for i in 10:
		var z := 6.7-i*0.82
		for j in rng.randi_range(1,3):
			var x := -2.75+rng.randf_range(-0.10,0.44)
			var twig := box(path,Vector3(x,0.027,z+rng.randf_range(-0.31,0.31)),Vector3(0.039,0.008,0.065),"leaf%d"%rng.randi_range(1,4))
			twig.rotation.y = rng.randf_range(-PI,PI)
	hit_box(path,Vector3(1.1,0.70,8.88),Vector3(9.0,1.48,0.20))
	hit_box(path,Vector3(6.2,0.72,2.7),Vector3(0.22,1.5,12.5))
	hit_box(path,Vector3(3.53,0.70,-4.10),Vector3(4.5,1.5,0.22))

func side_wall(layout: Node3D, x: float, length: float, h: float, style: String) -> void:
	box(layout,Vector3(x,h*0.5,-0.17),Vector3(length,h,0.39),style,true)
	box(layout,Vector3(x,0.22,0.052),Vector3(length,0.43,0.17),"trim")
	for i in int(ceilf(length/0.54)):
		var w := length/ceilf(length/0.54)
		slab(layout,Vector3(x-length*0.5+(i+0.5)*w,0.448,0.11),w-0.012,0.20,0.135,"paver%d"%rng.randi_range(3,7))

func arch_front_piece(owner: Node3D, z: float, depth: float, inner: float, outer: float, foot: float, a: float, b: float, key: String) -> void:
	var pa := Vector2(cos(a),sin(a))
	var pb := Vector2(cos(b),sin(b))
	var points := [
		Vector3(pa.x*inner,foot+pa.y*inner,z),Vector3(pa.x*outer,foot+pa.y*outer,z),
		Vector3(pb.x*outer,foot+pb.y*outer,z),Vector3(pb.x*inner,foot+pb.y*inner,z)]
	var back := Vector3.BACK * -depth
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	quad(st,points[3],points[2],points[1],points[0])
	quad(st,points[0]+back,points[1]+back,points[2]+back,points[3]+back)
	for i in 4:
		var j := (i+1)%4
		quad(st,points[i],points[j],points[j]+back,points[i]+back)
	mesh_node(owner,st.commit(),Vector3.ZERO,key)

func arch_infill(owner: Node3D, r: float, foot: float, top: float, depth: float, front: float, key: String) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 12:
		var a := PI*float(i)/12.0
		var b := PI*float(i+1)/12.0
		var p := Vector3(r*cos(a),foot+r*sin(a),front)
		var q := Vector3(r*cos(b),foot+r*sin(b),front)
		var upper_p := Vector3(p.x,top,front)
		var upper_q := Vector3(q.x,top,front)
		var rear := Vector3.FORWARD*depth
		quad(st,p,q,upper_q,upper_p)
		quad(st,upper_p+rear,upper_q+rear,q+rear,p+rear)
		quad(st,q,p,p+rear,q+rear)
	mesh_node(owner,st.commit(),Vector3.ZERO,key)

func arch(owner: Node3D, r: float, foot: float, start: float, ring: float, z: float, pieces := 11) -> void:
	for i in pieces:
		var a := PI*float(i)/pieces
		var b := PI*float(i+1)/pieces
		arch_front_piece(owner,z,ring*1.4,r,r+ring,foot,a+0.006,b-0.006,"paver%d"%rng.randi_range(4,8))
	for s in [-1.0,1.0]:
		for i in 5:
			var h := (foot-start)/5.0
			box(owner,Vector3(s*(r+ring/2.0),start+(i+0.5)*h,z-ring*0.60),Vector3(ring,h-0.010,ring*1.4),"paver%d"%rng.randi_range(4,8))

func shutter(owner: Node3D, p: Vector3, width: float, height: float, yaw: float, side: float, collider := false) -> void:
	var g := group(owner,p,yaw)
	var mid := side*width/2.0
	for x in [side*0.045,side*(width-0.045)]:
		box(g,Vector3(x,height/2.0,0),Vector3(0.09,height,0.085),"green3")
	for y in [0.062,height*0.37,height*0.68,height-0.062]:
		box(g,Vector3(mid,y,0),Vector3(width,0.106,0.089),"green3")
	var n := int(height/0.079)
	for i in n:
		var y := 0.104+(height-0.21)*float(i)/float(n-1)
		if absf(y-height*0.37) < 0.061 or absf(y-height*0.68) < 0.061:
			continue
		var part := box(g,Vector3(mid,y,0),Vector3(width-0.13,0.049,0.077),"green%d"%rng.randi_range(0,4))
		part.rotation.x = -0.46
	for y in [height*0.17,height*0.79]:
		box(g,Vector3(side*0.10,y,0.048),Vector3(0.20,0.042,0.012),"iron")
		ball(g,Vector3(side*0.057,y,0.061),Vector3(0.016,0.016,0.013),"iron")
	if collider:
		var grab := side*(width-0.049)
		box(g,Vector3(grab,height*0.47,0.062),Vector3(0.047,0.112,0.025),"iron")
		beam(g,Vector3(grab,height*0.445,0.084),Vector3(grab,height*0.501,0.084),0.032,0.027,"brass")
		hit_box(g,Vector3(mid,height/2.0,0),Vector3(width,height,0.095))

func window_entry(owner: Node3D, w: float, h: float, green: bool, lit: bool) -> void:
	box(owner,Vector3(0,h/2.0,-0.045),Vector3(w+0.22,h+0.19,0.20),"trim")
	box(owner,Vector3(0,h/2.0,0.066),Vector3(w,h,0.042),"oldbeam")
	for y in [0.047,h-0.04]:
		box(owner,Vector3(0,y,0.15),Vector3(w+0.046,0.074,0.078),"oak")
	for x in [-w/2,0.0,w/2]:
		box(owner,Vector3(x,h/2.0,0.15),Vector3(0.066,h,0.075),"oak")
	for j in 3:
		for i in [-1,1]:
			var part := box(owner,Vector3(i*w*0.248,(j+0.51)*h/3.0,0.092),Vector3(w*0.43,h/3.0-0.031,0.009),"pane%d"%((j * 3 + i + 3)%3) if lit else "shadow")
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for y in [h/3.0,h*2.0/3.0]:
		box(owner,Vector3(0,y,0.151),Vector3(w,0.052,0.068),"oak")
	box(owner,Vector3(0,-0.03,0.17),Vector3(w+0.27,0.12,0.33),"trim")
	if green:
		shutter(owner,Vector3(-w*0.52,0.01,0.12),w*0.50,h,0.12,-1.0)
		shutter(owner,Vector3(w*0.52,0.01,0.12),w*0.50,h,-0.33,1.0)

func roof(owner: Node3D, origin: Vector3, width: float, depth: float, pitch: float, short_roof := false) -> void:
	var g := group(owner,origin)
	g.rotation.x = pitch
	box(g,Vector3(0,-0.075,0),Vector3(width+0.11,0.17,depth),"roofbase")
	box(g,Vector3(0,-0.19,depth/2),Vector3(width+0.22,0.20,0.15),"oldbeam")
	box(g,Vector3(0,-0.07,depth/2+0.014),Vector3(width+0.18,0.058,0.184),"oak")
	var cols := maxi(2,roundi(width/0.25))
	var rows := maxi(2,roundi(depth/0.38))
	var tile := clay_cap(depth/rows + 0.10)
	for i in cols:
		var x := width*(float(i)+0.5)/cols-width/2
		for j in rows:
			var z := depth*(float(j)+0.53)/rows-depth/2
			var n := mesh_node(g,tile,Vector3(x+rng.randf_range(-0.009,0.009),rng.randf_range(0.006,0.033),z),"tile%d"%rng.randi_range(0,4))
			n.rotation.y = rng.randf_range(-0.042,0.042)
			n.scale.y = 0.87 if short_roof else 1.0
		if i%2 == 0:
			box(g,Vector3(x,-0.19,depth/2-0.11),Vector3(0.114,0.205,0.44),"oldbeam")

func clay_cap(length: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var z := length * 0.5
	for i in 9:
		var a := lerpf(0.10,PI-0.10,float(i)/9.0)
		var b := lerpf(0.10,PI-0.10,float(i+1)/9.0)
		var front_a := Vector3(cos(a)*0.107,sin(a)*0.094,z)
		var front_b := Vector3(cos(b)*0.107,sin(b)*0.094,z)
		var rear_a := Vector3(cos(a)*0.094,sin(a)*0.082,-z)
		var rear_b := Vector3(cos(b)*0.094,sin(b)*0.082,-z)
		var interior_a := front_a * Vector3(0.84,0.83,1)
		var interior_b := front_b * Vector3(0.84,0.83,1)
		quad(st,front_a,front_b,rear_b,rear_a)
		quad(st,front_b,front_a,interior_a,interior_b)
		quad(st,interior_b,interior_a,rear_a*Vector3(0.84,0.83,1),rear_b*Vector3(0.84,0.83,1))
	return st.commit()

func kitchen_shell() -> void:
	var f := group(world,Vector3(-0.78,0,-3.73),0,"KitchenFacade")
	side_wall(f,-1.91,2.08,4.95,"lime")
	side_wall(f,1.05,0.43,4.95,"lime")
	side_wall(f,2.99,1.03,4.95,"lime")
	var enter := group(f,Vector3.ZERO)
	var floor_y := 0.235
	arch_infill(enter,0.87,2.28,4.95,0.39,0.025,"lime")
	arch(enter,0.87,2.28,floor_y,0.22,0.17)
	shutter(enter,Vector3(-0.94,floor_y,0.22),0.74,2.28,0.28,-1.0,true)
	shutter(enter,Vector3(0.94,floor_y,0.19),0.76,2.28,-0.56,1.0,true)
	for y in [2.28,2.53]:
		box(enter,Vector3(0,y,-0.083),Vector3(1.71 if y<2.4 else 1.53,0.062,0.11),"oldbeam")
	for x in [-0.50,0.0,0.50]:
		var h := 0.78 if absf(x)<0.1 else 0.64
		box(enter,Vector3(x,2.28+h/2.0,-0.087),Vector3(0.049,h,0.10),"oldbeam")
	var bake := group(f,Vector3(1.90,0,0))
	arch_infill(bake,0.62,1.93,4.95,0.40,0.025,"lime")
	arch(bake,0.62,1.93,0.18,0.16,0.153,9)
	box(bake,Vector3(0,1.22,-0.34),Vector3(1.24,2.45,0.09),"shadow",true)
	for i in 8:
		box(bake,Vector3(-0.54+i*0.154,0.58,0.022),Vector3(0.15,0.90,0.10),"barn")
	box(bake,Vector3(0,0.99,0.093),Vector3(1.27,0.083,0.11),"barn")
	for x in [-0.43,0.41]:
		for y in [0.25,0.84]:
			box(bake,Vector3(x,y,0.154),Vector3(0.31,0.051,0.020),"iron")
	for y in [1.21,1.62]:
		box(bake,Vector3(0,y,-0.08),Vector3(1.17,0.068,0.43),"oak")
		for i in 4:
			var loaf := ball(bake,Vector3(-0.43+i*0.28+rng.randf_range(-0.024,0.02),y+0.105,-0.07),Vector3(0.135,0.087,0.13),"bread")
			loaf.rotation.y = rng.randf_range(-0.4,0.4)
	for i in 2:
		var h := 0.115*(i+1)
		var z := 0.53-i*0.23
		for j in 3:
			slab(enter,Vector3(-0.61+j*0.61,h,z),0.60,0.34,0.19,"paver%d"%(6+j))
	ramp(enter,Vector3(0,0,0.36),1.78,0.76,0.235)
	var upper := group(f,Vector3(0,3.33,0.06))
	window_entry(upper,0.74,1.31,true,true)
	window_entry(group(f,Vector3(2.22,3.48,0.06)),0.70,1.06,false,true)
	slab(f,Vector3(-0.02,3.29,0.57),1.85,1.06,0.21,"trim")
	for x in [-0.78,-0.36,0.62]:
		beam(f,Vector3(x,2.90,0.14),Vector3(x,3.26,0.91),0.11,0.10,"oldbeam")
	for i in 13:
		var x := -0.81+i*0.13
		box(f,Vector3(x,3.60,1.05),Vector3(0.024,0.70,0.029),"iron")
	for y in [3.32,3.89]:
		box(f,Vector3(0,y,1.05),Vector3(1.8,0.045,0.041),"iron")
	for x in [-0.87,0.87]:
		box(f,Vector3(x,3.59,0.78),Vector3(0.036,0.67,0.53),"iron")
	roof(f,Vector3(0.13,5.03,-0.03),6.24,1.79,0.31)
	box(f,Vector3(1.42,5.41,-1.22),Vector3(3.18,2.25,1.52),"upper")
	window_entry(group(f,Vector3(2.11,5.17,-0.46)),0.52,0.94,false,false)
	roof(f,Vector3(1.42,6.61,-1.26),3.72,1.76,0.29)
	box(f,Vector3(0.56,6.93,-1.47),Vector3(0.43,1.08,0.55),"trim")
	box(f,Vector3(0.56,7.45,-1.47),Vector3(0.61,0.13,0.70),"paver4")

func pass_shell() -> Node3D:
	var g := group(world,Vector3(-3.23,0,3.93),PI/2.0,"ServiceWindow")
	side_wall(g,-2.02,1.67,3.57,"ochre")
	side_wall(g,3.26,4.06,3.57,"ochre")
	box(g,Vector3(0,0.546,-0.165),Vector3(2.43,1.092,0.385),"ochre",true)
	box(g,Vector3(0,3.05,-0.165),Vector3(2.45,1.06,0.385),"ochre",true)
	for x in [-1.21,1.21]:
		box(g,Vector3(x,1.78,0.047),Vector3(0.18,1.38,0.23),"trim")
	box(g,Vector3(0,2.51,0.059),Vector3(2.58,0.22,0.22),"oak")
	slab(g,Vector3(0,1.126,0.202),2.64,0.73,0.18,"trim",0.055)
	roof(g,Vector3(0,2.89,0.42),3.18,1.56,0.31,true)
	for x in [-1.25,1.27]:
		beam(g,Vector3(x,2.28,0.06),Vector3(x,2.66,1.00),0.108,0.13,"oldbeam")
	box(g,Vector3(0,3.95,-0.52),Vector3(5.86,1.04,0.72),"upper")
	roof(g,Vector3(-0.53,4.52,-0.30),5.60,1.68,0.31)
	window_entry(group(g,Vector3(1.54,3.50,-0.15)),0.65,0.79,true,false)
	box(g,Vector3(0,1.83,-1.04),Vector3(2.67,1.72,0.14),"oldbeam",true)
	for y in [1.46,1.99]:
		box(g,Vector3(0.26,y,-0.74),Vector3(1.49,0.07,0.47),"oldbeam")
	return g

func porch_shell() -> void:
	var porch := group(world,Vector3(0,0,-3.61),0,"DiningLoggia")
	var raised := 0.325
	box(porch,Vector3(4.16,0.132,4.14),Vector3(3.99,0.36,8.34),"trim",true)
	for i in 13:
		for j in 6:
			var y := raised + rng.randf_range(-0.003,0.004)
			slab(porch,Vector3(2.48+j*0.666,y,0.33+i*0.64),0.65,0.625,0.10,"paver%d"%rng.randi_range(4,8),0.09)
	for i in 2:
		for j in 4:
			slab(porch,Vector3(1.61+i*0.33,(i+1)*0.107,5.40+j*0.57),0.43,0.556,0.24,"paver%d"%rng.randi_range(4,8))
	ramp(porch,Vector3(1.82,0,6.26),2.25,0.86,raised,-PI/2)
	for z in [0.30,4.69,8.72]:
		var col := group(porch,Vector3(2.27,raised,z))
		slab(col,Vector3(0,0.15,0),0.59,0.58,0.18,"trim")
		box(col,Vector3(0,1.20,0),Vector3(0.39,2.28,0.42),"lime",true)
		box(col,Vector3(0,0.29,0),Vector3(0.45,0.18,0.48),"trim")
		box(col,Vector3(0,2.25,0),Vector3(0.52,0.14,0.52),"trim")
		box(col,Vector3(0,2.41,0),Vector3(0.43,0.18,0.44),"oldbeam")
	for centers in [Vector2(2.50,2.0),Vector2(6.69,1.83)]:
		var g := group(porch,Vector3(2.27,raised,centers.x),-PI/2)
		box(g,Vector3(0,2.93,0.04),Vector3(centers.y*2.0+0.54,0.26,0.34),"oldbeam")
		for i in 10:
			var a := PI*i/10.0
			var b := PI*(i+1)/10.0
			# Shallower sweeping braces across the beam span.
			var piece := group(g,Vector3(0,1.48,0.16))
			piece.scale.y = 0.41
			arch_front_piece(piece,0.013,0.285,centers.y,centers.y+0.15,1.36,a+0.004,b-0.004,"oak")
	box(porch,Vector3(5.92,3.60,4.22),Vector3(0.26,0.24,8.62),"oldbeam")
	for z in [0.32,4.68,8.13]:
		box(porch,Vector3(5.92,1.987,z),Vector3(0.22,3.38,0.24),"oldbeam",true)
		beam(porch,Vector3(5.92,2.89,z),Vector3(5.11,3.67,z),0.13,0.12,"oldbeam")
	var r := group(porch,Vector3(4.09,3.52,4.30),-PI/2)
	roof(r,Vector3.ZERO,9.07,4.48,0.18)
	for i in 13:
		var z := 0.03+i*0.707
		beam(porch,Vector3(1.92,3.055,z),Vector3(6.22,3.82,z),0.12,0.15,"oak")
	for ends in [Vector2(0.45,4.45),Vector2(7.52,8.30)]:
		low_wall(porch,2.13,ends.x,ends.y,raised)
	low_wall(porch,5.96,0.16,8.35,raised)
	for z in [1.78,4.12,6.84]:
		beam(porch,Vector3(3.82,3.18,z),Vector3(3.82,2.58,z),0.025,0.027,"iron")

func low_wall(owner: Node3D, x: float, za: float, zb: float, y: float) -> void:
	box(owner,Vector3(x,y+0.158,(za+zb)*0.5),Vector3(0.37,0.34,zb-za),"mortar",true)
	var n := maxi(2,roundi((zb-za)/0.46))
	for row in 2:
		for i in n:
			var z := lerpf(za,zb,(i+0.5)/n)
			slab(owner,Vector3(x + rng.randf_range(-0.018,0.019),y+0.16*(row+1),z),0.42,(zb-za)/n-0.017,0.20,"paver%d"%rng.randi_range(2,6))
	for j in n:
		var z := lerpf(za,zb,(j+0.5)/n)
		slab(owner,Vector3(x,y+0.41,z),0.49,(zb-za)/n-0.017,0.11,"paver%d"%rng.randi_range(5,8))

extends "res://detail.gd"

func kitchen_dress() -> void:
	var g := group(world,Vector3(-0.78,0.235,-3.73),0,"KitchenInterior")
	box(g,Vector3(0,-0.107,-1.67),Vector3(4.58,0.21,3.38),"trim",true)
	for i in 7:
		for j in 9:
			slab(g,Vector3(-2.05+j*0.504,0.003,-0.20-i*0.471),0.486,0.46,0.075,"paver%d"%rng.randi_range(4,8))
	box(g,Vector3(0,1.84,-3.23),Vector3(4.58,3.7,0.22),"interior",true)
	for x in [-2.28,2.28]:
		box(g,Vector3(x,1.82,-1.63),Vector3(0.20,3.67,3.32),"interior",true)
	box(g,Vector3(0,3.56,-1.64),Vector3(4.64,0.22,3.50),"oldbeam")
	for j in 4:
		for i in 14:
			var key := "tilewall" if (j+i)%7 else "paver8"
			box(g,Vector3(-2.14+i*0.307+(j%2)*0.075,0.92+j*0.24,-3.105),Vector3(0.296,0.228,0.02),key)
	var counter := group(g,Vector3(-0.48,0,-2.25),0,"KitchenBench")
	box(counter,Vector3(0,0.455,0),Vector3(2.44,0.86,0.69),"green1",true)
	box(counter,Vector3(0,0.915,0),Vector3(2.51,0.114,0.77),"oak")
	for x in [-0.85,-0.285,0.28,0.845]:
		box(counter,Vector3(x,0.50,0.354),Vector3(0.54,0.58,0.027),"green2")
		box(counter,Vector3(x,0.73,0.382),Vector3(0.11,0.028,0.026),"iron")
	box(counter,Vector3(0.56,0.984,0.12),Vector3(0.46,0.042,0.30),"oak")
	meal(counter,Vector3(-0.23,0.975,0.18),0.186)
	bowl(counter,Vector3(0.73,0.976,-0.12),0.10,0.09)
	for i in 6:
		ball(counter,Vector3(0.56+rng.randf_range(-0.14,0.10),1.014,0.10+rng.randf_range(-0.11,0.10)),Vector3(0.044,0.032,0.039),"tomato")
	pot(counter,Vector3(-0.95,0.971,-0.13),0.11,0.233,"jug",true)
	var stove := group(g,Vector3(1.47,0,-2.55))
	box(stove,Vector3(0,0.45,0),Vector3(0.89,0.90,0.64),"stove",true)
	box(stove,Vector3(0,0.91,0),Vector3(0.92,0.048,0.68),"iron")
	for p in [Vector3(-0.22,0.937,-0.14),Vector3(0.22,0.937,0.16)]:
		cylinder(stove,p,0.019,0.144,0.144,"shadow",14)
	pot(stove,Vector3(0.21,0.946,0.15),0.136,0.23,"urn",true)
	for y in [1.93,2.44]:
		box(g,Vector3(-0.24,y,-2.89),Vector3(3.26,0.07,0.44),"oak")
		for i in 7:
			var x := -1.69+0.45*i+rng.randf_range(-0.035,0.035)
			if i%3==1:
				pot(g,Vector3(x,y+0.036,-2.83),0.121,0.24,"urn" if i%2 else "jug")
			else:
				bowl(g,Vector3(x,y+0.037,-2.81),0.153,0.08,"bowl")
	for i in 4:
		var pos := Vector3(-1.48+i*0.42,1.64+(i%2)*0.11,-2.94)
		beam(g,pos+Vector3.UP*0.11,pos+Vector3.UP*0.41,0.024,0.026,"iron")
		cylinder(g,pos,0.032,0.145+i*0.01,0.134+i*0.01,"copper",18).rotation.x = PI/2.0
	beam(g,Vector3(0,3.45,-1.76),Vector3(0,2.78,-1.76),0.020,0.022,"iron")
	cylinder(g,Vector3(0,2.72,-1.76),0.15,0.07,0.27,"copper")
	cylinder(g,Vector3(0,2.637,-1.76),0.030,0.199,0.199,"bulb").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lamp_light(g,Vector3(-0.08,2.49,-1.56),Color("#ffb471"),2.66,5.60,true,"Kitchen_Practical")
	lamp_light(g,Vector3(0.10,1.73,-0.27),Color("#ffb67a"),0.92,3.74,true,"Kitchen_DoorSpill")
	lamp_light(g,Vector3(-1.55,2.11,-2.09),Color("#ffd0a1"),0.40,2.72,false,"Kitchen_Backsplash")
	var yard := group(world,Vector3.ZERO)
	crate(yard,Vector3(1.59,0.016,-3.12),"tomato",0.09)
	crate(yard,Vector3(1.54,0.275,-3.14),"lemon",-0.12)
	hit_box(yard,Vector3(1.56,0.26,-3.16),Vector3(0.68,0.52,0.51))
	planter(yard,Vector3(-2.24,0.03,-3.12),1.12)
	box(yard,Vector3(-3.41,1.86,-2.18),Vector3(0.37,3.73,2.98),"ochre",true)
	ivies(group(yard,Vector3(-3.19,0,-1.36),PI/2),Vector3.ZERO,3.45,0.76,155)
	ivies(yard,Vector3(0.36,2.83,-3.63),2.05,0.74,102)
	planter(yard,Vector3(-0.11,3.31,-3.05),0.69)
	planter(yard,Vector3(-2.91,0.03,5.89),0.76)

func chair(owner: Node3D, p: Vector3, yaw: float, key: String) -> void:
	var g := group(owner,p,yaw)
	var w := 0.386
	box(g,Vector3(0,0.454,0),Vector3(w,0.061,0.38),key)
	hit_box(g,Vector3(0,0.225,0),Vector3(w,0.45,0.38))
	for x in [-0.16,0.16]:
		beam(g,Vector3(x*1.15,0,0.165),Vector3(x,0.46,0.153),0.037,0.044,key)
		beam(g,Vector3(x*1.12,0,-0.15),Vector3(x*0.98,0.91,-0.225),0.040,0.047,key)
		beam(g,Vector3(x,0.21,-0.195),Vector3(x,0.21,0.175),0.027,0.028,key)
	for y in [0.57,0.87]:
		box(g,Vector3(0,y,-0.20),Vector3(w,0.064,0.037),key)
	for i in 4:
		var x := -0.117+i*0.078
		beam(g,Vector3(x,0.55,-0.193),Vector3(x,0.88,-0.224),0.027,0.028,key)

func set_table(owner: Node3D, p: Vector3, yaw: float, prime := false) -> void:
	var g := group(owner,p,yaw)
	var tx := 1.26 if prime else 1.04
	var tz := 1.13 if prime else 0.92
	box(g,Vector3(0,0.743,0),Vector3(tx,0.085,tz),"oak")
	hit_box(g,Vector3(0,0.42,0),Vector3(tx*0.89,0.84,tz*0.90))
	for x in [-0.39,0.39]:
		for z in [-0.34,0.34]:
			beam(g,Vector3(x*1.12,0,z*1.12),Vector3(x,0.75,z),0.066,0.067,"oldbeam")
	linens(g,Vector2(tx+0.07,tz+0.07),0.235 if prime else 0.194,0.788,"linen")
	for side in [-1,1]:
		for trim in [0.036,0.057]:
			box(g,Vector3(side*((tx+0.07)*0.5-trim),0.789,0),Vector3(0.009,0.002,(tz+0.07)*0.994),"selvedge")
	for p2 in [Vector3(-0.33,0.796,0.22),Vector3(0.28,0.796,-0.23)]:
		meal(g,p2,0.172 if prime else 0.153)
		var fx: float = p2.x + (0.225 if prime else 0.201)
		beam(g,Vector3(fx,0.798,p2.z-0.08),Vector3(fx,0.801,p2.z+0.065),0.012,0.011,"brass")
	bowl(g,Vector3(-0.37,0.8,-0.26),0.082,0.113,"jug")
	bowl(g,Vector3(0.40,0.8,0.32),0.079,0.101,"jug")
	pot(g,Vector3(0.056,0.80,0.063),0.080,0.183,"urn",true)
	cylinder(g,Vector3(-0.043,0.866,-0.112),0.113,0.030,0.038,"paper")
	var flame := ball(g,Vector3(-0.043,0.935,-0.112),Vector3(0.017,0.033,0.015),"bulb")
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if prime:
		lamp_light(g,Vector3(-0.06,1.12,-0.12),Color("#ffc992"),0.29,1.57,false,"Table_LocalFill")
	table_seats(g,prime)

func table_seats(g: Node3D, prime: bool) -> void:
	chair(g,Vector3(-0.19,0,0.93),PI+0.16,"blue")
	chair(g,Vector3(0.34,0,-0.85),-0.20,"blue")
	chair(g,Vector3(0.93,0,0.14),-PI/2-0.11,"oak")
	if not prime:
		chair(g,Vector3(-0.82,0,0),PI/2+0.18,"blue")

func porch_dress() -> void:
	var g := group(world,Vector3.ZERO,0,"DiningDetails")
	set_table(g,Vector3(4.28,0.325,2.84),-0.11,true)
	set_table(g,Vector3(4.27,0.325,-1.26),0.17)
	set_table(g,Vector3(4.76,0.325,0.63),-0.13)
	for point in [Vector3(3.82,2.52,-1.83),Vector3(3.82,2.52,0.51),Vector3(3.82,2.52,3.23)]:
		lantern(g,point,0.88)
		lamp_light(g,point+Vector3(0,-0.21,0.055),Color("#ffbf82"),1.70,3.75,true,"Porch_Pendant")
	planter(g,Vector3(2.38,0.735,0.44),0.75)
	planter(g,Vector3(5.63,0.325,4.12),1.16)
	ivies(g,Vector3(1.96,0.042,-0.75),0.69,0.54,51)
	ivies(g,Vector3(1.98,0.056,0.64),0.58,0.43,43)
	ivies(g,Vector3(2.29,0.13,-3.22),1.75,0.55,89)

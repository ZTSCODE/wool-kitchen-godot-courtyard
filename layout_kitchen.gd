extends "res://layout_shell.gd"

func kitchen_block() -> void:
	var g := group(world,KITCHEN_ORIGIN,KITCHEN_YAW,"RecessedKitchenBlock")
	const OPEN := 0.645
	const RISE := 0.54
	const SPRING := 2.32
	const HEAD := 3.51
	var bakery := bakery_center()
	const BREAD_W := 0.53
	facade_box(g,-1.65,-OPEN,-0.04,HEAD,0.43,"lime")
	facade_box(g,OPEN,bakery-BREAD_W,-0.04,HEAD,0.43,"lime")
	facade_box(g,bakery+BREAD_W,5.75,-0.04,HEAD,0.43,"lime")
	plinth(g,-1.62,-OPEN-0.17,0.045,0.28)
	plinth(g,OPEN+0.17,bakery-BREAD_W-0.13,0.045,0.28)
	plinth(g,bakery+BREAD_W+0.12,5.68,0.045,0.28)
	elliptical_infill(g,OPEN,SPRING,RISE,HEAD,0.43,"lime")
	masonry_arch(g,OPEN,SPRING,RISE,0.17,0.171,0.086,"trim")
	kitchen_transom(g,OPEN,SPRING,RISE)
	kitchen_louvers(g,OPEN)
	kitchen_threshold_steps(g)
	bakery_alcove(group(g,Vector3(bakery,0,0),0,"BakeryHalfDoor"))
	kitchen_shallow_roof(g)
	var upper := group(g,Vector3(0.78,0,-0.45),-0.083,"OffsetUpperFloor")
	kitchen_second_storey(group(upper,Vector3(-0.78,0,0.45)))
	set_kitchen_interior(g)
	crate(g,Vector3(1.57,0.016,0.44),"tomato",0.07)
	crate(g,Vector3(1.51,0.254,0.42),"lemon",-0.10)
	hit_box(g,Vector3(1.56,0.26,0.44),Vector3(0.68,0.52,0.49))
	menu_easel(g,Vector3(1.15,0,0.49))
	planter(g,Vector3(-1.14,0.027,0.30),0.78)

func bakery_center() -> float:
	return 2.25

func kitchen_threshold_steps(g: Node3D) -> void:
	for grade in 2:
		for i in 3:
			slab(g,Vector3(-0.49+i*0.49,0.087+grade*0.081,0.50-grade*0.20),0.484,0.30,0.16,"paver%d"%(6+i),0.045)
	ramp(g,Vector3(0,0,0.25),1.42,0.78,0.171)

func kitchen_shallow_roof(g: Node3D) -> void:
	roof(g,Vector3(2.11,3.60,0),7.89,0.94,0.38)

func kitchen_transom(g: Node3D, span: float, spring: float, rise: float) -> void:
	facade_box(g,-span,span,2.33,2.52,0.19,"oldbeam",-0.16,false)
	transom(g,span-0.027,spring-0.019,rise*0.90)

func kitchen_louvers(g: Node3D, span: float) -> void:
	curved_shutter(g,Vector3(-span-0.018,0.17,0.086),0.51,2.08,-1,1.04)
	curved_shutter(g,Vector3(span+0.025,0.17,0.125),0.59,2.144,1,-0.43)

func bakery_alcove(g: Node3D) -> void:
	const W := 0.53
	elliptical_infill(g,W,2.10,0.420,3.51,0.42,"lime")
	masonry_arch(g,W,2.10,0.42,0.165,0.13,0.083,"trim")
	facade_box(g,-W,W,0,2.54,0.14,"shadow",-0.67)
	for x in [-0.51,0.50]:
		box(g,Vector3(x,1.25,-0.334),Vector3(0.082,2.52,0.60),"oldbeam")
	var shelf_heights := bakery_shelf_heights()
	for shelf_index in shelf_heights.size():
		var y := shelf_heights[shelf_index]
		box(g,Vector3(0,y,-0.37),Vector3(1.02,0.062,0.49),"oak")
		if shelf_index == 2:
			continue
		for i in 4:
			var x := -0.37+i*0.239+rng.randf_range(-0.035,0.024)
			bread_loaf(g,Vector3(x,y+.031,-.216),i,shelf_index)
	bakery_half_door(g)

func bread_loaf(g: Node3D, p: Vector3, index: int, _shelf: int) -> void:
	var bread := ball(g,p+Vector3.UP*.060,Vector3(.101,.081,.105),"bread",11)
	bread.rotation.y = -.35+.19*index
	for j in 2:
		beam(g,p+Vector3(-.046+j*.054,.128,.029),p+Vector3(-.025+j*.054,.123,.073),.008,.010,"meal")

func bakery_shelf_heights() -> Array[float]:
	return [1.15,1.56,1.99]

func bakery_half_door(g: Node3D) -> void:
	for i in 8:
		box(g,Vector3(-0.46+i*0.132,0.527,-0.017),Vector3(0.129,1.035+0.013*sin(i*2),0.088),"barn")
	for y in [0.17,0.64,1.055]:
		box(g,Vector3(0,y,0.031),Vector3(1.06,0.070,0.074),"barn")
	for y in [0.21,0.88]:
		for s in [-1.0,1.0]:
			box(g,Vector3(s*0.38,y,0.067),Vector3(0.236,0.029,0.018),"iron")
			ball(g,Vector3(s*0.29,y,0.079),Vector3.ONE*0.012,"iron")
	tube(g,Vector3(-0.044,0.75,0.063),0.043,0.007,"iron")
	hit_box(g,Vector3(0,0.54,-0.02),Vector3(1.07,1.15,0.11))

func kitchen_second_storey(g: Node3D) -> void:
	facade_box(g,-1.39,3.67,3.48,5.29,1.46,"upper",-0.48,false)
	var balcony := group(g,Vector3(0.78,3.47,-0.399),0,"KitchenBalcony")
	window_entry(group(balcony,Vector3(0,0.11,0.02)),0.557,1.242,true,true)
	slab(balcony,Vector3(0,0.112,0.377),1.327,0.753,0.154,"trim",0.052)
	for x in [-0.48,0.41]:
		beam(balcony,Vector3(x,-0.184,0.02),Vector3(x,0.021,0.61),0.083,0.084,"oldbeam")
	for y in [0.18,0.60]:
		beam(balcony,Vector3(-0.63,y,0.725),Vector3(0.63,y,0.725),0.028,0.032,"iron")
	for i in 10:
		var x := -0.617+i*0.137
		beam(balcony,Vector3(x,0.124,0.72),Vector3(x,0.63,0.72),0.020,0.024,"iron")
	for x in [-0.61,0.61]:
		beam(balcony,Vector3(x,0.602,0.72),Vector3(x,0.602,0.091),0.025,0.028,"iron")
		for z in [0.27,0.51]:
			beam(balcony,Vector3(x,0.12,z),Vector3(x,0.60,z),0.020,0.021,"iron")
	planter(balcony,Vector3(0.51,0.114,0.42),0.64)
	ivies(group(balcony,Vector3(0.69,-1.05,0.58)),Vector3.ZERO,1.63,0.43,139)
	window_entry(group(g,Vector3(-0.39,3.95,-0.445)),0.55,0.84,true,false)
	window_entry(group(g,Vector3(2.43,3.79,-0.446)),0.626,0.65,false,true)
	roof(g,Vector3(0.965,5.33,-0.55),5.45,1.63,0.34)
	kitchen_tower(g)

func kitchen_tower(g: Node3D) -> void:
	facade_box(g,2.93,4.97,3.64,7.22,1.37,"upper",-1.20,false)
	box(g,Vector3(4.96,5.46,-1.75),Vector3(0.072,3.54,1.92),"upper")
	window_entry(group(g,Vector3(4.09,4.05,-1.16)),0.38,0.71,false,false)
	window_entry(group(g,Vector3(3.83,5.52,-1.16)),0.42,0.82,false,false)
	roof(g,Vector3(3.92,5.30,-1.22),2.24,1.42,0.26)
	roof(g,Vector3(3.98,7.25,-1.79),2.32,1.69,0.29)

func menu_easel(parent: Node3D, p: Vector3) -> void:
	var g := group(parent,p,-0.18,"DailyMenu")
	for s in [-1.0,1.0]:
		var x: float = s*0.149
		beam(g,Vector3(x,0,0.16),Vector3(x,0.76,-0.013),0.034,0.039,"oak")
		beam(g,Vector3(x,0,-0.20),Vector3(x,0.76,-0.013),0.033,0.036,"oldbeam")
	var board := group(g,Vector3(0,0.43,0.074))
	board.rotation.x = -0.225
	box(board,Vector3.ZERO,Vector3(0.302,0.50,0.036),"oak")
	box(board,Vector3(0,0,0.021),Vector3(0.25,0.45,0.017),"shadow")
	print_label(board,Vector3(0,0.131,0.034),"OGGI",0.056,Color("#e2c79a"))
	print_label(board,Vector3(0,0.001,0.034),"Pane di casa",0.025,Color("#e2c79a"))
	print_label(board,Vector3(0,-0.061,0.034),"Torta al limone",0.024,Color("#e2c79a"))

func set_kitchen_interior(parent: Node3D) -> void:
	var g := group(parent,Vector3(0,0.171,-0.16),0,"KitchenWorkingRoom")
	box(g,Vector3(0,-0.107,-1.31),Vector3(3.17,0.21,2.93),"trim",true)
	box(g,Vector3(0,1.59,-2.70),Vector3(3.22,3.25,0.22),"interior",true)
	for x in [-1.55,1.55]:
		box(g,Vector3(x,1.58,-1.39),Vector3(0.172,3.22,2.94),"interior",true)
	box(g,Vector3(0,3.22,-1.43),Vector3(3.31,0.17,2.95),"oldbeam")
	for i in 5:
		for j in 7:
			box(g,Vector3(-1.34+j*0.428,0.78+i*0.235,-2.577),Vector3(0.411,0.219,0.035),"tilewall" if (i*7+j)%8 else "paver8")
	var desk := group(g,Vector3(-0.16,0,-1.83))
	var fronts := worktop_materials()
	box(desk,Vector3(0,0.458,0),Vector3(2.12,0.88,0.74),fronts[0],true)
	box(desk,Vector3(0,0.915,0.008),Vector3(2.19,0.107,0.81),"oak")
	for i in 4:
		var x := -0.788+0.525*i
		box(desk,Vector3(x,0.519,0.381),Vector3(0.49,0.549,0.049),fronts[1])
		box(desk,Vector3(x,0.683,0.416),Vector3(0.108,0.020,0.028),"iron")
	meal(desk,Vector3(-0.125,0.968,0.132),0.172)
	pot(desk,Vector3(-0.70,0.967,0.12),0.090,0.229,"jug",true)
	bowl(desk,Vector3(0.61,0.970,0.035),0.138,0.109)
	for y in [1.79,2.36]:
		box(g,Vector3(-0.04,y,-2.36),Vector3(2.36,0.072,0.39),"oak")
		for i in 6:
			var p := Vector3(-0.98+0.385*i+rng.randf_range(-0.034,0.034),y+0.038,-2.30)
			if i%3==0:
				pot(g,p,0.108,0.215,"urn" if i==0 else "jug")
			else:
				bowl(g,p,0.137,0.075,"bowl")
	hang_kitchen_pans(g)
	var pendant := kitchen_pendant_offset()
	beam(g,pendant+Vector3(0,3.18,-1.40),pendant+Vector3(0,2.68,-1.40),0.019,0.019,"iron")
	cylinder(g,pendant+Vector3(0,2.66,-1.40),0.128,0.063,0.247,"copper",18)
	cylinder(g,pendant+Vector3(0,2.584,-1.40),0.029,0.18,0.18,"bulb",18).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lamp_light(g,pendant+Vector3(-0.04,2.41,-1.36),Color("#ffb574"),2.68,4.98,true,"KitchenLamp")
	lamp_light(parent,Vector3(0.01,1.64,-0.23),Color("#ffc589"),1.28,3.26,true,"KitchenThreshold")

func kitchen_pendant_offset() -> Vector3:
	return Vector3.ZERO

func worktop_materials() -> Array[String]:
	return ["green2","green3"]

func hang_kitchen_pans(g: Node3D) -> void:
	for i in 4:
		var p := Vector3(-0.85+(i*0.433),1.50+(i%2)*0.055,-2.18)
		beam(g,p+Vector3.UP*0.09,p+Vector3.UP*0.31,0.023,0.023,"iron")
		var pan := cylinder(g,p,0.038,0.113+i*0.015,0.106+i*0.014,"copper",21)
		pan.rotation.x = PI/2

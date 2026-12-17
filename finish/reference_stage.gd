extends "res://finish/courtyard_refined.gd"

const AMBER_PAPER = preload("res://finish/amber_paper.gdshader")
const KITCHEN_LIGHT_LAYER := 10
const DUSK_SUN_ANGLE := Vector3(-31.0,37.0,0.0)
const HILL_COLS := [960.0,1068.0,1155.0,1244.0,1322.0,1395.0,1513.0,1587.0,1672.0,1850.0]
const HILL_ROWS := [
	[448.0,440.0,458.0,488.0,453.0,455.0,475.0,458.0,401.0,380.0],
	[323.0,309.0,287.0,296.0,308.0,301.0,269.0,259.0,227.0,210.0],
	[254.0,221.0,229.0,245.0,246.0,230.0,217.0,228.0,197.0,175.0],
	[175.0,166.0,179.0,190.0,201.0,188.0,165.0,160.0,143.0,123.0],
]

var landscape_rng := RandomNumberGenerator.new()
func set_palette() -> void:
	super.set_palette()
	paint("service_shadow_wood",GRAIN,Color("#271f1c"),{
		"brush_mask":WOOD_MASK,"exposed":Color("#69513e"),"wear":.39,
	},.99)
	paint("service_fascia",GRAIN,Color("#3d2d29"),{
		"brush_mask":WOOD_MASK,"exposed":Color("#76513d"),"wear":.31,
	},.98)
	paint("lantern_liner",AMBER_PAPER,Color("#ffc675"),{},1.0)
	paint("soffit",GRAIN,Color("#775044"),{
		"brush_mask":WOOD_MASK,"exposed":Color("#a46d50"),"wear":.33,"light_flatten":.57,
	},.99)
	paint("worktop_base",GRAIN,Color("#a68669"),{
		"brush_mask":WOOD_MASK,"exposed":Color("#a78364"),"wear":.32,
	},.98)
	paint("worktop_panel",GRAIN,Color("#bb956c"),{
		"brush_mask":WOOD_MASK,"exposed":Color("#967761"),"wear":.39,
	},.98)
	palette["tilewall"] = standard(Color("#f0cb93"),.99)
	palette["pan_rim"] = standard(Color("#934836"),.91)
	palette["pan_copper"] = standard(Color("#bc6741"),.88)
	for i in 3:
		var window_light := standard(Color("#d58336").lerp(Color("#e69e4c"),i*.5),.91,.49+i*.07)
		window_light.emission = Color("#ec4c0b").lerp(Color("#ffa045"),i*.30)
		palette["pane%d"%i] = window_light
		var rear_pane := window_light.duplicate() as StandardMaterial3D
		rear_pane.albedo_color = window_light.albedo_color.darkened(.18)
		rear_pane.emission_energy_multiplier *= .46
		palette["rear_pane%d"%i] = rear_pane
	var slate := ["474954","56525b","4d4e60","58535a","4b4d5a","60565b","53545f"]
	for i in slate.size():
		paint("set%d"%i,SET_STONE,Color("#"+slate[i]),{
			"brush_mask":SLATE_MASK,"wear_tone":Color("#8e7b72"),
			"wear_strength":.63,"scratch_strength":.32,"rim_strength":.31,"light_flatten":.56,
		},.99)
	paint("joint_bed",STONE,Color("#977d69"),{
		"exposed":Color("#746457"),"wear":.37,"patch_scale":16.0,"patch_cut":.50,"light_flatten":.53,
	},.99)
	for i in 5:
		(palette["dry_leaf%d"%i] as StandardMaterial3D).albedo_color = Color("#dd9c37").lerp(Color("#bea147"),i*.18)
	paint("paving_border",STONE,Color("#776761"),{
		"exposed":Color("#9b8173"),"wear":.52,"patch_scale":11.0,"patch_cut":.55,
	},.99)
	var footing := ["9f8981","b09481","a18b7f","af9584","b59a83","a98775"]
	for i in footing.size():
		paint("foot%d"%i,SET_STONE,Color("#"+footing[i]),{
			"brush_mask":SLATE_MASK,"wear_tone":Color("#806b61"),
			"scratch_strength":.59,"plaster_trace":.14,
			"historic_plaster":Color("#bd9474"),"footing_weathering":.55,"rim_strength":.23,
		},.99)
	var green_range := ["536642","5f744e","62784e","6c8255","718658"]
	for i in green_range.size():
		for kind in ["green","louver"]:
			paint("%s%d"%[kind,i],GRAIN,Color("#"+green_range[i]), {
				"brush_mask":WOOD_MASK,"exposed":Color("#8b7649"),"wear":.41,
				"light_flatten":.47,"follow_x":kind=="louver",
			},.98)
	paint("barn",GRAIN,Color("#a85246"),{
		"brush_mask":WOOD_MASK,"exposed":Color("#90684c"),"wear":.45,
	},.98)
	paint("lime",STONE,Color("#a68c91"),{
		"exposed":Color("#836c76"),"wear":.68,"patch_scale":2.64,"patch_cut":.615,
	},.99)
	paint("upper",STONE,Color("#a5a0a7"),{
		"exposed":Color("#8d8888"),"wear":.60,"patch_scale":1.90,"patch_cut":.66,
	},.99)
	paint("rear_plaster",STONE,Color("#a2858b"),{
		"exposed":Color("#82707a"),"wear":.64,"patch_scale":2.64,"patch_cut":.615,
		"directional_gain":.66,
	},.99)
	paint("tower_lower",STONE,Color("#98949c"),{
		"exposed":Color("#7e788a"),"wear":.49,"patch_scale":1.90,"patch_cut":.63,
		"directional_gain":.60,
	},.99)
	paint("tower_top",STONE,Color("#8990a6"),{
		"exposed":Color("#717b90"),"wear":.42,"patch_scale":1.72,"patch_cut":.65,
		"directional_gain":.31,
	},.99)
	paint("front_ochre",LIME_COAT,Color("#eaa05a"),{
		"brush_mask":LIME_MASK,"exposed":Color("#a58c7e"),"pale":Color("#ebb16f"),
		"origin":AXES.WING_ORIGIN,"wing_x":Vector3.RIGHT.rotated(Vector3.UP,AXES.WING_YAW),
		"light_flatten":.42,"contact_wear":.78,
	},.99)

func kitchen_block() -> void:
	super.kitchen_block()
	var kitchen := world.get_node("RecessedKitchenBlock") as Node3D
	for child in kitchen.get_children():
		if child is MeshInstance3D and child.position.x > .65 and child.get_meta("surface_key","") == "lime":
			replace_surface(child,"rear_plaster")

func bakery_alcove(g: Node3D) -> void:
	super.bakery_alcove(g)
	for child in g.find_children("*","MeshInstance3D",true,false):
		if child.get_meta("surface_key","") == "lime":
			replace_surface(child,"rear_plaster")

func window_entry(owner: Node3D, width: float, height: float, green: bool, lit: bool) -> void:
	super.window_entry(owner,width,height,green,lit)
	if not lit or green:
		return
	for child in owner.get_children():
		if child is MeshInstance3D:
			for i in 3:
				if child.material_override == palette["pane%d"%i]:
					child.material_override = palette["rear_pane%d"%i]
					break

func plinth(g: Node3D, x0: float, x1: float, face: float, height: float) -> void:
	if g.name != "ProjectingServiceWing":
		super.plinth(g,x0,x1,face,height)
		return
	laid_foundation(g,-2.02,-.393,.234,.413,[-2.02,-1.48,-.96,-.393],true)
	laid_foundation(g,-.393,.827,.010,.432,[-.393,.216,.608,.827],true)
	var corner := group(g,Vector3(-.394,0,0),PI*.5,"FoundationReturnAtServiceWall")
	laid_foundation(corner,-.234,.005,.007,.413,[])

func floor_bedding_height() -> float:
	return -.0042

func foundation_bedding(frame: Node3D, x0: float, x1: float, surface: float, h: float, foreground: bool) -> void:
	if not foreground:
		super.foundation_bedding(frame,x0,x1,surface,h,foreground)
		return
	var height := h-.042
	box(frame,Vector3((x0+x1)*.5,height*.5,surface-.018),
		Vector3(x1-x0,height,.027),"wall_bedding")

func pass_block() -> void:
	super.pass_block()
	var wing := world.get_node("ProjectingServiceWing") as Node3D
	var opening := service_opening()
	var sill_bed := group(wing,Vector3.ZERO,0,"MortarAndTimberWindowReveal")
	box(sill_bed,Vector3((opening.x+opening.y)*.5,opening.w-.157,.068),
		Vector3(opening.y-opening.x+.163,.029,.280),"wall_bedding")
	for edge in [opening.x-.058,opening.y+.070]:
		box(sill_bed,Vector3(edge,(opening.w+opening.z)*.5,-.008),
			Vector3(.032,opening.z-opening.w,.081),"wall_bedding")
	var walk_edge := group(wing,Vector3(0,0,.322),0,"StoneVergeBelowServiceWall")
	lay_paving_border(walk_edge,-2.02,-.393,.142)
	var inset_edge := group(wing,Vector3(0,0,.096),0,"RecessedStoneVerge")
	lay_paving_border(inset_edge,-.393,.826,.142)
	var return_edge := group(wing,Vector3(1.008,0,-.143),PI*.5,"TurnOfStoneVerge")
	lay_paving_border(return_edge,0.0,3.48,.142)
	facade_box(wing,-2.02,-.393,-.052,2.723,.229,"front_ochre",.200)
	beam(wing,Vector3(-.495,2.169,.212),Vector3(-.377,2.316,.577),.101,.120,"service_fascia")
	for child in wing.find_children("*","MeshInstance3D",true,false):
		var node := child as MeshInstance3D
		var surface: String = node.get_meta("surface_key","")
		var is_eave := str(node.get_path()).contains("/ServiceAwning/")
		if surface not in ["oak","oldbeam"]:
			continue
		if is_eave:
			replace_surface(node,"service_fascia")
		elif wing.to_local(node.global_position).z < -.244:
			replace_surface(node,"service_shadow_wood")
	var canopy_ivy := group(wing,Vector3(.697,2.67,.035))
	canopy_ivy.rotation.z = .35
	canopy_ivy.scale = Vector3(.91,.94,.87)
	ivies(canopy_ivy,Vector3.ZERO,1.32,.49,48)
	grow_ivy_at_wing_foot(wing)

func lay_paving_border(parent: Node3D, start: float, end: float, depth: float) -> void:
	var count := maxi(2,roundi((end-start)/.42))
	var span := (end-start)/count
	for i in count:
		var center := start+(i+.5)*span
		slab(parent,Vector3(center,.010,0),span-.009,depth,.040,"paving_border",.055)

func terrace_steps(support: Node3D) -> void:
	super.terrace_steps(support)
	var stairs := terrace_step_range()
	var toe := group(support,Vector3(terrace_tread_span().x-.060,0,0),-PI*.5,"StairBasePavingCourse")
	lay_paving_border(toe,stairs.x,stairs.y,.140)

func replace_surface(part: MeshInstance3D, key: String) -> void:
	part.set_meta("surface_key",key)
	part.material_override = palette[key]

func service_corner_ivy(g: Node3D) -> void:
	var low := group(g,Vector3(.803,.029,.053),-.08,"SparseIvyBelowDoorTop")
	low.scale = Vector3(.47,.84,.82)
	ivies(low,Vector3.ZERO,2.06,.306,46)
	var canopy := group(g,Vector3(.821,1.67,.041),0,"CanopyIvyAtCorner")
	canopy.scale = Vector3(.64,.88,.86)
	ivies(canopy,Vector3.ZERO,3.29,.546,147)

func grow_ivy_at_wing_foot(wing: Node3D) -> void:
	var patch := group(wing,Vector3(.893,.021,-.051),-.26)
	patch.scale = Vector3(.87,.43,1.08)
	ivies(patch,Vector3.ZERO,.41,.38,22)

func paving_outline(left: float, right: float, back: float, front: float, seed: int, gap: float) -> PackedVector2Array:
	var outline := STONE_GEOMETRY.laid_outline(left,right,back,front,seed,gap,.012)
	for index in outline.size():
		var p := outline[index]
		p.x += .012*sin(4.88*p.y-3.0*p.x)+.006*cos(11.2*p.y+3.24*p.x)
		p.y += .012*sin(4.2*p.x+2.15*p.y)+.006*cos(9.8*p.x+5.03*p.y)
		outline[index] = p
	return outline

func service_opening() -> Vector4:
	return Vector4(-.303,.221,2.335,1.151)

func display_service_wares(g: Node3D, sill: float) -> void:
	var stack := group(g,Vector3(.011,sill+.008,.172),.095,"StackedServingBowls")
	bowl(stack,Vector3.ZERO,.156,.106)
	bowl(stack,Vector3(-.006,.090,-.012),.142,.093)
	bowl(stack,Vector3(-.018,.163,-.028),.136,.085)
	bowl(g,Vector3(-.147,sill+.007,.202),.095,.073)
	var cloth := group(g,Vector3(-.215,0,.191),-.025)
	linens(cloth,Vector2(.304,.338),.307,sill+.007,"cloth",true)
	var poster := group(g,Vector3(.467,1.594,.038))
	poster.scale = Vector3(.465,.86,1.0)
	citrus_print(poster,Vector3.ZERO)

func service_awning() -> Dictionary:
	var params := super.service_awning()
	params["origin"] = Vector3(-.464,2.625,.255)
	params["roll"] = -.194
	params["width"] = 1.320
	params["depth"] = .626
	params["brackets"] = [-.539,.490]
	return params

func kitchen_transom(g: Node3D, span: float, spring: float, rise: float) -> void:
	facade_box(g,-span,span,2.307,2.380,.135,"oldbeam",-.110,false)
	transom(g,span-.030,spring-.023,rise*.90)

func kitchen_louvers(g: Node3D, span: float) -> void:
	curved_shutter(g,Vector3(-span+.048,.17,.197),.510,2.18,-1,.70)
	curved_shutter(g,Vector3(span+.016,.17,.177),.604,2.193,1,-.24)

func shutter_free_edge_rise(side: float) -> float:
	return .333 if side < 0 else .237

func masonry_bedding(g: Node3D, span: float, spring: float, rise: float, foot: float, band: float, z: float) -> void:
	var root := group(g,Vector3(0,spring,0),0,"ArchMortarBed")
	root.scale.y = rise/span
	for section in 19:
		arch_front_piece(root,z-.027,.186,span+.003,span+band-.004,0,
			PI*section/19.0,PI*(section+1)/19.0,"wall_bedding")
	for side in [-1,1]:
		var x: float = side*(span+band*.5)
		box(g,Vector3(x,(foot+spring)*.5,z-.113),Vector3(band-.012,spring-foot+.008,.182),"wall_bedding")

func bread_loaf(g: Node3D, p: Vector3, index: int, shelf: int) -> void:
	var loaf := group(g,p,.38*sin(index*1.94+shelf),"ScoredBread")
	loaf.scale = Vector3(.87+.19*sin(index*.81+shelf),.93+.16*cos(index*2.61+shelf),.90+.10*sin(shelf+index))
	var r := .107
	var h := .144
	var profile := PackedVector2Array([
		Vector2(.002,0),Vector2(r*.68,0),Vector2(r*.85,h*.065),
		Vector2(r*.968,h*.22),Vector2(r,h*.39),Vector2(r*.96,h*.57),
		Vector2(r*.82,h*.75),Vector2(r*.61,h*.91),Vector2(r*.31,h),
		Vector2(.002,h*1.018),
	])
	lathe(loaf,Vector3.ZERO,profile,"bread",25,7)
	for i in 2:
		var x := -.046+.072*i
		folded_bread_score(loaf,x,h)

func folded_bread_score(g: Node3D, x: float, height: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a := Vector3(x-.019,height*.89,.057)
	var b := Vector3(x+.003,height*.938,.041)
	var c := Vector3(x+.019,height*.951,.015)
	var d := Vector3(x+.005,height*.953,.026)
	triangle(st,a,b,d)
	triangle(st,b,c,d)
	mesh_node(g,st.commit(),Vector3.ZERO,"meal")

func bakery_center() -> float:
	return 2.52

func kitchen_threshold_steps(g: Node3D) -> void:
	for grade in 2:
		for i in 3:
			slab(g,Vector3(-.487+i*.487,.084+grade*.086,.319-grade*.187),.483,.243,.128,"paver%d"%(6+i),.043)
	var toe := group(g,Vector3(0,0,.453),0,"KitchenStepBedding")
	lay_paving_border(toe,-.732,.732,.108)
	ramp(g,Vector3(0,0,.25),1.42,.78,.171)

func transom(g: Node3D, r: float, y: float, rise: float) -> void:
	var last := Vector3(r,y,.064)
	for j in 20:
		var a := PI*(j+1)/20.0
		var p := Vector3(r*cos(a),y+rise*sin(a),.064)
		beam(g,last,p,.064,.081,"oldbeam")
		last = p
	box(g,Vector3(0,y,.060),Vector3(r*2,.069,.101),"oldbeam")
	for fraction in [-.51,.015,.52]:
		var h := rise*sqrt(1-fraction*fraction)
		box(g,Vector3(fraction*r,y+h*.5,.063),Vector3(.034,h,.064),"oldbeam")

func kitchen_shallow_roof(g: Node3D) -> void:
	roof(g,Vector3(2.55,3.624,0),8.76,.94,.38)

func kitchen_tower(g: Node3D) -> void:
	var tower := group(g,Vector3(.84,0,-.219),-.07,"UpperTowerAndTurn")
	facade_box(tower,2.83,5.90,3.56,6.23,1.43,"tower_lower",-1.20,false)
	box(tower,Vector3(5.90,4.85,-1.91),Vector3(.075,2.61,1.58),"tower_lower")
	roof(tower,Vector3(4.41,6.245,-1.47),3.18,1.38,.20)
	window_entry(group(tower,Vector3(5.414,4.883,-1.164)),.322,.705,false,false)
	facade_box(tower,2.82,5.14,6.14,8.28,1.22,"tower_top",-1.65,false)
	var side := group(tower,Vector3(5.14,0,-2.22),PI*.5)
	facade_box(side,-.58,.52,6.14,8.28,.116,"tower_top",.021,false)
	window_entry(group(tower,Vector3(4.71,6.94,-1.61)),.373,.824,false,false)
	roof(tower,Vector3(3.99,8.29,-2.21),2.66,1.73,.28)

func bakery_shelf_heights() -> Array[float]:
	return [1.435,1.865,2.119]

func bakery_half_door(g: Node3D) -> void:
	var half := group(g,Vector3(0,0,.047),0,"PlankedHalfDoor")
	half.scale.y = 1.244
	super.bakery_half_door(half)

func menu_easel(parent: Node3D, p: Vector3) -> void:
	super.menu_easel(parent,p+Vector3(.032,0,.007))
	var paper := group(parent,p+Vector3(.032,.564,.136),-.18,"DrapedMenuSheet")
	paper.rotation.z = -.065
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 12:
		var a := .154*(i/12.0-.5)
		var b := .154*((i+1)/12.0-.5)
		var lo_a := Vector3(a,-.138+.008*cos(110*a),.000+.014*sin(83*a))
		var lo_b := Vector3(b,-.138+.008*cos(110*b),.000+.014*sin(83*b))
		var hi_a := Vector3(a,.128,-.053+.003*sin(70*a))
		var hi_b := Vector3(b,.128,-.053+.003*sin(70*b))
		quad(st,hi_a,hi_b,lo_b,lo_a)
		quad(st,lo_a,lo_b,hi_b,hi_a)
	mesh_node(paper,st.commit(),Vector3.ZERO,"paper")
	print_label(paper,Vector3(.001,.018,-.020),"CENA",.034,Color("#6f4835"))

func worktop_materials() -> Array[String]:
	return ["worktop_base","worktop_panel"]

func hang_kitchen_pans(g: Node3D) -> void:
	var rail := group(g,Vector3(.49,2.320,-1.112),0,"CopperPanRail")
	beam(rail,Vector3(-.404,0,0),Vector3(.589,0,0),.039,.041,"oldbeam")
	for x in [-.39,.56]:
		beam(rail,Vector3(x,.03,0),Vector3(x,.80,0),.021,.028,"iron")
	for item in [
		[Vector3(.258,1.804,-1.103),.141,-.03],
		[Vector3(.550,1.782,-1.138),.135,.18],
		[Vector3(.882,1.804,-1.190),.089,-.19],
	]:
		var p: Vector3 = item[0]
		var r: float = item[1]
		var pot_rack := group(g,p,item[2],"HungCopperSaucepan")
		beam(pot_rack,Vector3(0,r*.64,-.013),Vector3(.017,.482,-.013),.027,.027,"pan_rim")
		var bottom := cylinder(pot_rack,Vector3.ZERO,.041,r*.83,r,"pan_copper",26)
		bottom.rotation.x = PI/2
		var dent := cylinder(pot_rack,Vector3(0,0,.021),.008,r*.66,r*.69,"pan_copper",26)
		dent.rotation.x = PI/2
		tube(pot_rack,Vector3(0,0,.027),r*.91,.006,"pan_rim")
		tube(pot_rack,Vector3(.016,.483,-.006),.018,.004,"iron")

func terrace_arch_stops() -> Array[float]:
	return [-6.01,-4.91,-3.478,-1.102,.31]

func terrace_step_range() -> Vector2:
	return Vector2(-1.938,-.149)

func terrace_tread_span() -> Vector2:
	return Vector2(3.818,.241)

func tread_bedding_dimensions() -> Vector2:
	return Vector2(.139,.266)

func terrace_step_collider(support: Node3D) -> void:
	var stairs := terrace_step_range()
	ramp(support,Vector3(4.184,0,(stairs.x+stairs.y)*.5),stairs.y-stairs.x,.737,PORCH_Y,-PI*.5)

func terrace_roof(g: Node3D) -> void:
	terrace_covered_plane(g,Vector3(5.032,2.54,-2.54),1.291,.213,"ArcadeRoofFront")
	terrace_covered_plane(g,Vector3(7.31,2.45,-2.54),3.414,-.125,"ArcadeRoofReturn")

func terrace_covered_plane(g: Node3D, origin: Vector3, depth: float, pitch: float, title: String) -> void:
	var roof_run := group(g,origin,-PI*.5,title)
	roof_run.rotate_object_local(Vector3.BACK,.018)
	roof(roof_run,Vector3.ZERO,6.35,depth,pitch)
	var soffits := group(roof_run,Vector3.ZERO,0,"LappedSoffitBoards")
	soffits.rotation.x = pitch
	for board in 33:
		var x := -3.16+.191*(board+.5)
		var length := depth-.101-.024*sin(board*1.81)
		var plank := board_mesh(.188,.029,length,.0030)
		mesh_node(soffits,plank,Vector3(x,-.145+.005*sin(board*1.74),-.008),"soffit")

func terrace_under_rafters(x: float, z: float) -> float:
	var y := 2.50
	if x <= 5.643:
		y += .217*(x-5.643)
	else:
		y -= .126*(x-5.643)
	return y+.018*(z+2.54)

func terrace_roof_frame(g: Node3D) -> void:
	for i in 15:
		var z := -5.66+i*.429
		var a := Vector3(4.485,terrace_under_rafters(4.485,z),z)
		var b := Vector3(5.643,terrace_under_rafters(5.643,z),z)
		var c := Vector3(8.88,terrace_under_rafters(8.88,z),z)
		beam(g,a,b,.105,.106,"oldbeam")
		beam(g,b,c,.118,.102,"soffit")
	for z in [-5.61,-4.08,-2.17,.11]:
		var h := terrace_under_rafters(8.63,z)
		box(g,Vector3(8.63,(h+PORCH_Y)*.5,z),Vector3(.162,h-PORCH_Y,.182),"oldbeam",true)
		beam(g,Vector3(8.63,h-.37,z),Vector3(8.09,h-.034,z),.103,.096,"oldbeam")
	beam(g,Vector3(8.68,terrace_under_rafters(8.7,-5.63)-.045,-5.63),
		Vector3(8.68,terrace_under_rafters(8.7,.49)-.045,.49),.17,.174,"oldbeam")

func build_world_lights() -> void:
	build_atmosphere()
	env_map.ambient_light_color = Color("#888dbf")
	env_map.ambient_light_energy = .438
	directional.name = "LastSun"
	directional.light_color = Color("#ffd0a1")
	directional.light_energy = .62
	directional.light_specular = .015
	directional.rotation_degrees = DUSK_SUN_ANGLE
	directional.shadow_bias = .034
	directional.shadow_normal_bias = .58
	directional.shadow_blur = .93
	directional.directional_shadow_max_distance = 17.0
	build_kitchen_ambient()
	add_threshold_light()

func add_threshold_light() -> void:
	var kitchen := world.get_node("RecessedKitchenBlock") as Node3D
	var spill := SpotLight3D.new()
	spill.name = "KitchenAmberOnPaving"
	spill.position = Vector3(-.31, 1.24, -.72)
	spill.light_color = Color("#ff9e48")
	spill.light_energy = 4.02
	spill.light_specular = 0.0
	spill.spot_range = 4.30
	spill.spot_attenuation = .48
	spill.spot_angle = 43.0
	spill.spot_angle_attenuation = .32
	spill.shadow_enabled = true
	spill.shadow_bias = .033
	spill.shadow_normal_bias = .47
	kitchen.add_child(spill)
	spill.look_at(kitchen.to_global(Vector3(.24, .04, .51)))
	spill.light_projector = threshold_projector(spill)

func threshold_projector(spill: SpotLight3D) -> ImageTexture:
	# Two cutouts set the spill on the step and on the flagstones in kitchen coordinates.
	var pool := PackedVector3Array([
		Vector3(-.56,.18,-.36), Vector3(.44,.18,-.36),
		Vector3(1.14,.01,1.78), Vector3(-.35,.01,1.56),
	])
	var core := PackedVector3Array([
		Vector3(-.52,.18,-.36), Vector3(.38,.18,-.36),
		Vector3(.82,.01,1.29), Vector3(-.29,.01,1.04),
	])
	var inverse := spill.global_transform.affine_inverse()
	var cone_slope := tan(deg_to_rad(spill.spot_angle))
	const SIZE := 256
	var shapes: Array[PackedVector2Array] = []
	for points in [pool, core]:
		var polygon := PackedVector2Array()
		for point in points:
			var ray := inverse * kitchen_to_world(point)
			var uv := Vector2(ray.x,-ray.y)/(-2.0*ray.z*cone_slope)+Vector2(.5,.5)
			polygon.append(uv*SIZE)
		shapes.append(polygon)
	var mask := Image.create_empty(SIZE,SIZE,false,Image.FORMAT_RGBA8)
	mask.fill(Color(1,1,1,0))
	for y in SIZE:
		for x in SIZE:
			var point := Vector2(x+.5,y+.5)
			if Geometry2D.is_point_in_polygon(point,shapes[0]):
				var strength := 1.0 if Geometry2D.is_point_in_polygon(point,shapes[1]) else .48
				mask.set_pixel(x,y,Color(1,1,1,strength))
	return ImageTexture.create_from_image(mask)

func kitchen_pendant_offset() -> Vector3:
	return Vector3(-.26,0.0,.71)

func set_kitchen_interior(parent: Node3D) -> void:
	super.set_kitchen_interior(parent)
	var room := parent.get_node("KitchenWorkingRoom") as Node3D
	var lamp_center := Vector3(.85,2.27,-1.98)
	beam(room,lamp_center+Vector3.UP*.03,Vector3(.85,3.18,-1.98),.011,.011,"iron")
	cylinder(room,lamp_center,.115,.052,.164,"oldbeam",16)
	var panel := cylinder(room,lamp_center-Vector3.UP*.056,.014,.145,.145,"bulb",16)
	panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var work_light := SpotLight3D.new()
	work_light.name = "KitchenWorkLamp"
	work_light.position = lamp_center-Vector3.UP*.085
	work_light.light_color = Color("#ffb178")
	work_light.light_energy = 1.60
	work_light.light_specular = .025
	work_light.spot_range = 2.52
	work_light.spot_angle = 44.0
	work_light.spot_angle_attenuation = 1.10
	work_light.shadow_enabled = true
	work_light.shadow_bias = .034
	work_light.shadow_normal_bias = .54
	room.add_child(work_light)
	work_light.look_at(room.to_global(Vector3(.42,1.02,-1.80)))

func lamp_light(owner: Node3D, p: Vector3, color: Color, energy: float, radius: float, shadow: bool, title: String) -> OmniLight3D:
	if title not in ["KitchenLamp","Table_LocalFill"] and not title.begins_with("ReferencePorchLight"):
		return null
	var lamp := super.lamp_light(owner,p,color,energy,radius,shadow,title)
	lamp.light_specular = .025
	lamp.shadow_bias = .036
	lamp.shadow_normal_bias = .56
	match title:
		"KitchenLamp":
			# The origin sits at the lower opening of the existing copper pendant.
			lamp.position = p+Vector3(.04,.051,-.04)
			lamp.light_color = Color("#ff9a48")
			lamp.light_energy = 4.78
			lamp.light_cull_mask = 1 << (KITCHEN_LIGHT_LAYER - 1)
			lamp.omni_range = 5.60
			lamp.omni_attenuation = 1.38
		"Table_LocalFill":
			lamp.position = Vector3(-.043,.960,-.112)
			lamp.light_color = Color("#ffb076")
			lamp.light_energy = .31
			lamp.omni_range = 1.32
			lamp.shadow_enabled = true
	return lamp

func build_kitchen_ambient() -> void:
	var room := world.get_node("RecessedKitchenBlock/KitchenWorkingRoom")
	for child in room.find_children("*","MeshInstance3D",true,false):
		(child as MeshInstance3D).set_layer_mask_value(KITCHEN_LIGHT_LAYER,true)
	# One room-wide approximation of diffuse bounce from the warm interior surfaces.
	var kitchen_ambient := ReflectionProbe.new()
	kitchen_ambient.name = "KitchenDiffuseBounce"
	kitchen_ambient.position = kitchen_to_world(Vector3(.0,1.625,-1.508))
	kitchen_ambient.rotation.y = KITCHEN_YAW
	kitchen_ambient.size = Vector3(3.34,3.31,3.066)
	kitchen_ambient.blend_distance = 0.0
	kitchen_ambient.interior = true
	kitchen_ambient.intensity = 0.0
	kitchen_ambient.cull_mask = 0
	kitchen_ambient.reflection_mask = 1 << (KITCHEN_LIGHT_LAYER-1)
	kitchen_ambient.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	kitchen_ambient.ambient_color = Color("#b98c61")
	kitchen_ambient.ambient_color_energy = .23
	add_child(kitchen_ambient)

func terrace_pendants(g: Node3D) -> void:
	var lights := [
		[Vector3(5.57,1.762,-4.25),.73],
		[Vector3(6.42,1.54,-3.44),.55],
		[Vector3(6.11,2.105,-1.97),1.04],
	]
	for lamp_index in lights.size():
		var lamp: Array = lights[lamp_index]
		var p: Vector3 = lamp[0]
		var size: float = lamp[1]
		var hanger := p.y+.245*size
		var beam_top := terrace_under_rafters(p.x,p.z)
		beam(g,Vector3(p.x,hanger,p.z),Vector3(p.x,beam_top,p.z),.013,.016,"iron")
		tube(g,Vector3(p.x,hanger+.024,p.z),.016,.003,"iron")
		lantern(g,p,size)
		# Sample the opening just beneath the lower metal rim of the shade.
		lamp_light(g,p-Vector3.UP*(.184*size),Color("#ffae72"),.19+.89*size,3.40,true,
			"ReferencePorchLight%d"%lamp_index)

func lantern(owner: Node3D, p: Vector3, scale_size := 1.0) -> void:
	var g := group(owner,p,-.075,"GlazedPaperLantern")
	g.scale = Vector3.ONE*scale_size
	var panes := SurfaceTool.new()
	panes.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 4:
		var a := i*PI*.5
		var tl := Vector3(-.102,.156,.102).rotated(Vector3.UP,a)
		var tr := Vector3(.102,.156,.102).rotated(Vector3.UP,a)
		var bl := Vector3(-.102,-.156,.102).rotated(Vector3.UP,a)
		var br := Vector3(.102,-.156,.102).rotated(Vector3.UP,a)
		triangle(panes,tl,tr,br,Vector2.ZERO,Vector2.RIGHT,Vector2.ONE)
		triangle(panes,tl,br,bl,Vector2.ZERO,Vector2.ONE,Vector2.DOWN)
	mesh_node(g,panes.commit(),Vector3.ZERO,"lantern_liner").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for y in [-.168,.170]:
		mesh_node(g,board_mesh(.242,.027,.245,.004),Vector3(0,y,0),"iron")
	for x in [-.110,.110]:
		for z in [-.110,.110]:
			box(g,Vector3(x,.001,z),Vector3(.014,.348,.014),"iron")
	cylinder(g,Vector3(0,.208,0),.058,.047,.162,"iron",4).rotation.y = PI*.25
	tube(g,Vector3(0,.245,0),.036,.006,"iron")

func dress_terrace_tables(deck: Node3D) -> void:
	var main := group(deck,Vector3(6.00,PORCH_Y,-2.87),0,"NearestDinnerTable")
	main.scale.y = .858
	set_table(main,Vector3.ZERO,.085,true)
	var middle := group(deck,Vector3(5.84,PORCH_Y,-4.57),0,"SecondDinnerTable")
	middle.scale.y = .942
	set_table(middle,Vector3.ZERO,-.21)
	var back := group(deck,Vector3(7.37,PORCH_Y,-3.59))
	back.scale.y = .91
	set_table(back,Vector3.ZERO,.12)
	var near := group(deck,Vector3(6.42,PORCH_Y,-.23),.08,"EntrySideTable")
	near.scale.y = .91
	set_table(near,Vector3.ZERO,-.16)

func hill_pixel_height(u: float, band: int) -> float:
	var ys: Array = HILL_ROWS[band]
	for i in range(HILL_COLS.size()-1):
		var a: float = HILL_COLS[i]
		var b: float = HILL_COLS[i+1]
		if u <= b:
			var t := clampf((u-a)/(b-a),0.0,1.0)
			return lerpf(ys[i],ys[i+1],smoothstep(0.0,1.0,t))
	return ys.back()

func hill_crest(angle: float, band: int) -> Vector3:
	var ranges := [23.0,36.0,55.0,86.0]
	var radius: float = ranges[band] + sin(angle*4.8+band*1.72)*1.13 + cos(angle*13.7+band)*.49
	var yaw := angle-.545
	var rough := sin(angle*26.1+band)*.17+sin(angle*58.4-2.1*band)*.13+cos(angle*107.0+band)*.067
	var ordinary := -1.1+band*2.3 + (.82+band*.37)*sin(angle*3.4+band*.89)
	var screen_height := 836.0 + 835.0*tan(clampf(yaw,-1.04,1.04))
	var hang := 1.62 + radius*cos(yaw)*(470.5-hill_pixel_height(screen_height,band))/835.0
	var match := smoothstep(.59,.714,angle)*(1.0-smoothstep(1.38,1.63,angle))
	var height := lerpf(ordinary,hang,match)+rough
	return Vector3(sin(angle)*radius,height,-cos(angle)*radius)

func horizon() -> void:
	var land := group(world,Vector3.ZERO,0,"LayeredForest")
	landscape_rng.seed = 618104
	var colors := ["#192d3f","#203649","#26394f","#293951"]
	for band in 4:
		var c := Color(colors[band])
		var key := "dusk_hill%d"%band
		palette[key] = standard(c,1.0,0.0,true)
		palette[key].vertex_color_use_as_albedo = true
		var bank := SurfaceTool.new()
		bank.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 320:
			var theta := -PI+TAU*i/320.0
			var next := -PI+TAU*(i+1)/320.0
			var a := hill_crest(theta,band)
			var b := hill_crest(next,band)
			var inner_a := a*Vector3(.64,0,.64)+Vector3.DOWN*20
			var inner_b := b*Vector3(.64,0,.64)+Vector3.DOWN*20
			var dye := .96+.039*sin(theta*12.6+band)+.023*cos(theta*41.0)
			bank.set_color(Color(dye,dye,dye))
			quad(bank,a,b,inner_b,inner_a)
			quad(bank,b,a,inner_a,inner_b)
		mesh_node(land,bank.commit(),Vector3.ZERO,key).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for tone in 4:
			var key_tree := "dusk_forest%d_%d"%[band,tone]
			palette[key_tree] = standard(c.darkened(.029+.044*tone).lerp(Color("#243641"),.043*tone),1,0,true)
			palette[key_tree].vertex_color_use_as_albedo = true
			var forest := SurfaceTool.new()
			forest.begin(Mesh.PRIMITIVE_TRIANGLES)
			var count := 270 if band < 2 else 340
			for tree in count:
				var az := lerpf(.55,1.60,(tree+landscape_rng.randf())/float(count))
				if tree%7==0:
					az = -PI + TAU*landscape_rng.randf()
				var edge := hill_crest(az,band)
				var d := landscape_rng.randf_range(0.0,3.95+.65*band)
				var towards := Vector3(-sin(az),0,cos(az))
				var slope := (edge.y+20.0)/(Vector2(edge.x,edge.z).length()*.36)
				var p := edge+towards*d-Vector3.UP*(.11+slope*d)
				var h := landscape_rng.randf_range(.33,1.41)*(1.0+.114*band)
				if d<.48:
					h *= .67
				forest_tree(forest,p,h,az)
			mesh_node(land,forest.commit(),Vector3.ZERO,key_tree).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func forest_tree(st: SurfaceTool, center: Vector3, h: float, a: float) -> void:
	var offset := landscape_rng.randf()*TAU
	for crown in 4:
		var y := h*(.09+crown*.153)
		var spread := h*(.267-crown*.044)*landscape_rng.randf_range(.76,1.17)
		var point := center+Vector3(h*.085*sin(a*11.0),y+h*.45,h*.065*cos(a*7.0))
		var count := 9
		var ring := PackedVector3Array()
		for i in count:
			var theta := offset+TAU*i/float(count)+crown*.268
			var reach := spread * landscape_rng.randf_range(.57,1.20)
			ring.append(center+Vector3(reach*cos(theta),y+landscape_rng.randf_range(-.081,.068)*h,reach*sin(theta)))
		for i in count:
			var theta := offset+TAU*i/float(count)
			var dye := .942+.074*cos(theta+.71)+landscape_rng.randf_range(-.028,.02)
			st.set_color(Color(dye,dye,dye))
			triangle(st,ring[i],point,ring[(i+1)%count])

func distant_tower() -> void:
	var u := 1521.0
	var direction := .545+atan((u-836.0)/835.0)
	var p := hill_crest(direction,3)
	var g := group(world,p+Vector3.UP*.01,.11,"RidgeLookout")
	palette["lookout_mute"] = standard(Color("#2b304b"),1,0,true)
	palette["lookout_eave"] = standard(Color("#2d304a"),1,0,true)
	palette["lookout_window_light"] = standard(Color("#f9b766"),.91,.71)
	box(g,Vector3(-.49,.168,.0),Vector3(3.52,.682,1.86),"lookout_mute")
	box(g,Vector3(.24,1.035,.0),Vector3(.91,1.51,.89),"lookout_mute")
	for x in [-.01,.29,.49]:
		box(g,Vector3(x,1.302,.449),Vector3(.089,.252,.017),"lookout_window_light")
	cylinder(g,Vector3(.24,1.894,0),.35,.061,.650,"lookout_eave",8)
	beam(g,Vector3(.24,2.019,0),Vector3(.24,2.55,0),.066,.066,"lookout_eave")

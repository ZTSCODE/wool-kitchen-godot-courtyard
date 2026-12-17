extends "res://layout_terrace.gd"

func leaf_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var contour_points := PackedVector3Array([
		Vector3(0,-0.56,-0.017),Vector3(-0.127,-0.31,0.006),Vector3(-0.33,-0.15,-0.046),
		Vector3(-0.414,0.022,-0.052),Vector3(-0.35,0.30,-0.019),Vector3(-0.20,0.39,0.012),
		Vector3(0,0.285,0.035),Vector3(0.22,0.39,-0.019),Vector3(0.373,0.265,-0.053),
		Vector3(0.394,0.071,-0.078),Vector3(0.23,-0.234,-0.016),Vector3(0.10,-0.391,0)])
	var ridge := Vector3(0,0.035,0.155)
	for i in contour_points.size():
		var j := (i+1)%contour_points.size()
		triangle(st,ridge,contour_points[i],contour_points[j])
		triangle(st,ridge,contour_points[j],contour_points[i])
	return st.commit()

func stone_edge_accents() -> void:
	var g := group(world,Vector3.ZERO,0,"WornSlateHighlights")
	var skill_rng := RandomNumberGenerator.new()
	skill_rng.seed = 91804
	for i in 180:
		var z := skill_rng.randf_range(-6.04,-0.46)
		var x := skill_rng.randf_range(0.18,4.31)
		if x < 0.95 and z < -3.2:
			continue
		var key := "paver%d"%skill_rng.randi_range(2,6)
		var at := Vector3(x,0.015,z)
		var n := box(g,at,Vector3(skill_rng.randf_range(0.022,0.125),0.004,skill_rng.randf_range(0.009,0.024)),key)
		n.rotation.y = skill_rng.randf_range(-0.54,0.54)
	for i in 32:
		var p := Vector3(skill_rng.randf_range(0.48,1.07),0.027,skill_rng.randf_range(-4.66,-2.77))
		var n := mesh_node(g,leaf_mesh(),p,"leaf%d"%skill_rng.randi_range(1,4))
		var s := skill_rng.randf_range(0.035,0.074)
		n.scale = Vector3(s,s*0.42,s)
		n.rotation = Vector3(-1.56,skill_rng.randf_range(-PI,PI),0)
	for p in [Vector3(0.66,-0.009,-3.51),Vector3(0.71,-0.012,-4.35),Vector3(4.28,0.018,-3.98)]:
		short_herbs(g,p)

func short_herbs(g: Node3D,p: Vector3) -> void:
	var leaf := leaf_mesh()
	for i in 12:
		var a := rng.randf()*TAU
		var offset := rng.randf_range(0.018,0.113)
		var origin := p+Vector3(cos(a)*offset,rng.randf_range(0.04,0.19),sin(a)*offset)
		if i%3==0:
			beam(g,p,origin,0.005,0.005,"leaf0")
		var part := mesh_node(g,leaf,origin,"leaf%d"%rng.randi_range(1,4))
		part.scale = Vector3.ONE*rng.randf_range(0.049,0.107)
		part.rotation = Vector3(rng.randf_range(-0.63,0.66),a,-0.19+rng.randf_range(-0.79,0.76))

func distant_tower() -> void:
	var a := -0.515
	var p := contour(a,3,63.0)+Vector3(3,0,-3.9)
	var far := group(world,p+Vector3(0,-0.195,0),0,"RidgeLanternTower")
	palette["lookout"] = standard(Color("#45425c"),1,0,true)
	palette["lookoutdark"] = standard(Color("#37374e"),1,0,true)
	box(far,Vector3(0,0.23,0),Vector3(2.77,0.77,1.52),"lookout")
	box(far,Vector3(0.44,0.86,0),Vector3(1.10,1.53,0.89),"lookout")
	for x in [0.17,0.47,0.76]:
		box(far,Vector3(x,1.08,0.455),Vector3(0.107,0.267,0.025),"pane1")
	cylinder(far,Vector3(0.45,1.686,0),0.395,0.073,0.70,"lookoutdark",8)
	beam(far,Vector3(0.45,1.75,0),Vector3(0.45,2.103,0),0.061,0.060,"lookoutdark")

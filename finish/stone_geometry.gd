extends RefCounted

static func laid_outline(left: float, right: float, rear: float, front: float, seed: int, gap: float, relief: float) -> PackedVector2Array:
	# Inset the bed before extracting the corners. Edge noise then fades out at both ends.
	var margin := gap*.5
	var corners := PackedVector2Array([
		Vector2(left+margin,rear+margin),Vector2(right-margin,rear+margin),
		Vector2(right-margin,front-margin),Vector2(left+margin,front-margin),
	])
	var curve := PackedVector2Array()
	var random := RandomNumberGenerator.new()
	random.seed = seed
	for side in 4:
		var a := corners[side]
		var b := corners[(side + 1) % 4]
		var n := (b - a).normalized().orthogonal() * -1.0
		var run := a.distance_to(b)
		var cut_a := minf(.13,random.randf_range(.012,.031)/run)
		var cut_b := minf(.13,random.randf_range(.012,.030)/run)
		var parts := maxi(3,roundi(run/.12))
		for part in range(parts+1):
			var u := part/float(parts)
			var p := a.lerp(b,lerpf(cut_a,1.0-cut_b,u))
			var blend := smoothstep(0.0,.25,u)*smoothstep(0.0,.25,1.0-u)
			if side % 2 == 0:
				p.y += blend*relief*(.59*sin(13.0*p.x+4.8*a.y)+.33*sin(33.1*p.x-3.7*a.y))
			else:
				p.x += blend*relief*(.64*sin(18.3*p.y+5.3*a.x)+.35*sin(39.1*p.y-4.2*a.x))
			var nick := random.randf_range(.004,.019) if random.randf()<.14 else random.randf_range(-.001,.0024)
			curve.append(p+n*blend*nick)
	return curve

static func stone(outline: PackedVector2Array, variant: int, lip: float, depth: float, fall := Vector2.ZERO, dust_width := 0.027) -> ArrayMesh:
	var minimum := outline[0]
	var maximum := outline[0]
	var center := Vector2.ZERO
	for p in outline:
		minimum = minimum.min(p)
		maximum = maximum.max(p)
		center += p
	center /= float(outline.size())
	var size := maximum-minimum
	var minor := minf(size.x, size.y)
	var inset := clampf(2.0 * dust_width / minor, 0.04, 0.31)
	var edge := clampf(1.5 * lip / minor, 0.003, 0.075)
	var mid := PackedVector2Array()
	for p in outline:
		mid.append(p.lerp(center, inset))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in outline.size():
		var j := (i+1) % outline.size()
		var a := outline[i]
		var b := outline[j]
		var ra := a.lerp(center, edge)
		var rb := b.lerp(center, edge)
		var pa := Vector3(a.x, fall.dot(a-center) - lip, a.y)
		var pb := Vector3(b.x, fall.dot(b-center) - lip, b.y)
		var ua := Vector3(ra.x, fall.dot(ra-center), ra.y)
		var ub := Vector3(rb.x, fall.dot(rb-center), rb.y)
		var ma := Vector3(mid[i].x, fall.dot(mid[i]-center), mid[i].y)
		var mb := Vector3(mid[j].x, fall.dot(mid[j]-center), mid[j].y)
		plate_quad(st, ua, pa, pb, ub, minimum, size, variant, Vector4(.06,0,0,.06))
		stone_edge_side(st,pa,pa-Vector3.UP*depth,pb-Vector3.UP*depth,pb,minimum,size,variant)
		plate_quad(st, ma, ua, ub, mb, minimum, size, variant, Vector4(1,.06,.06,1))
	var indices := Geometry2D.triangulate_polygon(mid)
	if indices.is_empty():
		push_error("A fitted stone has a non-simple face: "+str(outline))
	for i in range(0, indices.size(), 3):
		var a := mid[indices[i]]
		var b := mid[indices[i+1]]
		var c := mid[indices[i+2]]
		if (b-a).cross(c-a) < 0:
			var swap := b
			b = c
			c = swap
		plate_triangle(st,
			Vector3(a.x,fall.dot(a-center),a.y),
			Vector3(b.x,fall.dot(b-center),b.y),
			Vector3(c.x,fall.dot(c-center),c.y),
			minimum,size,variant,Vector3.ONE)
	return st.commit()

static func stone_edge_side(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, low: Vector2, span: Vector2, variant: int) -> void:
	var along_x := absf(d.x-a.x)>=absf(d.z-a.z)
	var u0 := (a.x-low.x)/span.x if along_x else (a.z-low.y)/span.y
	var u1 := (d.x-low.x)/span.x if along_x else (d.z-low.y)/span.y
	var base_v := .12+.23*float(along_x)
	var v := minf(.97,base_v+absf(a.y-b.y)/.44)
	var normal := (c-a).cross(b-a).normalized()
	var start := Vector2(variant%2,floori(variant/2.0))*.5+Vector2(.016,.016)
	for corner in [[a,u0,base_v],[b,u0,v],[c,u1,v],[a,u0,base_v],[c,u1,v],[d,u1,base_v]]:
		st.set_normal(normal)
		st.set_uv(start+Vector2(corner[1],corner[2])*.468)
		st.set_uv2(Vector2(.52,0))
		st.add_vertex(corner[0])

static func plate_quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, low: Vector2, span: Vector2, variant: int, edge: Vector4) -> void:
	plate_triangle(st,a,b,c,low,span,variant,Vector3(edge.x,edge.y,edge.z))
	plate_triangle(st,a,c,d,low,span,variant,Vector3(edge.x,edge.z,edge.w))

static func plate_triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, low: Vector2, span: Vector2, variant: int, edge: Vector3) -> void:
	var normal := (c-a).cross(b-a).normalized()
	var atlas_origin := Vector2(variant % 2, floori(variant / 2.0))*0.5
	for i in 3:
		var p: Vector3 = [a,b,c][i]
		var uv := (Vector2(p.x,p.z)-low)/span
		if variant % 2 == 1:
			uv = Vector2.ONE-uv
		st.set_normal(normal)
		st.set_uv(atlas_origin+Vector2(.016,.016)+uv*.468)
		st.set_uv2(Vector2(edge[i],0))
		st.add_vertex(p)

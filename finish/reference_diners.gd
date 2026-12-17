extends "res://finish/reference_stage.gd"

const TABLE_CLOTH := preload("res://finish/attire.gdshader")

func set_palette() -> void:
	super.set_palette()
	paint("table_linen",TABLE_CLOTH,Color("#d4bba4"),{
		"crease_color":Color("#b59a83"),"light_flatten":.58,
	},.99)

func table_seats(t: Node3D, prime: bool) -> void:
	match String(t.get_parent().name):
		"NearestDinnerTable":
			chair(t,Vector3(-.76,0,-.23),1.22,"blue")
			chair(t,Vector3(.43,0,-.648),-1.11,"blue")
			chair(t,Vector3(.976,0,.272),-1.71,"oak")
			chair(t,Vector3(.09,0,.61),2.58,"blue")
		"EntrySideTable":
			chair(t,Vector3(-.69,0,.02),1.48,"blue")
			chair(t,Vector3(.71,0,.09),-1.52,"oak")
		"SecondDinnerTable":
			chair(t,Vector3(-.598,0,.284),1.40,"blue")
			chair(t,Vector3(.435,0,-.720),-.44,"oak")
			chair(t,Vector3(.793,0,.187),-PI*.5,"oak")
			chair(t,Vector3(-.125,0,.758),PI,"blue")
		_:
			super.table_seats(t,prime)

func linens(owner: Node3D, size: Vector2, drop: float, y: float, key := "linen", stripes := false) -> void:
	if key != "linen" or stripes:
		super.linens(owner,size,drop,y,key,stripes)
		return
	var w := size.x*.50
	var d := size.y*.50
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var corners := PackedVector3Array([
		Vector3(-w,0,-d),Vector3(w,0,-d),Vector3(w,0,d),Vector3(-w,0,d),
	])
	var top := PackedVector3Array([
		Vector3(-w+.025,.004,-d+.021),Vector3(w-.025,.005,-d+.021),
		Vector3(w-.025,.002,d-.021),Vector3(-w+.025,.007,d-.021),
	])
	triangle(st,top[0],top[1],top[2],Vector2.ZERO,Vector2.RIGHT,Vector2.ONE)
	triangle(st,top[0],top[2],top[3],Vector2.ZERO,Vector2.ONE,Vector2.DOWN)
	for edge in 4:
		var next := (edge+1)%4
		for i in 26:
			for j in 8:
				var a := Vector2(i/26.0,j/8.0)
				var b := Vector2((i+1)/26.0,a.y)
				var c := Vector2(b.x,(j+1)/8.0)
				var f := Vector2(a.x,c.y)
				var p := fold_of_linen(top[edge],top[next],corners[edge],corners[next],drop,a,edge)
				var q := fold_of_linen(top[edge],top[next],corners[edge],corners[next],drop,b,edge)
				var r := fold_of_linen(top[edge],top[next],corners[edge],corners[next],drop,c,edge)
				var s := fold_of_linen(top[edge],top[next],corners[edge],corners[next],drop,f,edge)
				triangle(st,q,p,s,b,a,f)
				triangle(st,q,s,r,b,f,c)
				triangle(st,p,q,r,a,b,c)
				triangle(st,p,r,s,a,c,f)
	mesh_node(owner,st.commit(),Vector3.UP*y,"table_linen","FoldedDiningLinen")

func fold_of_linen(a: Vector3, b: Vector3, outer_a: Vector3, outer_b: Vector3, drop: float, uv: Vector2, edge: int) -> Vector3:
	var x := uv.x
	var v := uv.y
	var contact := a.lerp(b,x)
	var lip := outer_a.lerp(outer_b,x)
	var w := lip.normalized()
	var rounded := contact.lerp(lip,smoothstep(0,.24,v))
	var sway := .017*sin(17.6*x+edge*.871)+.006*sin(43.0*x+edge)
	var corners := pow(absf(x*2-1.0),6.0)
	var corner_weight := [.84,.93,1.28,1.09]
	var additional: float = corner_weight[edge]
	rounded -= w*(.004+.004*cos(x*7.9))*(v*v)
	rounded += w*sway*v*pow(sin(PI*x),.33)
	rounded.y -= (drop*(.80+.046*cos(27*x+edge))+corners*.083*additional+sway*.55)*v
	return rounded

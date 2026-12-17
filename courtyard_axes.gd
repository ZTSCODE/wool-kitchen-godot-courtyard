extends RefCounted

# Rotate only the foreground wing around the courtyard-facing end.
# The old and revised wing place the end of the chamfer at the same world point.
const WING_YAW := 0.43
const WING_ORIGIN := Vector3(-0.2119167566,0,-2.8640448805)

static func wing_point(local: Vector3) -> Vector3:
	return WING_ORIGIN + local.rotated(Vector3.UP,WING_YAW)

class_name WeatheredBlock
extends RefCounted
## A stone block that is not a plain box (art pass 5B): rounded, chipped edges and a little
## surface unevenness, built in code (no assets). The mesh never sticks out of the box it
## replaces (the collision keeps matching: edges are cut in, never out), and the faces keep their
## outline so climbable walls still read as walls. `detail` = subdivisions per metre
## (QualityPreset.block_detail; Low is a chamfered box).

const MAX_SEGMENTS := 14


static func build(size: Vector3, rng_seed: int, detail: float, material: Material = null) -> ArrayMesh:
	var h := size * 0.5
	var r := minf(0.22, minf(minf(size.x, size.y), size.z) * 0.3)
	var noise := FastNoiseLite.new()
	noise.seed = rng_seed
	noise.frequency = 0.9
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Six faces: (axis of the normal, sign) and the two axes the face spans.
	for axis in 3:
		var a := (axis + 1) % 3
		var b := (axis + 2) % 3
		for sgn in [-1.0, 1.0]:
			var na := _segments(size[a], detail)
			var nb := _segments(size[b], detail)
			for i in na:
				for j in nb:
					var quad := []
					for corner in [[0, 0], [1, 0], [1, 1], [0, 1]]:
						var p := Vector3.ZERO
						p[axis] = h[axis] * sgn
						p[a] = lerpf(-h[a], h[a], float(i + corner[0]) / na)
						p[b] = lerpf(-h[b], h[b], float(j + corner[1]) / nb)
						quad.append(_shape(p, h, r, noise))
					# Winding so that the face looks outward whatever the sign/axis.
					var flip: bool = sgn > 0.0  # Godot front faces are clockwise; (a, b, axis) is a cyclic triple.
					var order: Array = [0, 1, 2, 0, 2, 3] if not flip else [0, 2, 1, 0, 3, 2]
					for k in order:
						st.add_vertex(quad[k])
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	if material:
		mesh.surface_set_material(0, material)
	return mesh


static func _segments(length: float, detail: float) -> int:
	return clampi(int(ceil(length * 0.6 * detail)), 2, MAX_SEGMENTS)


## Round the edges (cut inward) and add small unevenness — always inside the original box.
static func _shape(p: Vector3, h: Vector3, r: float, noise: FastNoiseLite) -> Vector3:
	var inner := p.clamp(-(h - Vector3.ONE * r), h - Vector3.ONE * r)
	var d := p - inner
	var out := p
	if d.length() > 0.0001:
		out = inner + d.normalized() * r
	# Unevenness only where there is an edge region (flat faces stay flat so wall tops and steps stay level).
	var edge := clampf(d.length() / maxf(r, 0.001), 0.0, 1.0)
	var chip := (0.5 + 0.5 * noise.get_noise_3dv(p * 1.7)) * 0.07 * edge
	return out - d.normalized() * chip if d.length() > 0.0001 else out

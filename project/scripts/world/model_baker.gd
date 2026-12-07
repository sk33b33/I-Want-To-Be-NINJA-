class_name ModelBaker
extends RefCounted
## Merges every MeshInstance3D of an imported model scene (with its node transforms) into one
## single-surface mesh, so it can be instanced with a MultiMesh. Materials are dropped: the
## caller assigns the game's own. Returns null if the scene has no geometry.


static func merge(scene: PackedScene) -> ArrayMesh:
	var root := scene.instantiate() as Node3D
	if root == null:
		return null
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var any := false
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var xf := Transform3D.IDENTITY
		var cur: Node = mi
		while cur != null and cur != root:
			xf = (cur as Node3D).transform * xf
			cur = cur.get_parent()
		for s in mi.mesh.get_surface_count():
			st.append_from(mi.mesh, s, xf)
			any = true
	root.free()
	return st.commit() if any else null

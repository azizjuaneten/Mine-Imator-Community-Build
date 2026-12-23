/// editable_cube_default_mesh()
/// Returns vertex positions and polygon faces for an editable cube.

function editable_cube_default_mesh()
{
	var vertices = [
		point3D(-8, -8, -8), point3D(8, -8, -8),
		point3D(8, 8, -8), point3D(-8, 8, -8),
		point3D(-8, -8, 8), point3D(8, -8, 8),
		point3D(8, 8, 8), point3D(-8, 8, 8)
	]
	var faces = [[4, 5, 6, 7], [3, 2, 1, 0], [1, 2, 6, 5], [0, 4, 7, 3], [3, 7, 6, 2], [0, 1, 5, 4]]
	return [vertices, faces]
}

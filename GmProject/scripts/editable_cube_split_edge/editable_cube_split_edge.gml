/// editable_cube_split_edge(temp, vertex_a, vertex_b)
/// Adds a midpoint and inserts it into every face sharing the edge.

function editable_cube_split_edge(temp, vertex_a, vertex_b)
{
	if (vertex_a = vertex_b || vertex_a < 0 || vertex_b < 0 || vertex_a >= array_length(temp.shape_mesh_vertices) || vertex_b >= array_length(temp.shape_mesh_vertices))
		return false
	var new_index = array_length(temp.shape_mesh_vertices)
	array_add(temp.shape_mesh_vertices, point3D_mul(point3D_add(temp.shape_mesh_vertices[vertex_a], temp.shape_mesh_vertices[vertex_b]), 0.5))
	var found = false
	var new_faces = []
	for (var f = 0; f < array_length(temp.shape_mesh_faces); f++)
	{
		var face = temp.shape_mesh_faces[f]
		var rebuilt = []
		for (var i = 0; i < array_length(face); i++)
		{
			var current = face[i]
			var next = face[(i + 1) mod array_length(face)]
			array_add(rebuilt, current)
			if ((current = vertex_a && next = vertex_b) || (current = vertex_b && next = vertex_a))
			{
				array_add(rebuilt, new_index)
				found = true
			}
		}
		array_add(new_faces, rebuilt)
	}
	if (!found)
	{
		var trimmed_vertices = []
		for (var vi = 0; vi < new_index; vi++)
			array_add(trimmed_vertices, temp.shape_mesh_vertices[vi])
		temp.shape_mesh_vertices = trimmed_vertices
		return false
	}
	temp.shape_mesh_faces = new_faces
	with (temp)
		temp_update_shape()
	return true
}

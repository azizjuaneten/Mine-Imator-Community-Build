/// editable_cube_mesh_state(vertices, faces)
/// Makes a stable, deep copy of an editable mesh for undo and redo.

function editable_cube_mesh_state(vertices, faces)
{
	var vertices_copy = []
	var faces_copy = []
	for (var vertex_i = 0; vertex_i < array_length(vertices); vertex_i++)
		array_add(vertices_copy, vertices[vertex_i])
	for (var face_i = 0; face_i < array_length(faces); face_i++)
		array_add(faces_copy, array_copy_1d(faces[face_i]))
	return [vertices_copy, faces_copy]
}

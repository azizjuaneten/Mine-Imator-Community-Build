/// temp_update_editable_mesh()
/// @desc Updates the editable mesh vertex buffer from stored vertex data

function temp_update_editable_mesh()
{
	if (editable_mesh_vbuffer)
		vbuffer_destroy(editable_mesh_vbuffer)
	
	// If no custom vertices, create a default cube
	if (!is_array(editable_mesh_vertices) || array_length(editable_mesh_vertices) == 0)
	{
		editable_mesh_vertices = editable_mesh_create_default_cube()
	}
	
	editable_mesh_vbuffer = vbuffer_create_editable_mesh(editable_mesh_vertices, editable_mesh_tex, editable_mesh_tex_material, editable_mesh_tex_normal)
}
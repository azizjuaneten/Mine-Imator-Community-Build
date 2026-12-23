/// action_tl_shape_vertex_pos(value, add)
/// Edits one local coordinate of the selected mesh vertex.

function action_tl_shape_vertex_pos(val, add)
{
	var vertex_index, axis, new_value;
	if (history_undo || history_redo)
	{
		vertex_index = val[0]
		axis = val[1]
		new_value = val[2]
	}
	else
	{
		if (tl_edit = null || tl_edit.temp = null || !tl_edit.temp.shape_custom_mesh || view_main.mesh_edit_vertex < 0 || view_main.mesh_edit_vertex >= array_length(tl_edit.temp.shape_mesh_vertices))
			return 0
		vertex_index = view_main.mesh_edit_vertex
		axis = axis_edit
		var old_value = tl_edit.temp.shape_mesh_vertices[vertex_index][axis]
		new_value = old_value * add + val
		history_set_var(action_tl_shape_vertex_pos, [vertex_index, axis, old_value], [vertex_index, axis, new_value], false)
	}
	if (tl_edit = null || tl_edit.temp = null || !tl_edit.temp.shape_custom_mesh || vertex_index < 0 || vertex_index >= array_length(tl_edit.temp.shape_mesh_vertices))
		return 0
	tl_edit.temp.shape_mesh_vertices[vertex_index][axis] = new_value
	with (tl_edit.temp)
		temp_update_shape()
}

/// action_lib_shape_mesh_state(state)
/// Applies an editable mesh snapshot and records it for undo and redo.

function action_lib_shape_mesh_state(state)
{
	if (temp_edit = null || !temp_edit.shape_custom_mesh || !is_array(state) || array_length(state) < 2)
		return 0
	var new_state = editable_cube_mesh_state(state[0], state[1])
	if (!history_undo && !history_redo)
		history_set_var(action_lib_shape_mesh_state, editable_cube_mesh_state(temp_edit.shape_mesh_vertices, temp_edit.shape_mesh_faces), new_state, false)
	temp_edit.shape_mesh_vertices = new_state[0]
	temp_edit.shape_mesh_faces = new_state[1]
	with (temp_edit)
		temp_update_shape()
	tab.library.preview.mesh_selected_vertex = -1
	if (tl_edit != null && tl_edit.temp = temp_edit && view_main.mesh_edit_vertex >= array_length(temp_edit.shape_mesh_vertices))
		view_main.mesh_edit_vertex = -1
	tab.library.preview.update = true
}

/// action_lib_shape_mesh_edit(enable)
/// Toggles vertex editing for the selected editable cube.

function action_lib_shape_mesh_edit(enable)
{
	if (temp_edit = null || !temp_edit.shape_custom_mesh)
		return 0
	temp_edit.shape_edit_mode = enable
	temp_edit.shape_mesh_drag_vertex = -1
	tab.library.preview.mesh_selected_vertex = -1
	tab.library.preview.update = true
}

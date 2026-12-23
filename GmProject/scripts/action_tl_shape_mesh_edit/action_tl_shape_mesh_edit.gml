/// action_tl_shape_mesh_edit(enable)
/// Toggles mesh editing for the selected timeline shape.

function action_tl_shape_mesh_edit(enable)
{
	if (tl_edit = null || tl_edit.temp = null || !tl_edit.temp.shape_custom_mesh)
		return 0
	tl_edit.temp.shape_edit_mode = enable
	view_main.mesh_edit_vertex = -1
	view_main.mesh_edit_drag_axis = -1
	if (!enable && window_busy = "viewmeshedit")
	{
		window_busy = ""
		window_focus = ""
	}
}

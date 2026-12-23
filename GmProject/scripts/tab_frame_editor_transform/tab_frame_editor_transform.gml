/// tab_frame_editor_transform()

function tab_frame_editor_transform()
{
	dy -= 8
	if (tl_edit != null && tl_edit.temp != null && tl_edit.temp.shape_custom_mesh)
	{
		tab_control_checkbox()
		draw_checkbox("libraryshapemeshedit", dx, dy, tl_edit.temp.shape_edit_mode, action_tl_shape_mesh_edit, "libraryshapemeshedittip")
		tab_next()
	}
	
	var taby;
	
	// Position
	taby = dy
	microani_set("tabposition", null, false, false, false)
	tab_frame_editor_position()
	microani_set("tabposition", null, false, false, false)
	microani_update(app_mouse_box(dx, taby, dw, dy - taby) && content_mouseon, false, false)
	
	// Rotation
	taby = dy
	microani_set("tabrotation", null, false, false, false)
	tab_frame_editor_rotation()
	microani_set("tabrotation", null, false, false, false)
	microani_update(app_mouse_box(dx, taby, dw, dy - taby) && content_mouseon, false, false)
	
	// Scale
	taby = dy
	microani_set("tabscale", null, false, false, false)
	tab_frame_editor_scale()
	microani_set("tabscale", null, false, false, false)
	microani_update(app_mouse_box(dx, taby, dw, dy - taby) && content_mouseon, false, false)
	
	// Bend
	taby = dy
	microani_set("tabbend", null, false, false, false)
	tab_frame_editor_bend()
	microani_set("tabbend", null, false, false, false)
	microani_update(app_mouse_box(dx, taby, dw, dy - taby) && content_mouseon, false, false)
	
	// Path point settings
	tab_frame_editor_path_point()
}

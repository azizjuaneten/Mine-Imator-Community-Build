/// view_event_create()

function view_event_create()
{
	show = true
	location = "full"
	location_last = "full"
	surface = null
	surface_depth = null
	surface_depth_value = 0
	surface_select = null
	surface_camera = null
	mouseon = false
	control_mouseon = null
	control_mouseon_last = null
	mesh_edit_vertex = -1
	mesh_edit_drag_axis = -1
	mesh_edit_drag_start = point3D(0, 0, 0)
	mesh_edit_drag_axis_world = point3D(0, 0, 0)
	mesh_edit_drag_axis_screen = point2D(0, 0)
	mesh_edit_drag_mouse = point2D(0, 0)
	mesh_edit_drag_old_state = []
	render = false
	width = 440
	height = 280
	toolbar_height = 0
	toolbar_mouseon = false
	toolbar_alpha = 1
	toolbar_alpha_goal = toolbar_alpha
}

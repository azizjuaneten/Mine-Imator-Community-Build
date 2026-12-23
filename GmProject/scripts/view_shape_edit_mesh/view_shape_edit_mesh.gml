/// view_shape_edit_mesh(view, timeline)
/// Draws and handles editable mesh vertices in the main scene viewport.

function view_shape_edit_mesh(view, tl)
{
	var temp = tl.temp
	if (temp = null || !temp.shape_custom_mesh || !temp.shape_edit_mode)
		return 0
	var vertices = temp.shape_mesh_vertices
	var faces = temp.shape_mesh_faces
	if (!is_array(vertices) || !is_array(faces) || array_length(vertices) < 1)
		return 0

	var points = []
	for (var vertex_i = 0; vertex_i < array_length(vertices); vertex_i++)
	{
		var world_point = point3D_mul_matrix(vertices[vertex_i], tl.matrix)
		array_add(points, view_shape_project(world_point))
	}

	// Dark edge outlines stay readable over both light and dark materials.
	draw_set_color(c_black)
	draw_set_alpha(1)
	for (var face_i = 0; face_i < array_length(faces); face_i++)
	{
		var face = faces[face_i]
		for (var edge_i = 0; edge_i < array_length(face); edge_i++)
		{
			var a = face[edge_i]
			var b = face[(edge_i + 1) mod array_length(face)]
			if (a >= 0 && b >= 0 && a < array_length(points) && b < array_length(points))
				view_shape_line_draw(points[a], points[b])
		}
	}

	for (var vi = 0; vi < array_length(points); vi++)
	{
		var radius = (view.mesh_edit_vertex = vi) ? 6 : 5
		draw_set_color(c_black)
		draw_circle_ext(points[vi][X], points[vi][Y], radius + 1, false, 16, c_black, 1)
		draw_set_color(c_accent)
		draw_circle_ext(points[vi][X], points[vi][Y], radius, false, 16, c_accent, 1)
	}

	// The selected corner uses the editor's red/green/blue translation axes.
	if (view.mesh_edit_vertex >= 0 && view.mesh_edit_vertex < array_length(vertices))
	{
		var selected = view.mesh_edit_vertex
		var axes = [point3D(1, 0, 0), point3D(0, 1, 0), point3D(0, 0, 1)]
		var colors = [c_control_red, setting_z_is_up ? c_control_green : c_control_blue, setting_z_is_up ? c_control_blue : c_control_green]
		for (var axis_i = 0; axis_i < 3; axis_i++)
		{
			var axis_local_end = point3D_add(vertices[selected], vec3_mul(axes[axis_i], 6))
			var axis_world_end = point3D_mul_matrix(axis_local_end, tl.matrix)
			var axis_screen_end = view_shape_project(axis_world_end)
			draw_set_color(c_black)
			draw_set_alpha(1)
			view_shape_line_draw(points[selected], axis_screen_end)
			draw_set_color(colors[axis_i])
			view_shape_line_draw(points[selected], axis_screen_end)
		}
	}

	if (view = view_main && content_mouseon && mouse_left_pressed && window_busy = "")
	{
		if (mouse_left_double_pressed)
		{
			var best_edge = no_limit
			var edge_a = -1
			var edge_b = -1
			for (var face_i = 0; face_i < array_length(faces); face_i++)
			{
				var face = faces[face_i]
				for (var edge_i = 0; edge_i < array_length(face); edge_i++)
				{
					var a = face[edge_i]
					var b = face[(edge_i + 1) mod array_length(face)]
					if (a < 0 || b < 0 || a >= array_length(points) || b >= array_length(points))
						continue
					var dist = point_line_distance(points[a][X], points[a][Y], points[b][X], points[b][Y], mouse_x - content_x, mouse_y - content_y)
					if (dist < best_edge)
					{
						best_edge = dist
						edge_a = a
						edge_b = b
					}
				}
			}
			if (best_edge <= 8)
			{
				var old_state = editable_cube_mesh_state(vertices, faces)
				if (editable_cube_split_edge(temp, edge_a, edge_b))
				{
					var previous_temp_edit = temp_edit
					temp_edit = temp
					history_set_var(action_lib_shape_mesh_state, old_state, editable_cube_mesh_state(temp.shape_mesh_vertices, temp.shape_mesh_faces), false)
					temp_edit = previous_temp_edit
					view.mesh_edit_vertex = array_length(temp.shape_mesh_vertices) - 1
				}
				app_mouse_clear()
			}
		}
		else
		{
			var axis_selected = -1
			if (view.mesh_edit_vertex >= 0 && view.mesh_edit_vertex < array_length(vertices))
			{
				var selected_screen = points[view.mesh_edit_vertex]
				var axes = [point3D(1, 0, 0), point3D(0, 1, 0), point3D(0, 0, 1)]
				for (var axis_i = 0; axis_i < 3; axis_i++)
				{
					var axis_world_end = point3D_mul_matrix(point3D_add(vertices[view.mesh_edit_vertex], vec3_mul(axes[axis_i], 6)), tl.matrix)
					var axis_screen_end = view_shape_project(axis_world_end)
					var handle_dist = point_distance(selected_screen[X], selected_screen[Y], mouse_x - content_x, mouse_y - content_y)
					var axis_dist = point_line_distance(selected_screen[X], selected_screen[Y], axis_screen_end[X], axis_screen_end[Y], mouse_x - content_x, mouse_y - content_y)
					if (handle_dist >= 12 && axis_dist <= view_3d_control_width / 2)
					{
						axis_selected = axis_i
						break
					}
				}
			}

			if (axis_selected >= 0)
			{
				var axes = [point3D(1, 0, 0), point3D(0, 1, 0), point3D(0, 0, 1)]
				var selected = view.mesh_edit_vertex
				var axis_end = view_shape_project(point3D_mul_matrix(point3D_add(vertices[selected], vec3_mul(axes[axis_selected], 6)), tl.matrix))
				view.mesh_edit_drag_axis = axis_selected
				view.mesh_edit_drag_start = vertices[selected]
				view.mesh_edit_drag_axis_world = axes[axis_selected]
				view.mesh_edit_drag_axis_screen = point2D(axis_end[X] - points[selected][X], axis_end[Y] - points[selected][Y])
				view.mesh_edit_drag_mouse = point2D(mouse_x - content_x, mouse_y - content_y)
				view.mesh_edit_drag_old_state = editable_cube_mesh_state(vertices, faces)
				window_busy = "viewmeshedit"
				window_focus = string(view)
			}
			else
			{
				var best_vertex = no_limit
				var selected_vertex = -1
				for (var vi = 0; vi < array_length(points); vi++)
				{
					var dist = point_distance(points[vi][X], points[vi][Y], mouse_x - content_x, mouse_y - content_y)
					if (dist < best_vertex)
					{
						best_vertex = dist
						selected_vertex = vi
					}
				}
				if (best_vertex <= 12)
				{
					view.mesh_edit_vertex = selected_vertex
				}
				else
				{
					view.mesh_edit_vertex = -1
					tl_deselect_all()
					app_update_tl_edit()
					app_mouse_clear()
				}
			}
		}
	}

	if (window_busy = "viewmeshedit" && window_focus = string(view) && view.mesh_edit_vertex >= 0)
	{
		if (mouse_left)
		{
			var axis_x = view.mesh_edit_drag_axis_screen[X]
			var axis_y = view.mesh_edit_drag_axis_screen[Y]
			var length2 = axis_x * axis_x + axis_y * axis_y
			var delta_x = mouse_x - content_x - view.mesh_edit_drag_mouse[X]
			var delta_y = mouse_y - content_y - view.mesh_edit_drag_mouse[Y]
			var move = (length2 > 0.01 ? (delta_x * axis_x + delta_y * axis_y) / length2 * 6 : 0)
			temp.shape_mesh_vertices[view.mesh_edit_vertex] = point3D_add(view.mesh_edit_drag_start, vec3_mul(view.mesh_edit_drag_axis_world, move))
			with (temp)
				temp_update_shape()
			mouse_cursor = cr_handpoint
		}
		else
		{
			var previous_temp_edit = temp_edit
			temp_edit = temp
			history_set_var(action_lib_shape_mesh_state, view.mesh_edit_drag_old_state, editable_cube_mesh_state(temp.shape_mesh_vertices, temp.shape_mesh_faces), false)
			temp_edit = previous_temp_edit
			view.mesh_edit_drag_axis = -1
			window_busy = ""
			window_focus = ""
		}
	}
}

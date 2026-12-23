/// vbuffer_create_editable_cube(vertices, faces, tex1, tex2, invert, mapped)
/// Builds a flat-shaded, triangulated buffer from editable polygon faces.

function vbuffer_create_editable_cube(vertices, faces, tex1, tex2, invert, mapped)
{
	vbuffer_start()
	for (var f = 0; f < array_length(faces); f++)
	{
		var face = faces[f]
		if (!is_array(face) || array_length(face) < 3)
			continue
		var p0 = face[0]
		if (p0 < 0 || p0 >= array_length(vertices) || face[1] < 0 || face[1] >= array_length(vertices) || face[2] < 0 || face[2] >= array_length(vertices))
			continue
		var origin = vertices[p0]
		var first_edge = point3D_sub(vertices[face[1]], origin)
		var second_edge = point3D_sub(vertices[face[2]], origin)
		var normal = vec3_cross(first_edge, second_edge)
		if (vec3_length(first_edge) < 0.0001 || vec3_length(normal) < 0.0001)
			continue
		var axis_u = vec3_normalize(first_edge)
		var axis_n = vec3_normalize(normal)
		var axis_v = vec3_normalize(vec3_cross(axis_n, axis_u))
		var projected = []
		var min_u = no_limit
		var max_u = -no_limit
		var min_v = no_limit
		var max_v = -no_limit
		for (var vertex_i = 0; vertex_i < array_length(face); vertex_i++)
		{
			var vertex_index = face[vertex_i]
			if (vertex_index < 0 || vertex_index >= array_length(vertices))
				continue
			var offset = point3D_sub(vertices[vertex_index], origin)
			var uv = point2D(vec3_dot(offset, axis_u), vec3_dot(offset, axis_v))
			array_add(projected, uv)
			min_u = min(min_u, uv[0])
			max_u = max(max_u, uv[0])
			min_v = min(min_v, uv[1])
			max_v = max(max_v, uv[1])
		}
		if (array_length(projected) != array_length(face))
			continue
		var range_u = max(0.0001, max_u - min_u)
		var range_v = max(0.0001, max_v - min_v)
		var texcoords = []
		var atlas_x = 0
		var atlas_y = 0
		if (mapped)
		{
			// Match the six face tiles used by Mine-imator's cube texture mapping.
			switch (fi)
			{
				case 0: atlas_x = 1; atlas_y = 1; break // Z+
				case 1: atlas_x = 2; atlas_y = 1; break // Z-
				case 2: atlas_x = 2; atlas_y = 0; break // X+
				case 3: atlas_x = 1; atlas_y = 0; break // X-
				case 4: atlas_x = 0; atlas_y = 0; break // Y+
				case 5: atlas_x = 0; atlas_y = 1; break // Y-
			}
		}
		for (var texture_i = 0; texture_i < array_length(projected); texture_i++)
		{
			var tex_u = (projected[texture_i][0] - min_u) / range_u
			var tex_v = 1 - (projected[texture_i][1] - min_v) / range_v
			if (mapped)
				array_add(texcoords, point2D((atlas_x + tex_u) / 3, (atlas_y + tex_v) / 2))
			else
				array_add(texcoords, point2D(tex1[0] + tex_u * (tex2[0] - tex1[0]), tex1[1] + tex_v * (tex2[1] - tex1[1])))
		}
		for (var i = 1; i < array_length(face) - 1; i++)
		{
			var i1 = face[i]
			var i2 = face[i + 1]
			if (i1 < 0 || i1 >= array_length(vertices) || i2 < 0 || i2 >= array_length(vertices))
				continue
			vbuffer_add_triangle(vertices[p0], vertices[i1], vertices[i2], texcoords[0], texcoords[i], texcoords[i + 1], undefined, undefined, undefined, invert)
		}
	}
	return vbuffer_done()
}

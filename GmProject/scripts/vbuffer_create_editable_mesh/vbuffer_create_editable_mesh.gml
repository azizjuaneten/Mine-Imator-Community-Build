/// vbuffer_create_editable_mesh(vertices, tex, tex_material, tex_normal)
/// @arg vertices
/// @arg tex
/// @arg tex_material
/// @arg tex_normal
/// @desc Creates a vertex buffer from custom editable mesh vertex data

function vbuffer_create_editable_mesh(vertices, tex, tex_material, tex_normal)
{
	vbuffer_start()
	
	// vertices array format: [ [x, y, z, nx, ny, nz, u, v], ... ] for each vertex
	// Triangles are defined by groups of 3 vertices
	
	var vertex_count = array_length(vertices)
	
	for (var i = 0; i < vertex_count; i += 3)
	{
		if (i + 2 >= vertex_count) break
		
		var v1 = vertices[i]
		var v2 = vertices[i + 1]
		var v3 = vertices[i + 2]
		
		// vbuffer_add_triangle(x1, y1, z1, x2, y2, z2, x3, y3, z3, u1, v1, u2, v2, u3, v3, invert)
		vbuffer_add_triangle(
			v1[0], v1[1], v1[2],
			v2[0], v2[1], v2[2],
			v3[0], v3[1], v3[2],
			v1[6], v1[7],
			v2[6], v2[7],
			v3[6], v3[7],
			false
		)
	}
	
	return vbuffer_done()
}

/// editable_mesh_create_default_cube()
/// @desc Creates default cube vertices for editable mesh

function editable_mesh_create_default_cube()
{
	var rad = 8
	var vertices = []
	
	// Helper to add a quad as two triangles
	var add_quad = function(x1, y1, z1, x2, y2, z2, x3, y3, z3, x4, y4, z4, u1, v1, u2, v2, u3, v3, u4, v4) {
		// Triangle 1
		array_push(vertices, [x1, y1, z1, 0, 0, 0, u1, v1])
		array_push(vertices, [x2, y2, z2, 0, 0, 0, u2, v2])
		array_push(vertices, [x3, y3, z3, 0, 0, 0, u3, v3])
		// Triangle 2
		array_push(vertices, [x1, y1, z1, 0, 0, 0, u1, v1])
		array_push(vertices, [x3, y3, z3, 0, 0, 0, u3, v3])
		array_push(vertices, [x4, y4, z4, 0, 0, 0, u4, v4])
	}
	
	// X+ face
	add_quad(rad, rad, -rad, rad, rad, rad, rad, -rad, rad, rad, -rad, -rad, 0, 1, 0, 0, 1, 0, 1, 1)
	// X- face
	add_quad(-rad, rad, rad, -rad, rad, -rad, -rad, -rad, -rad, -rad, -rad, rad, 0, 1, 0, 0, 1, 0, 1, 1)
	// Y+ face
	add_quad(-rad, rad, rad, rad, rad, rad, rad, rad, -rad, -rad, rad, -rad, 0, 1, 0, 0, 1, 0, 1, 1)
	// Y- face
	add_quad(rad, -rad, rad, -rad, -rad, rad, -rad, -rad, -rad, rad, -rad, -rad, 0, 1, 0, 0, 1, 0, 1, 1)
	// Z+ face
	add_quad(-rad, -rad, rad, rad, -rad, rad, rad, rad, rad, -rad, rad, rad, 0, 1, 0, 0, 1, 0, 1, 1)
	// Z- face
	add_quad(rad, -rad, -rad, -rad, -rad, -rad, -rad, rad, -rad, rad, rad, -rad, 0, 1, 0, 0, 1, 0, 1, 1)
	
	return vertices
}
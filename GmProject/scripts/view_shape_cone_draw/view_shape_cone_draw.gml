/// @arg matrix
/// @arg position
/// @arg rotation
/// @arg size

function view_shape_cone_draw(mat, position, rotation, size)
{
	var rotmat, detail;
	rotmat = matrix_create(vec3(0), rotation, vec3(1))
	detail = 8
	
	var top3d, end3d, end2d, points;
	top3d = point3D_mul_matrix(point3D(0, 0, size * 1.5), rotmat)
	top3d = point3D_add(top3d, position)
	top3d = point3D_mul_matrix(top3d, mat)
	
	points = [ view_shape_project(top3d) ]
	if (point3D_project_error)
		return []
	
	for (var i = .125; i < 1.125; i += 1/detail)
	{
		end3d = point3D_mul_matrix(point3D(cos(pi * 2 * i) * size, sin(pi * 2 * i) * size, -(size * 1.5)), rotmat)
		end3d = point3D_mul_matrix(point3D_add(end3d, position), mat)
		
		end2d = view_shape_project(end3d)
		if (point3D_project_error)
			break
		
		array_push(points, end2d)
	}
	
	return view_shape_hull_draw(points)
}

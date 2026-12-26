/// @arg matrix
/// @arg position
/// @arg size

function view_shape_cube_draw(mat, position, size)
{
	var points = [];
	
	for (var i = 0; i < 8; i++)
	{
		var corner = point3D((i mod 2 = 0) ? -size : size, (floor(i / 2) mod 2 = 0) ? -size : size, (i < 4) ? -size : size);
		
		array_push(points, view_shape_project(point3D_mul_matrix(point3D_add(corner, position), mat)))
		if (point3D_project_error)
			return []
	}
	
	return view_shape_hull_draw(points)
}

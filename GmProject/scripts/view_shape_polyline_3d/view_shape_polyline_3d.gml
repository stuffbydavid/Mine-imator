/// @desc Draws a connected line through 3D points, leaving out points that can't be projected.
/// @arg points

function view_shape_polyline_3d(points)
{
	var points2d = [];
	for (var i = 0; i < array_length(points); i++)
	{
		var pos2d = view_shape_project(points[i]);
		if (point3D_project_error)
		{
			view_shape_polyline(points2d)
			points2d = []
		}
		else
			array_push(points2d, pos2d)
	}
	
	view_shape_polyline(points2d)
}

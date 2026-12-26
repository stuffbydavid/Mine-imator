/// @desc Draws a closed outline through 2D points with the current color.
/// @arg points

function view_shape_outline_draw(points)
{
	array_push(points, points[0])
	view_shape_polyline(points, view_3d_control_line_width)
}

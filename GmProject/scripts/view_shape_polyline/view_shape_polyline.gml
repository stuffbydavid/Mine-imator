/// @desc Draws a connected line through 2D points with the current color.
/// @arg points
/// @arg [width]
/// @arg [rounded]

function view_shape_polyline(points, w = 2, rounded = false)
{
	if (array_length(points) < 2)
		return 0
	
	draw_line_smooth(points, w, draw_get_color(), 1, rounded)
}

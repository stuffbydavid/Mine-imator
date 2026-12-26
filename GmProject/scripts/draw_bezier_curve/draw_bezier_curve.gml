/// @arg point1
/// @arg point2
/// @arg point3
/// @arg point4
/// @arg width
/// @arg color
/// @arg alpha

function draw_bezier_curve(p1, p2, p3, p4, w, color, alpha)
{
	var points = [];
	for (var i = 0; i <= 64; i++)
		array_push(points, bezier_curve_cubic(p1, p2, p3, p4, i / 64))
	
	draw_line_smooth(points, w, color, alpha)
}

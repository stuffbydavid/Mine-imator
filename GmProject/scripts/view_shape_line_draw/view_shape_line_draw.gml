/// @arg point1
/// @arg point2

function view_shape_line_draw(point1, point2)
{
	var len, extx, exty;
	len = point_distance(point1[X], point1[Y], point2[X], point2[Y])
	if (len = 0)
		return 0
	
	// Extend by half the width to fill corners between separate lines
	extx = (point2[X] - point1[X]) / len
	exty = (point2[Y] - point1[Y]) / len
	view_shape_polyline([ [ point1[X] - extx, point1[Y] - exty ], [ point2[X] + extx, point2[Y] + exty ] ])
}

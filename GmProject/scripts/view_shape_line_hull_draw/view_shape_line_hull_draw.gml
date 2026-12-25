/// @desc Draws a line that stops at the edge of the outline surrounding its end, to avoid overlapping when transparent.
/// @arg point1
/// @arg point2
/// @arg hull

function view_shape_line_hull_draw(point1, point2, hull)
{
	var amount, len, t, inside;
	amount = array_length(hull)
	len = point_distance(point1[X], point1[Y], point2[X], point2[Y])
	t = 0
	inside = (amount > 0)
	
	// Find where the line enters the outline
	for (var i = 0; i < amount; i++)
	{
		var p1, p2, side1, side2;
		p1 = hull[i]
		p2 = hull[(i + 1) mod amount]
		side1 = (p2[X] - p1[X]) * (point1[Y] - p1[Y]) - (p2[Y] - p1[Y]) * (point1[X] - p1[X])
		side2 = (p2[X] - p1[X]) * (point2[Y] - p1[Y]) - (p2[Y] - p1[Y]) * (point2[X] - p1[X])
		
		if (side1 < 0 && side2 > side1)
		{
			t = max(t, side1 / (side1 - side2))
			inside = false
		}
	}
	
	if (inside || len = 0)
		return 0
	
	// Cover the faded edge
	if (amount > 0)
		t = min(1, t + .5 / len)
	else
		t = 1
	
	view_shape_polyline([ point1, [ lerp(point1[X], point2[X], t), lerp(point1[Y], point2[Y], t) ] ], view_3d_control_line_width)
}

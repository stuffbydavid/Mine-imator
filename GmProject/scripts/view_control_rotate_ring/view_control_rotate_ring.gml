/// @arg position
/// @arg radius

function view_control_rotate_ring(pos, radius)
{
	var detail, points;
	detail = 64
	points = []
	
	draw_set_color(c_white)
	draw_set_alpha(1)
	
	for (var i = 0; i <= detail; i++)
		array_push(points, point2D(pos[X] + lengthdir_x(radius, i / detail * 360), pos[Y] + lengthdir_y(radius, i / detail * 360)))
	
	view_shape_polyline(points, view_3d_control_line_width, true)
}

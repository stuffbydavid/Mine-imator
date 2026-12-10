/// @arg position
/// @arg radius

function view_control_rotate_ring(pos, radius)
{
	var detail, prevpos, nextpos;
	detail = 64
	prevpos = point2D(pos[X] + radius, pos[Y])
	
	draw_set_color(c_white)
	draw_set_alpha(1)
	
	for (var i = 1; i <= detail; i++)
	{
		nextpos = point2D(pos[X] + lengthdir_x(radius, i / detail * 360), pos[Y] + lengthdir_y(radius, i / detail * 360))
		view_shape_line_draw(prevpos, nextpos)
		prevpos = nextpos
	}
}

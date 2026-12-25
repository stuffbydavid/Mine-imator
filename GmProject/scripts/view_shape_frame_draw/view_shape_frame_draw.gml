/// @desc Draws the four corners of a square frame with the current color.
/// @arg position
/// @arg size
/// @arg cornerlength

function view_shape_frame_draw(pos, size, cornerlen)
{
	for (var xs = -1; xs <= 1; xs += 2)
	{
		for (var ys = -1; ys <= 1; ys += 2)
		{
			view_shape_polyline([
				[ pos[X] + (size - cornerlen) * xs, pos[Y] + size * ys ],
				[ pos[X] + size * xs, pos[Y] + size * ys ],
				[ pos[X] + size * xs, pos[Y] + (size - cornerlen) * ys ]
			], view_3d_control_line_width)
		}
	}
}

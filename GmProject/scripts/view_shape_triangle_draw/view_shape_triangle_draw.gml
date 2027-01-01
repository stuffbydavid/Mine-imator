/// @arg point1
/// @arg point2
/// @arg point3

function view_shape_triangle_draw(p1, p2, p3)
{
	var color, alpha;
	color = draw_get_color()
	alpha = draw_get_alpha()

	draw_vertex_color_subpixel(p1[X], p1[Y], color, alpha)
	draw_vertex_color_subpixel(p2[X], p2[Y], color, alpha)
	draw_vertex_color_subpixel(p3[X], p3[Y], color, alpha)
}

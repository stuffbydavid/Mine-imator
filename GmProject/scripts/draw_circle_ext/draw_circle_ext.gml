/// @desc Draws an anti-aliased circle, filled or as an outline with the given width.
/// @arg x
/// @arg y
/// @arg radius
/// @arg outline
/// @arg detail
/// @arg color
/// @arg alpha

function draw_circle_ext(xx, yy, rad, outline, detail, color, alpha)
{
	if (outline > 0)
	{
		var points = [];
		for (var i = 0; i <= detail; i++)
			array_push(points, [ xx + cos(i * pi * 2 / detail) * rad, yy + sin(i * pi * 2 / detail) * rad ])
		
		draw_line_smooth(points, outline, color, alpha)
		return 0
	}
	
	var radin, radout, c1, s1, c2, s2;
	radin = max(0, rad - 0.5)
	radout = rad + 0.5
	c1 = 1
	s1 = 0
	alpha *= draw_get_alpha()
	
	draw_primitive_begin(pr_trianglelist)
	
	for (var i = 1; i <= detail; i++)
	{
		c2 = cos(i * pi * 2 / detail)
		s2 = sin(i * pi * 2 / detail)
		
		draw_vertex_color_subpixel(xx, yy, color, alpha)
		draw_vertex_color_subpixel(xx + c1 * radin, yy + s1 * radin, color, alpha)
		draw_vertex_color_subpixel(xx + c2 * radin, yy + s2 * radin, color, alpha)
		
		// Fade out over a pixel along the edge
		draw_vertex_color_subpixel(xx + c1 * radin, yy + s1 * radin, color, alpha)
		draw_vertex_color_subpixel(xx + c1 * radout, yy + s1 * radout, color, 0)
		draw_vertex_color_subpixel(xx + c2 * radout, yy + s2 * radout, color, 0)
		
		draw_vertex_color_subpixel(xx + c1 * radin, yy + s1 * radin, color, alpha)
		draw_vertex_color_subpixel(xx + c2 * radout, yy + s2 * radout, color, 0)
		draw_vertex_color_subpixel(xx + c2 * radin, yy + s2 * radin, color, alpha)
		
		c1 = c2
		s1 = s2
	}
	
	draw_primitive_end()
}

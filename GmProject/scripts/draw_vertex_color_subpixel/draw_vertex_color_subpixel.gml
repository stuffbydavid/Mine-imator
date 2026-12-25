/// CppSeparate void draw_vertex_color_subpixel(RealType, RealType, IntType, RealType)
/// @desc Adds a vertex to the current primitive without snapping it to a whole pixel, as done by draw_vertex_color.
/// @arg x
/// @arg y
/// @arg color
/// @arg alpha

function draw_vertex_color_subpixel(xx, yy, color, alpha)
{
	draw_vertex_color(xx, yy, color, alpha)
}

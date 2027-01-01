/// CppSeparate void draw_line_smooth(ArrType, RealType, IntType, RealType, BoolType rounded = false)
/// @desc Draws an anti-aliased line through points, joining the ends if they are at the same position.
/// @arg points
/// @arg width
/// @arg color
/// @arg alpha
/// @arg [rounded]

function draw_line_smooth(points, w, color, alpha, rounded = false)
{
	var path, dirs, offsets, alphas, amount, closed;
	path = []
	dirs = []
	alpha *= draw_get_alpha()
	
	// Fade out over a pixel along the edges
	offsets = [ -w / 2 - 0.5, -w / 2 + 0.5, w / 2 - 0.5, w / 2 + 0.5 ]
	alphas = [ 0, alpha, alpha, 0 ]
	
	// Get segment directions, skipping points at the same position
	for (var i = 0; i < array_length(points); i++)
	{
		if (array_length(path) > 0)
		{
			var last, len;
			last = path[array_length(path) - 1]
			len = point_distance(last[X], last[Y], points[i][X], points[i][Y])
			if (len = 0)
				continue
			
			array_push(dirs, [ (points[i][X] - last[X]) / len, (points[i][Y] - last[Y]) / len ])
		}
		
		array_push(path, points[i])
	}
	
	amount = array_length(dirs)
	closed = (amount > 2 && point_distance(path[0][X], path[0][Y], path[amount][X], path[amount][Y]) < 0.001)
	
	draw_primitive_begin(pr_trianglelist)
	
	for (var i = 0; i < amount; i++)
	{
		// Get position and normal of the segment's start and end
		var px, py, nx, ny;
		px = [ 0, 0 ]
		py = [ 0, 0 ]
		nx = [ 0, 0 ]
		ny = [ 0, 0 ]
		
		for (var e = 0; e < 2; e++)
		{
			px[e] = path[i + e][X]
			py[e] = path[i + e][Y]
			nx[e] = -dirs[i][Y]
			ny[e] = dirs[i][X]
			
			var joined = (e = 0 ? i - 1 : i + 1);
			if (closed)
				joined = (joined + amount) mod amount
			else if (joined < 0 || joined >= amount)
			{
				if (rounded)
				{
					// Add a half circle past the end
					var detail, radin, radout, dx1, dy1, dx2, dy2;
					detail = max(4, ceil(w * 2))
					radin = max(0, w / 2 - 0.5)
					radout = w / 2 + 0.5
					dx1 = nx[e]
					dy1 = ny[e]
					
					for (var s = 1; s <= detail; s++)
					{
						var angle = pi * s / detail;
						dx2 = nx[e] * cos(angle) + dirs[i][X] * sin(angle) * (e = 0 ? -1 : 1)
						dy2 = ny[e] * cos(angle) + dirs[i][Y] * sin(angle) * (e = 0 ? -1 : 1)
						
						draw_vertex_color_subpixel(px[e], py[e], color, alpha)
						draw_vertex_color_subpixel(px[e] + dx1 * radin, py[e] + dy1 * radin, color, alpha)
						draw_vertex_color_subpixel(px[e] + dx2 * radin, py[e] + dy2 * radin, color, alpha)
						
						draw_vertex_color_subpixel(px[e] + dx1 * radin, py[e] + dy1 * radin, color, alpha)
						draw_vertex_color_subpixel(px[e] + dx1 * radout, py[e] + dy1 * radout, color, 0)
						draw_vertex_color_subpixel(px[e] + dx2 * radout, py[e] + dy2 * radout, color, 0)
						
						draw_vertex_color_subpixel(px[e] + dx1 * radin, py[e] + dy1 * radin, color, alpha)
						draw_vertex_color_subpixel(px[e] + dx2 * radout, py[e] + dy2 * radout, color, 0)
						draw_vertex_color_subpixel(px[e] + dx2 * radin, py[e] + dy2 * radin, color, alpha)
						
						dx1 = dx2
						dy1 = dy2
					}
					
					continue
				}
				
				// Fade out over a pixel past the end
				var inset, capx, capy;
				inset = min(0.5, point_distance(path[i][X], path[i][Y], path[i + 1][X], path[i + 1][Y]) / 2) * (e = 0 ? 1 : -1)
				px[e] += dirs[i][X] * inset
				py[e] += dirs[i][Y] * inset
				capx = px[e] + dirs[i][X] * (e = 0 ? -1 : 1)
				capy = py[e] + dirs[i][Y] * (e = 0 ? -1 : 1)
				
				for (var s = 0; s < 3; s++)
				{
					draw_vertex_color_subpixel(px[e] + nx[e] * offsets[s], py[e] + ny[e] * offsets[s], color, alphas[s])
					draw_vertex_color_subpixel(px[e] + nx[e] * offsets[s + 1], py[e] + ny[e] * offsets[s + 1], color, alphas[s + 1])
					draw_vertex_color_subpixel(capx + nx[e] * offsets[s + 1], capy + ny[e] * offsets[s + 1], color, 0)
					
					draw_vertex_color_subpixel(px[e] + nx[e] * offsets[s], py[e] + ny[e] * offsets[s], color, alphas[s])
					draw_vertex_color_subpixel(capx + nx[e] * offsets[s + 1], capy + ny[e] * offsets[s + 1], color, 0)
					draw_vertex_color_subpixel(capx + nx[e] * offsets[s], capy + ny[e] * offsets[s], color, 0)
				}
				
				continue
			}
			
			var turn = dirs[i][X] * dirs[joined][X] + dirs[i][Y] * dirs[joined][Y];
			if (turn > -0.5) // Share the edge with the next segment to avoid gaps and overlaps
			{
				nx[e] = -(dirs[i][Y] + dirs[joined][Y]) / (1 + turn)
				ny[e] = (dirs[i][X] + dirs[joined][X]) / (1 + turn)
			}
			else // Extend sharp corners to fill the gap
			{
				px[e] += dirs[i][X] * (e = 0 ? -w / 2 : w / 2)
				py[e] += dirs[i][Y] * (e = 0 ? -w / 2 : w / 2)
			}
		}
		
		for (var s = 0; s < 3; s++)
		{
			var o1, o2, a1, a2;
			o1 = offsets[s]
			o2 = offsets[s + 1]
			a1 = alphas[s]
			a2 = alphas[s + 1]
			
			draw_vertex_color_subpixel(px[0] + nx[0] * o1, py[0] + ny[0] * o1, color, a1)
			draw_vertex_color_subpixel(px[1] + nx[1] * o1, py[1] + ny[1] * o1, color, a1)
			draw_vertex_color_subpixel(px[1] + nx[1] * o2, py[1] + ny[1] * o2, color, a2)
			
			draw_vertex_color_subpixel(px[0] + nx[0] * o1, py[0] + ny[0] * o1, color, a1)
			draw_vertex_color_subpixel(px[1] + nx[1] * o2, py[1] + ny[1] * o2, color, a2)
			draw_vertex_color_subpixel(px[0] + nx[0] * o2, py[0] + ny[0] * o2, color, a2)
		}
	}
	
	draw_primitive_end()
}

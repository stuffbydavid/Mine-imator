/// @desc Fills the outline surrounding 2D points with the current color and anti-aliased edges. Returns the outline.
/// @arg points

function view_shape_hull_draw(points)
{
	var amount, hull, center, start, current;
	amount = array_length(points)
	hull = []
	center = [ 0, 0 ]
	start = 0
	
	// Start from the leftmost point
	for (var i = 1; i < amount; i++)
		if (points[i][X] < points[start][X] || (points[i][X] = points[start][X] && points[i][Y] < points[start][Y]))
			start = i
	
	// Go around the outside, always picking the outermost point
	current = start
	for (var i = 0; i < amount; i++)
	{
		var p, next;
		p = points[current]
		next = -1
		array_push(hull, p)
		center[X] += p[X]
		center[Y] += p[Y]
		
		for (var j = 0; j < amount; j++)
		{
			var dis = point_distance(p[X], p[Y], points[j][X], points[j][Y]);
			if (dis < 0.01)
				continue
			
			if (next = -1)
			{
				next = j
				continue
			}
			
			var side = (points[next][X] - p[X]) * (points[j][Y] - p[Y]) - (points[next][Y] - p[Y]) * (points[j][X] - p[X]);
			if (side < 0 || (side = 0 && dis > point_distance(p[X], p[Y], points[next][X], points[next][Y])))
				next = j
		}
		
		if (next = -1 || point_distance(points[next][X], points[next][Y], points[start][X], points[start][Y]) < 0.01)
			break
		
		current = next
	}
	
	amount = array_length(hull)
	if (amount < 3)
		return []
	
	center[X] /= amount
	center[Y] /= amount
	
	// Get the edge directions
	var dirs = [];
	for (var i = 0; i < amount; i++)
	{
		var p1, p2, len;
		p1 = hull[i]
		p2 = hull[(i + 1) mod amount]
		len = point_distance(p1[X], p1[Y], p2[X], p2[Y])
		array_push(dirs, [ (p2[X] - p1[X]) / len, (p2[Y] - p1[Y]) / len ])
	}
	
	// Move the corners in by half a pixel from both edges, without crossing the center
	var inner = [];
	for (var i = 0; i < amount; i++)
	{
		var p, d1, d2, turn, inx, iny, scale;
		p = hull[i]
		d1 = dirs[(i + amount - 1) mod amount]
		d2 = dirs[i]
		turn = max(-0.9, d1[X] * d2[X] + d1[Y] * d2[Y])
		inx = -(d1[Y] + d2[Y]) / (1 + turn) * 0.5
		iny = (d1[X] + d2[X]) / (1 + turn) * 0.5
		scale = min(1, point_distance(p[X], p[Y], center[X], center[Y]) / max(0.01, point_distance(0, 0, inx, iny)))
		array_push(inner, [ p[X] + inx * scale, p[Y] + iny * scale ])
	}
	
	var color, alpha;
	color = draw_get_color()
	alpha = draw_get_alpha()
	
	render_set_culling(false)
	draw_primitive_begin(pr_trianglelist)
	
	for (var i = 0; i < amount; i++)
	{
		var next, p1, p2, in1, in2, outx, outy, nextoutx, nextouty;
		next = (i + 1) mod amount
		p1 = hull[i]
		p2 = hull[next]
		in1 = inner[i]
		in2 = inner[next]
		outx = dirs[i][Y] * 0.5
		outy = -dirs[i][X] * 0.5
		nextoutx = dirs[next][Y] * 0.5
		nextouty = -dirs[next][X] * 0.5
		
		// Fill
		draw_vertex_color_subpixel(center[X], center[Y], color, alpha)
		draw_vertex_color_subpixel(in1[X], in1[Y], color, alpha)
		draw_vertex_color_subpixel(in2[X], in2[Y], color, alpha)
		
		// Fade out over a pixel along the edge
		draw_vertex_color_subpixel(in1[X], in1[Y], color, alpha)
		draw_vertex_color_subpixel(p1[X] + outx, p1[Y] + outy, color, 0)
		draw_vertex_color_subpixel(p2[X] + outx, p2[Y] + outy, color, 0)
		
		draw_vertex_color_subpixel(in1[X], in1[Y], color, alpha)
		draw_vertex_color_subpixel(p2[X] + outx, p2[Y] + outy, color, 0)
		draw_vertex_color_subpixel(in2[X], in2[Y], color, alpha)
		
		// Corner
		draw_vertex_color_subpixel(in2[X], in2[Y], color, alpha)
		draw_vertex_color_subpixel(p2[X] + outx, p2[Y] + outy, color, 0)
		draw_vertex_color_subpixel(p2[X] + nextoutx, p2[Y] + nextouty, color, 0)
	}
	
	draw_primitive_end()
	render_set_culling(true)
	
	return hull
}

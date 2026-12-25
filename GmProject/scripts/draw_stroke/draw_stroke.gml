/// @desc Draws a line through points with rounded joints and ends, a single point draws a circle.
/// @arg points
/// @arg width

function draw_stroke(points, w)
{
	var radius, segments;
	radius = w / 2
	segments = 12
	
	draw_primitive_begin(pr_trianglelist)
	
	for (var i = 0; i < array_length(points); i++)
	{
		var px, py;
		px = points[i][X]
		py = points[i][Y]
		
		// Joint
		for (var s = 0; s < segments; s++)
		{
			var a1, a2;
			a1 = s / segments * 2 * pi
			a2 = (s + 1) / segments * 2 * pi
			draw_vertex(px, py)
			draw_vertex(round(px + cos(a1) * radius), round(py + sin(a1) * radius))
			draw_vertex(round(px + cos(a2) * radius), round(py + sin(a2) * radius))
		}
		
		if (i = 0)
			continue
		
		// Line from the previous point
		var prevx, prevy, len, nx, ny;
		prevx = points[i - 1][X]
		prevy = points[i - 1][Y]
		len = point_distance(prevx, prevy, px, py)
		
		if (len = 0)
			continue
		
		nx = -(py - prevy) / len * radius
		ny = (px - prevx) / len * radius
		
		draw_vertex(round(prevx + nx), round(prevy + ny))
		draw_vertex(round(px + nx), round(py + ny))
		draw_vertex(round(px - nx), round(py - ny))
		draw_vertex(round(prevx + nx), round(prevy + ny))
		draw_vertex(round(px - nx), round(py - ny))
		draw_vertex(round(prevx - nx), round(prevy - ny))
	}
	
	draw_primitive_end()
}

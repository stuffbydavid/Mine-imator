/// @desc Generates an icon for each transition, returned as a map of sprites.
/// @arg width
/// @arg height
/// @arg padding
/// @arg center

function new_transition_texture_map(w, h, padding, center)
{
	var aa, thickness, dotsize, boxw, boxh, surfs, map;
	aa = 16 // Supersampling, must be a power of two
	thickness = 2
	dotsize = 5
	boxw = w - padding * 2
	boxh = h - padding * 2
	map = ds_map_create()
	
	// Halve the size in each step, for an even average of all samples
	surfs = []
	for (var s = aa; s >= 1; s /= 2)
		array_push(surfs, surface_create(w * s, h * s))
	
	// Overwrite pixels to keep the edges white, only the alpha is smoothed
	draw_set_color(c_white)
	gpu_set_blendenable(false)
	gpu_set_tex_filter(true)
	
	for (var t = 0; t < ds_list_size(transition_list); t++)
	{
		var transition, points, ymin, ymax;
		transition = transition_list[|t]
		points = transition_icon_get_points(transition, boxw * 4)
		ymin = 0
		ymax = 1
		
		for (var i = 0; i < array_length(points); i++)
		{
			ymin = min(ymin, points[i][Y])
			ymax = max(ymax, points[i][Y])
		}
		
		// Fit overshooting curves in the icon, with the start and end on whole pixels for sharp lines
		var ystart, yend;
		ystart = round(h - padding + ymin * boxh / (ymax - ymin))
		yend = round(padding + (ymax - 1) * boxh / (ymax - ymin))
		
		for (var i = 0; i < array_length(points); i++)
			points[i] = [ (padding + points[i][X] * boxw) * aa, lerp(ystart, yend, points[i][Y]) * aa ]
		
		surface_set_target(surfs[0])
		{
			draw_clear_alpha(c_white, 0)
			
			// Handles
			if (transition = "bezier")
			{
				var handle1, handle2, first, last;
				handle1 = [ (padding + 0.62 * boxw) * aa, ystart * aa ]
				handle2 = [ (padding + 0.38 * boxw) * aa, yend * aa ]
				first = points[0]
				last = points[array_length(points) - 1]
				
				draw_set_alpha(0.5)
				draw_stroke([ first, handle1 ], aa)
				draw_stroke([ last, handle2 ], aa)
				draw_set_alpha(1)
				draw_stroke([ handle1 ], dotsize * aa)
				draw_stroke([ handle2 ], dotsize * aa)
			}
			
			draw_stroke(points, thickness * aa)
			
			// Keyframe, with a gap around it
			if (transition = "auto")
			{
				var midx, midy, size;
				midx = w * aa / 2
				midy = h * aa / 2
				size = round(boxw * 0.2) * aa
				
				draw_set_alpha(0)
				draw_circle_ext(midx, midy, size + 1.5 * aa, 0, 4, c_white, 1)
				draw_set_alpha(1)
				draw_circle_ext(midx, midy, size, 0, 4, c_white, 1)
			}
		}
		surface_reset_target()
		
		for (var i = 1; i < array_length(surfs); i++)
		{
			surface_set_target(surfs[i])
			{
				draw_clear_alpha(c_white, 0)
				draw_surface_ext(surfs[i - 1], 0, 0, 0.5, 0.5, 0, c_white, 1)
			}
			surface_reset_target()
		}
		
		map[?transition] = texture_surface(surfs[array_length(surfs) - 1], false)
		
		if (center)
			sprite_set_offset(map[?transition], w/2, h/2)
	}
	
	gpu_set_tex_filter(false)
	gpu_set_blendenable(true)
	
	for (var i = 0; i < array_length(surfs); i++)
		surface_free(surfs[i])
	
	return map
}

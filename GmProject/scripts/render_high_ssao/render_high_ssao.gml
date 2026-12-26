function render_high_ssao()
{
	var ssaow, ssaoh, surfidx0, surfidx1;
	if (renderer_current = e_renderer.STANDARD)
	{
		ssaow = max(1, render_width div 2)
		ssaoh = max(1, render_height div 2)
		surfidx0 = 3
		surfidx1 = 4
	}
	else
	{
		ssaow = render_width
		ssaoh = render_height
		surfidx0 = 0
		surfidx1 = 1
	}

	// Calculate SSAO
	render_surface[surfidx0] = surface_require(render_surface[surfidx0], ssaow, ssaoh)
	surface_set_target(render_surface[surfidx0])
	{
		gpu_set_texrepeat(false)
		draw_clear(c_white)
		
		render_shader_obj = shader_map[?shader_high_ssao]
		with (render_shader_obj)
		{
			shader_set(shader)
			shader_high_ssao_set(ssaow, ssaoh)
		}
		
		draw_blank(0, 0, ssaow, ssaoh) // Blank quad
		
		with (render_shader_obj)
			shader_clear()
		
		gpu_set_texrepeat(true)
	}
	surface_reset_target()
	
	for (var i = 0; i < app.project_render_ssao_blur_passes; i++)
	{
		render_surface[surfidx1] = surface_require(render_surface[surfidx1], ssaow, ssaoh)
		
		render_shader_obj = shader_map[?shader_high_ssao_blur]
		with (render_shader_obj)
			shader_set(shader)

		// Horizontal
		surface_set_target(render_surface[surfidx1])
		{
			draw_clear(c_white)
			with (render_shader_obj)
				shader_high_ssao_blur_set(1, 0, ssaow, ssaoh)
			draw_surface_exists(render_surface[surfidx0], 0, 0)
		}
		surface_reset_target()

		// Vertical
		surface_set_target(render_surface[surfidx0])
		{
			draw_clear(c_white)
			with (render_shader_obj)
				shader_high_ssao_blur_set(0, 1, ssaow, ssaoh)
			draw_surface_exists(render_surface[surfidx1], 0, 0)
		}
		surface_reset_target()

		with (render_shader_obj)
			shader_clear()
	}

	render_pass_capture(e_render_pass.AO, render_surface[surfidx0])
	
	return render_surface[surfidx0]
}

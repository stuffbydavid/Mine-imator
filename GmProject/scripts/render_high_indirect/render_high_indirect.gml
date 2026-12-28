/// @desc Ray traces shadow surface for light bounces, returns indirect lighting buffer.

function render_high_indirect()
{
	var ww, hh, previoussurf, indirectsurf;
	ww = ceil(render_width * app.project_render_indirect_resolution)
	hh = ceil(render_height * app.project_render_indirect_resolution)
	
	// Raytrace
	var format = (is_cpp() ? surface_rgba32float : surface_rgba16float); // surface_rgba32float support not guaranteed in GM
	render_surface_indirect_raydata = surface_require(render_surface_indirect_raydata, ww, hh, false, format)
	surface_set_target(render_surface_indirect_raydata)
	{
		gpu_set_texrepeat(false)
		draw_clear_alpha(c_black, 1)
		
		render_shader_obj = shader_map[?shader_high_indirect_hit]
		with (render_shader_obj)
		{
			shader_set(shader)
			shader_high_indirect_hit_set()
		}
		
		gpu_set_blendmode_ext(bm_one, bm_zero)
		draw_blank(0, 0, ww, hh)
		gpu_set_blendmode(bm_normal)
		
		with (render_shader_obj)
			shader_clear()
		gpu_set_texrepeat(true)
	}
	surface_reset_target()
	
	for (var bounce = 0; bounce < app.project_render_indirect_bounces; bounce++)
	{
		// first bounce uses direct shadows, future bounces use the accumulated bounced indirect pass
		previoussurf = (bounce = 0 ? render_surface_shadows : render_surface_hdr[1])
		
		// Pre-calculate the light leaving each surface once instead of rebuilding it for every resolve sample
		render_surface_hdr[0] = surface_require(render_surface_hdr[0], render_width, render_height, true, surface_rgba16float)
		surface_set_target(render_surface_hdr[0])
		{
			draw_clear_alpha(c_black, 0)
			
			render_shader_obj = shader_map[?shader_high_indirect_source]
			with (render_shader_obj)
			{
				shader_set(shader)
				shader_high_indirect_source_set(previoussurf, bounce > 0)
			}
			
			draw_surface_exists(render_surface_mask, 0, 0)
			
			with (render_shader_obj)
				shader_clear()
		}
		surface_reset_target()
		
		// Resolve
		render_surface_hdr[1] = surface_require(render_surface_hdr[1], render_width, render_height, false, surface_rgba16float)
		surface_set_target(render_surface_hdr[1])
		{
			draw_clear_alpha(c_black, 0)
			
			render_shader_obj = shader_map[?shader_high_indirect_resolve]
			with (render_shader_obj)
			{
				shader_set(shader)
				shader_high_indirect_resolve_set(bounce = app.project_render_indirect_bounces - 1)
			}
			
			gpu_set_texfilter(false)
			gpu_set_blendmode_ext(bm_one, bm_zero)
			draw_surface_ext(render_surface_indirect_raydata, 0, 0, render_width / ww, render_height / hh, 0, c_white, 1)
			gpu_set_blendmode(bm_normal)
			
			with (render_shader_obj)
				shader_clear()
		}
		surface_reset_target()
	}
	
	// Blur
	if (app.project_render_indirect_blur_radius > 0)
	{
		surface_set_target(render_surface_hdr[0])
		{
			draw_clear_alpha(c_black, 0)
			
			render_shader_obj = shader_map[?shader_high_indirect_blur]
			with (render_shader_obj)
			{
				shader_set(shader)
				shader_high_indirect_blur_set()
			}
			
			gpu_set_blendmode_ext(bm_one, bm_zero)
			draw_surface_exists(render_surface_hdr[1], 0, 0)
			gpu_set_blendmode(bm_normal)
			
			with (render_shader_obj)
				shader_clear()
		}
		surface_reset_target()
	}
	
	indirectsurf = (app.project_render_indirect_blur_radius > 0 ? render_surface_hdr[0] : render_surface_hdr[1])
	
	// Add
	surface_set_target(render_surface_shadows)
	{
		gpu_set_blendmode(bm_add)
		draw_surface_exists(indirectsurf, 0, 0)
		gpu_set_blendmode(bm_normal)
	}
	surface_reset_target()
	
	render_pass_capture(e_render_pass.INDIRECT, indirectsurf)
	
	render_pass_capture(e_render_pass.INDIRECT_SHADOWS, render_surface_shadows)
}

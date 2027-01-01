/// @arg surface
/// @arg motion

function render_motion_blur_apply(surf, motion)
{
	render_fx_index = (surf = render_surface_hdr[0])
	var result = render_high_get_apply_surface(true);

	gpu_set_texrepeat(false)
	gpu_set_texfilter(true)

	surface_set_target(result)
	{
		render_shader_obj = shader_map[?shader_high_motion_blur]
		with (render_shader_obj)
		{
			shader_set(shader)
			shader_high_motion_blur_set(motion)
		}

		gpu_set_blendmode_ext(bm_one, bm_zero)
		draw_surface_exists(surf, 0, 0)
		gpu_set_blendmode(bm_normal)

		with (render_shader_obj)
			shader_clear()
	}
	surface_reset_target()

	gpu_set_texfilter(false)
	gpu_set_texrepeat(true)

	return result
}

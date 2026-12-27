function render_get_noise_texture()
{
	var spr, surf;
	spr = render_get_pack_texture(spr_blue_noise)
	surf = render_sample_noise_texture
	
	if (!surface_exists(surf) || spr != render_sample_noise_sprite)
	{
		surf = surface_require(surf, render_sample_noise_size, render_sample_noise_size, false)
		surface_set_target(surf)
		{
			gpu_set_blendmode_ext(bm_one, bm_zero)
			draw_sprite(spr, 0, 0, 0)
			gpu_set_blendmode(bm_normal)
		}
		surface_reset_target()
		render_sample_noise_sprite = spr
	}
	
	return surf
}

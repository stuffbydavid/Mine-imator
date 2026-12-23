function render_get_noise_texture()
{
	var sprite = render_get_pack_texture(spr_blue_noise);
	var surf = render_sample_noise_texture;
	
	if (!surface_exists(surf) || sprite != render_sample_noise_sprite)
	{
		surf = surface_require(surf, render_sample_noise_size, render_sample_noise_size, false)
		surface_set_target(surf)
		{
			gpu_set_blendmode_ext(bm_one, bm_zero)
			draw_sprite(sprite, 0, 0, 0)
			gpu_set_blendmode(bm_normal)
		}
		surface_reset_target()
		render_sample_noise_sprite = sprite
	}
	
	return surf
}

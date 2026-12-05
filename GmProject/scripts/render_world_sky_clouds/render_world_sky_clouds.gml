/// @desc Renders the cloud models.

function render_world_sky_clouds()
{
	if (!env_sky_clouds_show || !render_background)
		return 0
	
	if (render_mode = e_render_mode.SCENE_TEST || render_mode = e_render_mode.COLOR)
		render_set_uniform_color(e_uniform.REPLACE_COLOR, c_black, 1)

	world_raycast_set_tl(noone)

	submit_batch()

	// Cloud colors and alpha use the shared vertex palette
	render_set_uniform(e_uniform.BLOCK_COLORS, render_fast_pass ? mc_res.block_colors_fast : mc_res.block_colors)

	if (render_fast_pass)
	{
		var result = render_world_sky_clouds_fast();
		submit_batch()
		return result
	}
	
	if (render_mode = e_render_mode.G_BUFFERS || (render_mode = e_render_mode.COLOR && render_color_combined))
		render_set_uniform(e_uniform.SSAO, 0)
	
	var res, twopass;
	res = res_eval(env_sky_clouds_tex)
	twopass = (render_mode != e_render_mode.G_BUFFERS || render_sun_combined)
	
	render_apply_res(res)
	
	// Shading
	render_set_uniform_int(e_uniform.IS_SKY, 1)
	render_set_uniform_color(e_uniform.BLEND_COLOR, env_sky_clouds_final, env_clouds_alpha)
	render_set_uniform_color(e_uniform.GLOW_COLOR, c_black, 1)
	render_set_uniform_int(e_uniform.GLOW_TEXTURE, 0)
	render_set_uniform(e_uniform.METALLIC, 0)
	render_set_uniform(e_uniform.ROUGHNESS, 1)
	render_set_uniform(e_uniform.EMISSIVE, 0)
	render_set_uniform(e_uniform.NORMAL_STRENGTH, 1)
	render_set_uniform(e_uniform.LIGHT_SPECULAR, 0)
	
	// Texture
	if (res.type = e_res_type.PACK)
		render_set_texture(res, res.clouds_texture)
	else
		render_set_texture(res, res.texture)
	
	render_set_material_textures_none()
	render_set_uniform_int(e_uniform.MATERIAL_FORMAT, e_material.FORMAT_NONE)
	
	// Disable fog
	if (!env_fog_show || !env_fog_sky)
		render_set_uniform(e_uniform.FOG_SHOW, 0)
	
	if (twopass)
	{
		// Only draw clouds' depth
		gpu_set_blendenable(false)
		gpu_set_colorwriteenable(false, false, false, false)
		
		for (var i = 0; i < array_length(env_sky_clouds_vbuffer_pos); i++)
			vbuffer_render(env_sky_clouds_vbuffer, env_sky_clouds_vbuffer_pos[i], point3D(0, 0, 90))

		// Re-draw clouds to the written depth
		gpu_set_colorwriteenable(true, true, true, true)
		gpu_set_blendenable(true)
		gpu_set_zwriteenable(false)
		gpu_set_zfunc(cmpfunc_equal)
	}
	
	var maskclouds = (render_mode = e_render_mode.COLOR && is_cpp() && render_mask_blend_is_supported());
	if (maskclouds)
		render_set_mask_blend(true, render_surface_mask, render_surface_fog, true)
	else if (render_mode = e_render_mode.SCENE_TEST)
		gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_zero, bm_inv_src_alpha)

	for (var i = 0; i < array_length(env_sky_clouds_vbuffer_pos); i++)
		vbuffer_render(env_sky_clouds_vbuffer, env_sky_clouds_vbuffer_pos[i], point3D(0, 0, 90))

	if (maskclouds)
		render_set_mask_blend(true, render_surface_mask, render_surface_fog)
	else if (render_mode = e_render_mode.SCENE_TEST)
		gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_one, bm_inv_src_alpha)
	
	if (twopass)
	{
		// Restore z draw
		gpu_set_zfunc(cmpfunc_lessequal)
		gpu_set_zwriteenable(true)
	}
	
	// Reset
	submit_batch()
	render_set_uniform_int(e_uniform.IS_SKY, 0)
	render_set_uniform(e_uniform.LIGHT_SPECULAR, render_light_specular_strength)
	
	if (!env_fog_show || !env_fog_sky)
		render_set_uniform(e_uniform.FOG_SHOW, app.env_fog_show)
}

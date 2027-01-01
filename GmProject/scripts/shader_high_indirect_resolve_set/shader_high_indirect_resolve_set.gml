/// @arg lastbounce

function shader_high_indirect_resolve_set(lastbounce)
{
	texture_set_stage(sampler_handle[e_sampler.MASK], surface_get_texture(render_surface_mask))
	gpu_set_texrepeat_ext(sampler_handle[e_sampler.MASK], false)

	texture_set_stage(sampler_handle[e_sampler.DEPTH_BUFFER], surface_get_texture(render_surface_depth))
	gpu_set_texrepeat_ext(sampler_handle[e_sampler.DEPTH_BUFFER], false)
	
	texture_set_stage(sampler_handle[e_sampler.NORMAL_BUFFER], surface_get_texture(render_surface_normal))
	gpu_set_texrepeat_ext(sampler_handle[e_sampler.NORMAL_BUFFER], false)
	
	texture_set_stage(sampler_handle[e_sampler.MATERIAL_BUFFER], surface_get_texture(render_surface_material))
	gpu_set_texrepeat_ext(sampler_handle[e_sampler.MATERIAL_BUFFER], false)
	
	texture_set_stage(sampler_handle[e_sampler.SOURCE_BUFFER], surface_get_texture(render_surface_hdr[0]))
	gpu_set_texrepeat_ext(sampler_handle[e_sampler.SOURCE_BUFFER], false)
	
	var ww, hh, radius;
	ww = surface_get_width(render_surface_indirect_raydata)
	hh = surface_get_height(render_surface_indirect_raydata)
	
	// Always share light between neighboring rays, starting wider at full resolution
	radius = 1.5
	if (ww = render_width && hh = render_height)
		radius = max(radius, 1 + min(app.project_render_indirect_blur_radius, 1) / (1 + render_sample_current / 128))
	
	render_set_uniform_vec2(e_uniform.RAY_DATA_SIZE, ww, hh)
	render_set_uniform(e_uniform.RADIUS, radius)
	render_set_uniform(e_uniform.BLUR_SIZE, lastbounce ? app.project_render_indirect_blur_radius : 0)
	render_set_uniform(e_uniform.NEAR, depth_near)
	render_set_uniform(e_uniform.FAR, depth_far)
	render_set_uniform(e_uniform.PROJ_MATRIX_INV, matrix_inverse_ext(proj_matrix))
	render_set_uniform(e_uniform.STRENGTH, lastbounce ? app.project_render_indirect_strength : 1) // Avoid compounding with each bounce
	render_set_uniform_int(e_uniform.SAMPLE_AMOUNT, array_length(render_raytrace_kernel) / 2)
	render_set_uniform(e_uniform.SAMPLES, render_raytrace_kernel)
}

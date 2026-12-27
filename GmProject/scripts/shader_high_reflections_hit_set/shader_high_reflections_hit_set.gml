function shader_high_reflections_hit_set()
{
	texture_set_stage(sampler_handle[e_sampler.DEPTH_BUFFER], surface_get_texture(render_surface_depth))
	texture_set_stage(sampler_handle[e_sampler.NORMAL_BUFFER], surface_get_texture(render_surface_normal))
	texture_set_stage(sampler_handle[e_sampler.MATERIAL_BUFFER], surface_get_texture(render_surface_material))
	shader_bind_sample_noise()
	
	render_set_uniform(e_uniform.PRECISION, app.project_render_reflections_precision)
	render_set_uniform(e_uniform.THICKNESS, app.project_render_reflections_thickness)
	render_set_uniform(e_uniform.RAY_DISTANCE, min(3000, depth_far))
	
	render_set_uniform(e_uniform.NEAR, depth_near)
	render_set_uniform(e_uniform.FAR, depth_far)
	render_set_uniform(e_uniform.PROJ_MATRIX, proj_matrix)
	render_set_uniform(e_uniform.PROJ_MATRIX_INV, matrix_inverse_ext(proj_matrix))
	render_set_uniform_vec2(e_uniform.SCREEN_SIZE, render_width, render_height)
	shader_high_fog_fallback_set()
}

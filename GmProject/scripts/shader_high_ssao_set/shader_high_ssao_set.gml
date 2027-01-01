/// @arg width
/// @arg height

function shader_high_ssao_set(wid, hei)
{
	texture_set_stage(sampler_handle[e_sampler.DEPTH_BUFFER], surface_get_texture(render_surface_depth))
	texture_set_stage(sampler_handle[e_sampler.NORMAL_BUFFER], surface_get_texture(render_surface_normal))
	texture_set_stage(sampler_handle[e_sampler.MATERIAL_BUFFER], surface_get_texture(render_surface_material))
	gpu_set_texrepeat_ext(sampler_handle[e_sampler.DEPTH_BUFFER], false)
	gpu_set_texrepeat_ext(sampler_handle[e_sampler.NORMAL_BUFFER], false)
	gpu_set_texrepeat_ext(sampler_handle[e_sampler.MATERIAL_BUFFER], false)
	shader_bind_sample_noise()
	
	render_set_uniform(e_uniform.NEAR, depth_near)
	render_set_uniform(e_uniform.FAR, depth_far)
	render_set_uniform(e_uniform.PROJ_MATRIX, proj_matrix)
	render_set_uniform(e_uniform.PROJ_MATRIX_INV, matrix_inverse_ext(proj_matrix))
	render_set_uniform_vec2(e_uniform.SCREEN_SIZE, wid, hei)
	
	render_set_uniform(e_uniform.KERNEL, render_ssao_kernel)
	render_set_uniform(e_uniform.RADIUS, app.project_render_ssao_radius)
	render_set_uniform(e_uniform.POWER, app.project_render_ssao_power)
	render_set_uniform_color(e_uniform.COLOR, app.project_render_ssao_color, 1)
}

function shader_high_motion_blur_set(motion)
{
	var depthsampler = sampler_handle[e_sampler.DEPTH_BUFFER];
	texture_set_stage(depthsampler, surface_get_texture(render_surface_depth))
	gpu_set_texfilter_ext(depthsampler, false)
	shader_bind_sample_noise()

	render_set_uniform(e_uniform.NEAR, depth_near)
	render_set_uniform(e_uniform.FAR, depth_far)
	render_set_uniform(e_uniform.PROJ_MATRIX_INV, matrix_inverse_ext(proj_matrix))
	render_set_uniform(e_uniform.PROJ_MATRIX, motion[0])
	render_set_uniform(e_uniform.STRENGTH, motion[1])
	render_set_uniform_int(e_uniform.SAMPLES, app.project_render_motion_blur_quality)
	render_set_uniform_vec2(e_uniform.SCREEN_SIZE, render_width, render_height)
}

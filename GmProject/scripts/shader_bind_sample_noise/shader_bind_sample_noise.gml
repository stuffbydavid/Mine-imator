function shader_bind_sample_noise()
{
	var stage = sampler_handle[e_sampler.NOISE_BUFFER];
	texture_set_stage(stage, surface_get_texture(render_sample_noise_texture))
	gpu_set_texrepeat_ext(stage, true)
	gpu_set_texfilter_ext(stage, false)
	
	render_set_uniform(e_uniform.NOISE_SIZE, render_sample_noise_size)
	render_set_uniform_vec3(e_uniform.NOISE_PHASE, render_sample_noise_phase[X], render_sample_noise_phase[Y], render_sample_noise_phase[Z])
}

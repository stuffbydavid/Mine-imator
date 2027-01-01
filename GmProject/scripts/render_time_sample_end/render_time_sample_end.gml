function render_time_sample_end(owner, center, state)
{
	timeline_marker = center

	if (state[3])
		render_time_sample_camera(render_camera)
	else
	{
		app_update_animate(true, state[1])
		env_fog_show = state[0]

		render_setup(render_target, render_camera, owner, render_width, render_height)
	}

	render_world_start()
	render_world_done()
	render_set_projection_ortho(0, 0, render_width, render_height, 0)
}

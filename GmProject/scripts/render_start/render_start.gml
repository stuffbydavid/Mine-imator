/// @arg target
/// @arg camera
/// @arg owner Viewport, camera texture, or export mode
/// @arg [width]
/// @arg [height]

function render_start(target, camera, owner, wid = null, hei = null)
{
	gpu_profile_frame(true)
	
	render_start_time = get_timer()
	render_start_surface_time = benchmark_surface_total_time
	render_world_count = 0

	render_prev_color = draw_get_color()
	render_prev_alpha = draw_get_alpha()
	draw_set_color(c_white)
	draw_set_alpha(1)

	render_setup(target, camera, owner, wid, hei)
}

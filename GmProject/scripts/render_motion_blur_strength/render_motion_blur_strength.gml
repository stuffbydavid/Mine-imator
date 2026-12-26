function render_motion_blur_strength(owner)
{
	if ((!render_use_samples && renderer_current != e_renderer.STANDARD) || render_pass ||
		place_build || timeline_move_obj != null || place_tl != null)
		return 0

	if (owner != view_main && owner != "movie" && owner != "image" &&
		(owner != view_second || !render_effects))
		return 0

	var scope = (render_camera != null ? render_camera : app);
	with (scope)
	{
		var effects = tl_camera_effects_get();

		if (camera_effect_enabled[e_cam_fx.MOTION_BLUR])
			return tl_value_clamp(e_value.CAM_FX_MOTION_BLUR_STRENGTH, effects[e_value.CAM_FX_MOTION_BLUR_STRENGTH])
	}

	return 0
}

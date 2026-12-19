function action_project_render_motion_blur_quality(value, add)
{
	action_project_render_preset_edit_locked()

	var settings, quality, nextquality;
	settings = render_preset_edit.renderer[e_renderer.STANDARD]
	quality = settings.motion_blur_quality
	nextquality = clamp(round(quality * add + value), motion_blur_quality_min, motion_blur_quality_max)

	if (!history_undo && !history_redo)
		history_set_var(action_project_render_motion_blur_quality, quality, nextquality, true)

	settings.motion_blur_quality = nextquality
	project_render_motion_blur_quality = nextquality
}

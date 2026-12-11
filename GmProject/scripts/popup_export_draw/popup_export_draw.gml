/// @desc Draws the image or movie export settings.

function popup_export_draw()
{
	var movie, prefix, sizekey, sizegroup;
	movie = (popup_current = popup_exportmovie)
	prefix = popup_current.name + "/"

	if (movie)
	{
		sizekey = prefix + "video_size"
		sizegroup = prefix + "videosizecustom"
	}
	else
	{
		sizekey = prefix + "image_size"
		sizegroup = prefix + "imagesizecustom"
	}

	// Renderer
	tab_control_togglebutton()
	togglebutton_add("render/renderer/quick", icons.CIRCLE_OUTLINE, e_renderer.QUICK, popup_current.renderer = e_renderer.QUICK, action_toolbar_export_renderer)
	togglebutton_add("render/renderer/standard", setting_theme.dark ? icons.SPHERE_SHADING_DARK : icons.SPHERE_SHADING, e_renderer.STANDARD, popup_current.renderer = e_renderer.STANDARD, action_toolbar_export_renderer)
	togglebutton_add("render/renderer/realistic", setting_theme.dark ? icons.SPHERE_MATERIAL_DARK : icons.SPHERE_MATERIAL, e_renderer.REALISTIC, popup_current.renderer = e_renderer.REALISTIC, action_toolbar_export_renderer)
	draw_label(text_get(prefix + "renderer"), dx, dy - 3, fa_left, fa_top, c_text_secondary, a_text_secondary, font_label)
	draw_togglebutton(prefix + "renderer", dx, dy + label_height + 8, true, false)
	tab_next()

	dy += 4

	// Movie performance warning
	if (movie && popup_current.renderer = e_renderer.REALISTIC)
	{
		var preset = render_preset_map[?project_render_preset[e_renderer.REALISTIC]];
		if (render_high_get_realistic_warning(preset))
			draw_tooltip_label(prefix + "performance_warning", icons.WARNING_TRIANGLE, e_toast.WARNING)
	}

	// Output size
	if (project_video_template = 0)
		content_text = text_get("project/video_size_custom")
	else
		content_text = text_get("project/video_size_template/" + project_video_template.name) + " (" + string(project_video_template.width) + "x" + string(project_video_template.height) + ")"

	tab_control_menu()
	draw_button_menu(sizekey, e_menu.LIST, dx, dy, dw, 24, project_video_template, content_text, action_project_video_template)
	tab_next()

	// Custom size
	if (project_video_template = 0)
	{
		textfield_group_add(sizekey + "_custom_width", project_video_width, 1280, action_project_video_width, X, popup_current.tbx_size_custom_width, null, 1, 1, surface_get_max_size())
		textfield_group_add(sizekey + "_custom_height", project_video_height, 720, action_project_video_height, X, popup_current.tbx_size_custom_height, null, 1, 1, surface_get_max_size())

		tab_control_textfield_group()
		draw_textfield_group(sizegroup, dx, dy, dw, 1, 1, no_limit, 1)
		tab_next()

		tab_control_switch()
		draw_switch(sizekey + "_custom_keep_aspect_ratio", dx, dy, project_video_keep_aspect_ratio, action_project_video_keep_aspect_ratio)
		tab_next()

		dy += 8
	}

	// Movie format and frame rate
	if (movie)
	{
		tab_control_menu()
		draw_button_menu(prefix + "format", e_menu.LIST, dx, dy, dw, 24, popup_current.format, text_get(prefix + "format/" + popup_current.format), action_toolbar_exportmovie_format)
		tab_next()

		if (popup_current.frame_rate = 0)
			content_text = text_get(prefix + "frame_rate/custom")
		else
			content_text = string(popup_current.frame_rate)

		tab_control_menu()
		draw_button_menu(prefix + "frame_rate", e_menu.LIST, dx, dy, dw, 24, popup_current.frame_rate, content_text, action_toolbar_exportmovie_frame_rate)
		tab_next()

		if (popup_current.frame_rate = 0)
		{
			tab_control_dragger()
			draw_dragger(prefix + "frames_per_second", dx, dy, dragger_width, popup_current.framespersecond, 1, 1, 120, 30, 1, popup_current.tbx_framespersecond, action_toolbar_exportmovie_framespersecond)
			tab_next()
		}
	}

	// Remove background for images and PNG sequences
	if (!movie || popup_current.format = "png")
	{
		tab_control_checkbox()
		draw_checkbox(prefix + "remove_background", dx, dy, popup_current.remove_background, action_toolbar_export_remove_background)
		tab_next()

		if (popup_current.remove_background)
		{
			var customblend = false;
			with (obj_timeline)
			{
				if (blend_mode != "normal")
				{
					customblend = true
					break
				}
			}

			if (customblend)
				draw_tooltip_label(prefix + "blend_mode_warning", icons.WARNING_TRIANGLE, e_toast.WARNING)
		}
	}
	else
	{
		// Include audio in movie files
		tab_control_checkbox()
		draw_checkbox(prefix + "include_audio", dx, dy, popup_current.include_audio, action_toolbar_exportmovie_include_audio)
		tab_next()
	}

	// Include hidden
	tab_control_checkbox()
	draw_checkbox(prefix + "include_hidden", dx, dy, popup_current.include_hidden, action_toolbar_export_include_hidden)
	tab_next()

	// Watermark
	tab_control_checkbox()
	draw_checkbox(prefix + "watermark", dx, dy, popup_current.watermark, action_toolbar_export_watermark)
	tab_next()

	dy += 4
}

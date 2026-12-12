function view_draw(view)
{
	if (!view.show)
		return 0
	
	var cam, camname;
	var captionx, captiony, captionw, captionh;
	var boxx, boxy, boxw, boxh;
	var padding, dx, dy;
	var location, split, mouseonresizesplit, mouseonresizehor, mouseonresizever;
	
	mouseonresizesplit = false
	mouseonresizehor = false
	mouseonresizever = false
	
	if (view = view_main && view_second.show && view_main.renderer = e_renderer.REALISTIC && view_second.renderer = e_renderer.REALISTIC)
		view_main.renderer = e_renderer.STANDARD
	
	// Calculate box
	if (window_get_current() = e_window.VIEW_SECOND)
	{
		boxx = 0
		boxy = 0
		boxw = window_width
		boxh = window_height
		location = "full"
		mouseon = true
	}
	else
	{
		if (view = view_second && window_exists(e_window.VIEW_SECOND))
			return 0
		
		boxx = view_area_x
		boxy = view_area_y
		boxw = view_area_width
		boxh = view_area_height
		mouseonresizesplit = false
		mouseonresizehor = false
		mouseonresizever = false
		location = view.location
		split = view_split
	
		if (view = view_second)
			split = 1-split
		else if (!view_second.show || window_exists(e_window.VIEW_SECOND))
			location = "full"
	
		view.location_last = location
		
		switch (location)
		{	
			case "top":
			{
				boxh -= view_area_height * split
				mouseonresizesplit = app_mouse_box(boxx, boxy + boxh - 4, boxw, 8)
				break
			}
			
			case "right":
			{
				boxx += view_area_width * split
				boxw -= view_area_width * split
				mouseonresizesplit = app_mouse_box(boxx, boxy, 8, boxh)
				break
			}
			
			case "bottom":
			{
				boxy += view_area_height * split
				boxh -= view_area_height * split
				mouseonresizesplit = app_mouse_box(boxx, boxy, boxw, 8)
				break
			}
			
			case "left":
			{
				boxw -= view_area_width * split
				mouseonresizesplit = app_mouse_box(boxx + boxw - 4, boxy, 8, boxh)
				break
			}
			
			case "right_top":
			{
				boxw = min(view_area_width, view.width)
				boxh = min(view_area_height, view.height)
				boxx += view_area_width - boxw
				mouseonresizehor = app_mouse_box(boxx, boxy, 8, boxh)
				mouseonresizever = app_mouse_box(boxx, boxy + boxh - 4, boxw, 8)
				break
			}
			
			case "right_bottom":
			{
				boxw = min(view_area_width, view.width)
				boxh = min(view_area_height, view.height)
				boxx += view_area_width - boxw
				boxy += view_area_height - boxh
				mouseonresizehor = app_mouse_box(boxx, boxy, 8, boxh)
				mouseonresizever = app_mouse_box(boxx, boxy, boxw, 8)
				break
			}
			
			case "left_bottom":
			{
				boxw = min(view_area_width, view.width)
				boxh = min(view_area_height, view.height)
				boxy += view_area_height - boxh
				mouseonresizehor = app_mouse_box(boxx + boxw - 4, boxy, 8, boxh)
				mouseonresizever = app_mouse_box(boxx, boxy, boxw, 8)
				break
			}
			
			case "left_top":
			{
				boxw = min(view_area_width, view.width)
				boxh = min(view_area_height, view.height)
				mouseonresizehor = app_mouse_box(boxx + boxw - 4, boxy, 8, boxh)
				mouseonresizever = app_mouse_box(boxx, boxy + boxh - 4, boxw, 8)
				break
			}
		}
		
		if (popup_mouseon)
		{
			mouseonresizehor = false
			mouseonresizever = false
			mouseonresizesplit = false
		}
		
		boxx = floor(boxx)
		boxy = floor(boxy)
		boxw = ceil(boxw)
		boxh = ceil(boxh)
		
		if (boxw < 1 || boxh < 1)
			return 0
	}
	
	content_x = boxx
	content_y = boxy
	content_width = boxw
	content_height = boxh
	content_mouseon = (view.mouseon && !popup_mouseon)
	
	if (window_busy = "view/move" && view = view_second)
	{
		boxx = mouse_x - view_move_x
		boxy = mouse_y - view_move_y
	
		content_x = boxx
		content_y = boxy
		
		draw_set_alpha(1)
	}
	
	if (view = view_second)
		draw_dropshadow(boxx, boxy, boxw, boxh, c_black, 1)
	
	draw_box(boxx, boxy, boxw, boxh, false, c_level_middle, 1)
	
	// Set camera to use
	
	// View camera doesn't exist, set to active camera
	if (view.camera != view_camera_work && view.camera != view_camera_active && !instance_exists(view.camera))
		view.camera = view_camera_active
	
	cam = view.camera
	if (cam = view_camera_active)
		cam = timeline_camera
	
	// Caption
	padding = 4
	captionx = boxx + 12
	captiony = boxy + padding
	captionw = boxw
	captionh = 32
	
	clip_begin(boxx, boxy, boxw, 32)
	
	// Buttons
	dw = 24
	dh = 24
	dx = boxx + boxw - (dw + padding)
	dy = boxy + padding
	
	microani_prefix = string(view)
	
	if (view = view_main && view_second.show && !window_exists(e_window.VIEW_SECOND) && window_busy != "view/move")
	{
		if (view_second.location = "left_top")
			captionx += view_second.width
		
		if (view_second.location = "right_top")
			dx -= view_second.width
		
		if (view_second.location = "left_top" || view_second.location = "right_top")
			captionw -= view_second.width
	}
	
	if (view = view_second)
	{
		if (window_get_current() != e_window.VIEW_SECOND)
		{
			// Close view
			if (draw_button_icon("view/close", dx, dy, dw, dh, false, icons.CLOSE, null, false, "view/close"))
				view.show = false
			
			dx -= dw + padding
			
			// Pop out
			if (draw_button_icon("view/popout", dx, dy, dw, dh, false, icons.EXTERNAL, null, false, "view/pop_out"))
				window_create(e_window.VIEW_SECOND, boxx, boxy, boxw, boxh)

			dx -= dw + padding

			// Drag handle
			var draghover, dragactive;
			draghover = (content_mouseon && app_mouse_box(dx, dy, dw, dh) && !mouseonresizehor && !mouseonresizever && !mouseonresizesplit)
			
			if (draghover)
			{
				tip_set(text_get("view/move"), dx, dy, dw, dh)
				
				if (mouse_left_pressed)
					window_busy = "view/click_drag"
			}
			
			dragactive = (draghover || window_busy = "view/click_drag" || window_busy = "view/move")
			if (dragactive)
				mouse_cursor = cr_size_all
			
			draw_image(spr_icons, icons.DRAGGER, dx + dw/2, dy + dh/2, 1, 1, dragactive ? c_text_secondary : c_text_tertiary, dragactive ? a_text_secondary : a_text_tertiary)
		}
		else
		{
			// Pop back
			if (draw_button_icon("view/popout", dx, dy, dw, dh, false, icons.INTERNAL, null, false, "view/pop_in"))
			{
				window_close(e_window.VIEW_SECOND)
				view.location = view.location_last
				view.show = true
			}
		}
	}
	else
	{
		// Close/hide second view
		tip_set_keybind(e_keybind.SECONDARY_VIEW)
		if (draw_button_icon("view/second", dx, dy, dw, dh, view_second.show, icons.VIEWPORT_SECONDARY, null, false, view_second.show ? "view/second_disable" : "view/second_enable"))
			action_setting_secondary_view()
	}
	
	dx -= padding
	draw_divide_vertical(dx, dy, dh)
	
	// Render settings
	if (view = view_main)
	{
		dx -= dw + padding
		if (draw_button_icon("view/render_settings", dx, dy, dw, dh, renderer_settings.show, icons.CAMERA_PHOTO_SETTINGS, null, false, "view/render_settings"))
			tab_toggle(renderer_settings, true)
	}

	// Quality settings
	dx -= padding
	if (setting_advanced_mode)
	{
		dx -= 16

		if (draw_button_icon("view/qualitysettings", dx, dy, 16, 24, settings_menu_name = (string(view) + "view/qualitysettings"), icons.CHEVRON_DOWN_TINY))
		{
			menu_settings_set(dx, dy, (string(view) + "view/qualitysettings"), 24)
			settings_menu_view = view
			settings_menu_script = menu_quality_settings
		}

		if (settings_menu_name = (string(view) + "view/qualitysettings") && settings_menu_ani_type != "hide")
			current_microani.active.value = true
	}
	
	dx -= dw
	
	// "Realistic" renderer
	tip_set_keybind(e_keybind.RENDER_MODE)
	if (draw_button_icon("view/renderer/realistic", dx, dy, dw, dh, view.renderer = e_renderer.REALISTIC, setting_theme.dark ? icons.SPHERE_MATERIAL_DARK : icons.SPHERE_MATERIAL, null, false, "view/renderer/realistic"))
	{
		if (trial_version)
		{
			popup_show(popup_upgrade)
			popup_upgrade.page = 2
		}
		else
		{
			view.renderer = e_renderer.REALISTIC
		
			if (view = view_main && view_second.renderer = e_renderer.REALISTIC)
				view_second.renderer = e_renderer.STANDARD
		
			if (view = view_second && view_main.renderer = e_renderer.REALISTIC)
				view_main.renderer = e_renderer.STANDARD
		}
	}
	dx -= dw + padding
	
	// "Standard" renderer
	tip_set_keybind(e_keybind.RENDER_MODE)
	if (draw_button_icon("view/renderer/standard", dx, dy, dw, dh, view.renderer = e_renderer.STANDARD, setting_theme.dark ? icons.SPHERE_SHADING_DARK : icons.SPHERE_SHADING, null, false, "view/renderer/standard"))
		view.renderer = e_renderer.STANDARD
	dx -= dw + padding
	
	// "Quick" renderer
	if (draw_button_icon("view/renderer/quick", dx, dy, dw, dh, view.renderer = e_renderer.QUICK, icons.CIRCLE_OUTLINE, null, false, "view/renderer/quick"))
		view.renderer = e_renderer.QUICK

	// Divide
	dx -= padding
	draw_divide_vertical(dx, dy, dh)
	dx -= dw + padding

	// Fog
	if (draw_button_icon("view/fog", dx, dy, dw, dh, view.fog, icons.FOG, null, false, view.fog ? "view/fog_disable" : "view/fog_enable"))
	{
		view.fog = !view.fog
		render_samples = -1
	}
	dx -= dw + padding
	
	// Particles
	if (draw_button_icon("view/particles", dx, dy, dw, dh, view.particles, icons.FIREWORKS, null, false, view.particles ? "view/particles_disable" : "view/particles_enable"))
		view.particles = !view.particles
	
	// Effects
	if (view = view_second)
	{
		dx -= dw + padding
		
		if (draw_button_icon("view/effects", dx, dy, dw, dh, view.effects, icons.WAND, null, false, view.effects ? "view/effects_disable" : "view/effects_enable"))
		{
			view.effects = !view.effects
			render_samples = -1
		}
	}
	
	// Divide
	dx -= padding
	draw_divide_vertical(dx, dy, dh)
	dx -= 16 + padding
	
	// Grid
	if (draw_button_icon("view/grid/settings", dx, dy, 16, 24, settings_menu_name = (string(view) + "view/grid/settings"), icons.CHEVRON_DOWN_TINY))
	{
		menu_settings_set(dx, dy, (string(view) + "view/grid/settings"), 24)
		settings_menu_view = view
		settings_menu_script = menu_grid_settings
	}
	
	if (settings_menu_name = (string(view) + "view/grid/settings") && settings_menu_ani_type != "hide")
		current_microani.active.value = true
	dx -= dw
	
	if (draw_button_icon("view/grid", dx, dy, dw, dh, view.grid, icons.GRID, null, false, view.grid ? "view/grid_disable" : "view/grid_enable"))
		view.grid = !view.grid
	
	// Aspect ratio
	dx -= dw + padding
	if (draw_button_icon("view/aspectratio", dx, dy, dw, dh, view.aspect_ratio, icons.LETTERBOX, null, false, view.aspect_ratio ? "view/aspect_ratio_disable" : "view/aspect_ratio_enable"))
		view.aspect_ratio = !view.aspect_ratio
	
	// Overlay settings
	dx -= 16 + padding
	
	if (draw_button_icon("view/overlay/settings", dx, dy, 16, 24, settings_menu_name = (string(view) + "view/overlay/settings"), icons.CHEVRON_DOWN_TINY))
	{
		menu_settings_set(dx, dy, (string(view) + "view/overlay/settings"), 24)
		settings_menu_view = view
		settings_menu_script = menu_overlay_settings
	}
	
	if (settings_menu_name = (string(view) + "view/overlay/settings") && settings_menu_ani_type != "hide")
		current_microani.active.value = true
	
	// Overlays
	dx -= dw
	if (draw_button_icon("view/overlays", dx, dy, dw, dh, view.gizmos, icons.OVERLAYS, null, false, view.gizmos ? "view/overlays_disable" : "view/overlays_enable"))
		view.gizmos = !view.gizmos

	// Transparent background
	dx -= dw + padding
	if (draw_button_icon("view/transparentbackground", dx, dy, dw, dh, view.transparent_background, icons.TEXTURE, null, false, view.transparent_background ? "view/transparent_background_disable" : "view/transparent_background_enable"))
	{
		view.transparent_background = !view.transparent_background
		render_samples = -1
	}
	
	// Snap settings
	if (view = view_main)
	{
		dx -= padding
		draw_divide_vertical(dx, dy, dh)
		dx -= 16 + padding
		
		if (draw_button_icon("view/snap/settings", dx, dy, 16, 24, settings_menu_name = (string(view) + "view/snap/settings"), icons.CHEVRON_DOWN_TINY))
		{
			menu_settings_set(dx, dy, (string(view) + "view/snap/settings"), 24)
			settings_menu_view = view
			settings_menu_script = menu_snap_settings
		}
		
		if (settings_menu_name = (string(view) + "view/snap/settings") && settings_menu_ani_type != "hide")
			current_microani.active.value = true
		dx -= dw
		
		tip_set_keybind(e_keybind.SNAP)
		if (draw_button_icon("view/snap", dx, dy, dw, dh, setting_snap, icons.MAGNET, null, false, setting_snap ? "view/snap/disable" : "view/snap/enable"))
			setting_snap = !setting_snap
	}
	
	// Camera name
	var listname, menuactive, camwid, transformwid;
	listname = (view = view_main ? "view/camera/main" : "view/camera/second")
	menuactive = false
	
	with (obj_menu)
	{
		if (menu_name = listname)
		{
			menuactive = true
			break
		}
	}
	
	if (view.camera = view_camera_work && cam = view_camera_work)
		camname = text_get("view/work_camera")
	else if (view.camera = view_camera_active)
		camname = text_get("view/active_camera", (cam = view_camera_work ? text_get("view/work_camera") : string_remove_newline(cam.display_name)))
	else
		camname = cam.display_name
	
	camwid = dx - captionx
	transformwid = 0
	draw_set_font(font_value)

	if (view = view_main)
	{
		transformwid = text_max_width("view/transform_space/gimbal", "view/transform_space/local", "view/transform_space/global") + 34
		if (camwid >= 56 + dw + padding + transformwid + 8)
			camwid -= dw + padding + transformwid + 8
		else
			transformwid = 0
	}

	if (camwid >= 56)
	{
		camwid = min(string_width(camname) + 34, camwid - dw - padding)

		// Draw transformation space before the expanding camera picker
		if (transformwid > 0)
		{
			var transformx = captionx + dw + padding + camwid + 8;
			draw_image(spr_icons, icons.TRANSFORM_SPACE, transformx + 4, dy + dh/2, 1, 1, c_text_secondary, a_text_secondary)
			transformx += dw + padding

			draw_set_font(font_value)
			draw_button_menu("view/transform_space", e_menu.LIST_SEAMLESS, transformx - 8, dy, transformwid, 24, transform_space, text_get("view/transform_space/" + transform_space_name_list[|transform_space]), action_view_transform_space)
			current_microani.fade.value = 1

			tip_set_keybind(e_keybind.TRANSFORM_SPACE)
			tip_set(text_get("view/set_transform_space"), transformx - dw - padding - 8, dy, transformwid + dw + padding, dh)
		}

		draw_image(spr_icons, icons.CAMERA, captionx + 4, dy + dh/2, 1, 1, c_text_secondary, a_text_secondary)
		captionx += dw + padding

		draw_set_font(font_value)
		if (draw_button_menu(listname, e_menu.LIST_SEAMLESS, captionx - 8, dy, camwid, 24, view.camera, camname, action_view_camera))
			settings_menu_view = view

		current_microani.fade.value = 1
		tip_set(text_get("view/set_camera"), captionx - dw - padding - 8, dy, camwid + dw + padding, dh)
		captionx += camwid + 8
	}

	view_second.title = camname
	
	/*
	if (draw_button_icon("view/camera", captionx, dy, 16, 24, settings_menu_name = listname, icons.CHEVRON_DOWN_TINY))
	{
		settings_menu_view = view
		menu_settings_set(captionx, dy, listname, 24)
		settings_menu_script = null//menu_quality_settings
	}
	*/
	
	//draw_label(string_limit(camname, dx - captionx), captionx + 24, boxy + floor(captionh/2), fa_left, fa_middle, c_text_main, a_text_main, font_value)
	
	microani_prefix = ""
	clip_end()
	
	// Screen
	content_x = boxx
	content_y = boxy + captionh
	content_width = boxw
	content_height = boxh - captionh
	content_mouseon = false
	
	if (location != "full" && location != "top" && location != "bottom")
	{
		if (!string_contains(location, "left"))
		{
			content_x += 3
			content_width -= 3
		}
		
		if (!string_contains(location, "right"))
			content_width -= 3
		
		if (location = "right_top" || location = "left_top")
			content_height -= 3
	}
	
	if (content_width > 0 && content_height > 0)
	{
		// Draw background
		draw_box(content_x, content_y, content_width, content_height, false, c_black, 1)
		draw_outline(content_x, content_y, content_width, content_height, 1, c_border, a_border, false)
		
		// Match aspect ratio
		if (view.aspect_ratio)
		{
			var wid, hei, scale;
			
			if (cam && !cam.value[e_value.CAM_SIZE_USE_PROJECT])
			{
				wid = cam.value[e_value.CAM_WIDTH]
				hei = cam.value[e_value.CAM_HEIGHT]
			}
			else
			{
				wid = project_video_width
				hei = project_video_height
			}
			
			if (wid / hei < content_width / content_height)
			{
				scale = content_height / hei
				content_x += (content_width - scale * wid) / 2
				content_width = wid * scale
			}
			else
			{
				scale = content_width / wid
				content_y += (content_height - scale * hei) / 2
				content_height = hei * scale
			}
		}
		
		// Content
		content_x = floor(content_x)
		content_y = floor(content_y)
		content_width = ceil(content_width)
		content_height = ceil(content_height)
		content_mouseon = false
		view.overlay_mouseon = (view.toolbar_mouseon || view.navgizmo_mouseon || view.hotbar_mouseon)
		
		var viewbusy;
		viewbusy = (window_busy = "pick_depth") ? window_busy : place_busy
		if ((place_tl != null || place_build) && window_focus = string(view) && string_pos("view", window_busy) = 1)
			viewbusy = window_busy

		if (place_build && view.overlay_mouseon)
		{
			if (build_box_render != null)
			{
				build_box_render = null
				view_changed(view)
			}
			
			place_pos = null
			place_view_pos = null
			place_target_tl = null
		}

		// Allow camera dragging over the navigation gizmo
		if (!view.toolbar_mouseon && !view.hotbar_mouseon && !popup_mouseon && !toast_mouseon && !context_menu_mouseon)
			content_mouseon = (app_mouse_box(content_x, content_y, content_width, content_height, viewbusy) && view.mouseon)
		
		if (content_mouseon)
		{
			if (place_build && cam = null)
				shortcut_bar_state = "viewport/build"
			else
				shortcut_bar_state = "viewport" + (cam = null ? "" : "/camera")
		}
		
		view_update(view, cam)

		// Background checkboard
		if (view.transparent_background)
		{
			var size = 16;
			draw_box(content_x, content_y, content_width, content_height, false, c_level_middle, 1)
			for (var yy = 0; yy < content_height; yy += size)
			{
				for (var xx = 0; xx < content_width; xx += size)
				{
					if (((xx / size) + (yy / size)) mod 2 = 0)
						draw_box(content_x + xx, content_y + yy,
							min(size, content_width - xx), min(size, content_height - yy),
							false, c_level_top, 1)
				}
			}
		}
		
		if (view.transparent_background)
			gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha)
		
		draw_surface_size(view.surface, content_x, content_y, content_width, content_height)
		
		if (view.transparent_background)
			gpu_set_blendmode(bm_normal)
		
		// Preview watermark
		if ((settings.show && settings.program.show && setting_watermark_custom && collapse_map[?"settings/watermark"]) ||
			(popup_current && popup_current.name = "export_movie" && popup_exportmovie.watermark) ||
			(popup_current && popup_current.name = "export_image" && popup_exportimage.watermark))
		{
			render_watermark_image(content_x, content_y, content_width, content_height)
		}

		if (!place_build && surface_exists(view.surface_gizmos))
		{
			gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha)
			draw_surface_size(view.surface_gizmos, content_x, content_y, content_width, content_height)
			gpu_set_blendmode(bm_normal)
		}
		
		if (view.grid)
		{
			var cellwid, cellhei;
			cellwid = content_width / project_grid_columns
			cellhei = content_height / project_grid_rows
			
			for (var i = 1; i < project_grid_columns; i++)
			{
				draw_line_ext(content_x + cellwid * i - 1, content_y, content_x + cellwid * i - 1, content_y + content_height, c_white, 1)
				draw_line_ext(content_x + cellwid * i + 1, content_y, content_x + cellwid * i + 1, content_y + content_height, c_white, 1)
			}
			
			for (var i = 1; i < project_grid_rows; i++)
			{
				draw_line_ext(content_x, content_y + cellhei * i - 1, content_x + content_width, content_y + cellhei * i - 1, c_white, 1)
				draw_line_ext(content_x, content_y + cellhei * i + 1, content_x + content_width, content_y + cellhei * i + 1, c_white, 1)
			}
		}
				
		view_pick_depth(view, cam)
		view_place(view)
	}
	
	// Revert content size for overlays
	content_x = boxx
	content_y = boxy + captionh
	content_width = boxw
	content_height = boxh - captionh
	
	// Toolbar
	if (view = view_main)
	{
		// Workbench
		var benchx, benchy, benchscale, benchrot, benchempty;
		benchx = boxx + 3
		benchy = boxy + captionh + 8

		if (view_second.show && view_second.location = "left_top" && !window_exists(e_window.VIEW_SECOND) && window_busy != "view/move")
			benchx += min(view_area_width, view_second.width)

		benchscale = bench_click_ani
		benchrot = sin(bench_rotate_ani * pi * 5) * (1 - abs(bench_rotate_ani * 2 - 1)) * 10
		benchempty = (instance_number(obj_timeline) = 0 && instance_number(obj_template) = 0)
		
		bench_x = benchx + 86 + 8
		bench_y = benchy
		
		if (benchrot <> 0 || benchscale < 1)
			gpu_set_tex_filter(true)
		
		draw_image(spr_bench, 0, benchx + 43, benchy + 43, benchscale, benchscale, null, bench_hover_ani, benchrot)

		with (obj_note)
			draw_image(spr_note, 2, x, y, note_scale, note_scale, note_color, note_alpha, note_angle)
		
		if (benchrot <> 0 || benchscale < 1)
			gpu_set_tex_filter(false)
		
		if (bench_open)
			bench_show()
		
		if (popup_current = null && bench_rotate_ani = 0 && benchempty && bench_show_ani = 0 && bench_show_ani_type = "")
			bench_rotate_ani = 1
		
		// Set animation
		if (view_main.mouseon && app_mouse_box(benchx, benchy, 86, 86, place_busy) && popup_current = null && !toast_mouseon && !context_menu_mouseon && !(view_second.show && view_second.mouseon))
		{
			mouse_cursor = cr_handpoint
			bench_button_hover = true
			if (place_build)
				place_content_mouseon = "bench"
			
			bench_hover_ani_goal = 1
			
			if (bench_rotate_ani = 0)
				bench_rotate_ani = 1
			
			if (mouse_left)
			{
				bench_click_ani_goal = .9
				bench_rotate_ani = 0
				bench_hover_ani_goal = .5
			}
			else
				bench_click_ani_goal = 1
			
			tip_force_right = true
			tip_set(text_get("view/bench_tip"), benchx, benchy, 86, 86, false)
			tip_force_right = false
			
			if (mouse_left_pressed)
			{
				if (place_build)
					app_place_stop(false, false)
				bench_open = true
			}
		}
		else
		{
			// Match alpha with toolbar if mouse is nearby
			if (view.toolbar_alpha_goal = 1)
				bench_hover_ani_goal = view.toolbar_alpha_goal
			else
				bench_hover_ani_goal = .5
			
			// Set bench to full alpha if no objects are present
			if (benchempty)
				bench_hover_ani_goal = 1
			else if (popup_current = null)
				bench_rotate_ani = 0
			
			bench_click_ani_goal = 1
			
			bench_button_hover = false
		}
		
		// Set animation state is bench is open
		if (window_busy = "bench" || bench_show_ani = 1)
		{
			bench_hover_ani_goal = .5
			bench_click_ani_goal = .9
		}
		
		// Update workbench animation
		bench_hover_ani += (bench_hover_ani_goal - bench_hover_ani) / max(1, 4 / delta)
		bench_click_ani += (bench_click_ani_goal - bench_click_ani) / max(1, 2 / delta)
		bench_rotate_ani = max(0, bench_rotate_ani - 0.01 * delta)
		
		// Draw toolbar
		view_toolbar_draw(view)
		
		// Navigation gizmo
		view_navgizmo_draw(view)
		
		// Build hotbar
		view_build_hotbar_draw(view)
	}
	
	// Moving / Resizing
	if (view = view_second && window_get_current() != e_window.VIEW_SECOND) 
	{
		if (view.mouseon && (mouse_cursor = cr_default || content_mouseon))
		{
			if (mouseonresizehor && mouseonresizever) // Both
			{
				if (view.location = "right_top" || view.location = "left_bottom")
					mouse_cursor = cr_size_nesw
				else
					mouse_cursor = cr_size_nwse
				
				if (mouse_left_pressed)
				{
					window_busy = "view/resize_both"
					view_resize_width = view.width
					view_resize_height = view.height
				}
			}
			else if (mouseonresizehor) // Horizontal
			{
				mouse_cursor = cr_size_we
				if (mouse_left_pressed)
				{
					window_busy = "view/resize_hor"
					view_resize_width = view.width
				}
			}
			else if (mouseonresizever) // Vertical
			{
				mouse_cursor = cr_size_ns
				if (mouse_left_pressed)
				{
					window_busy = "view/resize_ver"
					view_resize_height = view.height
				}
			}
			else if (app_mouse_box(boxx, boxy, boxw, captionh) && !popup_mouseon && mouse_left_pressed)
				window_busy = "view/click_caption"
		}
		
		if (window_busy = "view/click_drag" || window_busy = "view/click_caption")
		{
			if (mouse_move > (window_busy = "view/click_drag" ? 0 : 10))
			{
				view_main.location = "full"
				window_busy = "view/move"
				view_move_x = mouse_click_x - boxx
				view_move_y = mouse_click_y - boxy
				view_glow_ani = 0
				view_glow_location_prev = ""
			}
			else if (!mouse_left)
				window_busy = ""
		}
		
		if (window_busy = "view/move")
		{
			var mouselocation = "";
			
			// Find new location
			if (mouse_x < view_area_x + view_area_width * 0.3)
				mouselocation = "left"
			
			if (mouse_x > view_area_x + view_area_width * 0.7)
				mouselocation = "right"
			
			if (mouse_y < view_area_y + view_area_height * 0.3)
				mouselocation += "_top"
			
			else if (mouse_y >= view_area_y + view_area_height * 0.7)
				mouselocation += "_bottom"
			
			if (mouselocation = "_top")
				mouselocation = "top"
			
			if (mouselocation = "_bottom")
				mouselocation = "bottom"
			
			view_glow_left_top = false
			view_glow_top = false
			view_glow_right_top = false
			view_glow_right = false
			view_glow_right_bottom = false
			view_glow_bottom = false
			view_glow_left_bottom = false
			view_glow_left = false
			
			switch (mouselocation)
			{
				case "left_top":	 view_glow_left_top = true; break
				case "top":			 view_glow_top = true; break
				case "right_top":	 view_glow_right_top = true; break
				case "right":		 view_glow_right = true; break
				case "right_bottom": view_glow_right_bottom = true; break
				case "bottom":		 view_glow_bottom = true; break
				case "left_bottom":  view_glow_left_bottom = true; break
				case "left":		 view_glow_left = true; break
			}
			
			if (view_glow_location_prev != mouselocation)
				view_glow_ani = 0
			
			view_glow_location_prev = mouselocation
			
			if (!mouse_left)
			{
				if (mouselocation != "")
					view.location = mouselocation
				else // Create window
					window_create(e_window.VIEW_SECOND, boxx, boxy, boxw, boxh)
				
				// Set main view
				switch (view.location)
				{
					case "top":		view_main.location = "bottom"; break
					case "bottom":  view_main.location = "top"; break
					case "right":	view_main.location = "left"; break
					case "left":	view_main.location = "right"; break
					default:		view_main.location = "full"; break
				}
				
				window_busy = ""
			}
		}
	}
	else if (window_busy = "view/move")
	{
		view_glow_ani += test_reduced_motion(1, (0.035 * delta))
		view_glow_ani = clamp(view_glow_ani, 0, 1)
		
		var ani = ceil((view_glow_ani - 16) + (16 * ease("easeoutcirc", view_glow_ani)));
		
		// Draw glow
		if (view_glow_left_top)
			draw_box(view_area_x, view_area_y, view_second.width + ani, view_second.height + ani, false, c_accent, glow_alpha)
		
		if (view_glow_top)
			draw_box(view_area_x, view_area_y, view_area_width, (view_area_height * split) + ani, false, c_accent, glow_alpha)
		
		if (view_glow_right_top)
			draw_box(view_area_x + view_area_width - (view_second.width + ani), view_area_y, view_second.width + ani, view_second.height + ani, false, c_accent, glow_alpha)
		
		if (view_glow_right)
			draw_box(view_area_x + view_area_width - (view_area_width * split) - ani, view_area_y, (view_area_width * split) + 8, view_area_height, false, c_accent, glow_alpha)
		
		if (view_glow_right_bottom)
			draw_box(view_area_x + view_area_width - view_second.width - ani, view_area_y + view_area_height - view_second.height - ani, view_second.width + 8, view_second.height + 8, false, c_accent, glow_alpha)
		
		if (view_glow_bottom)
			draw_box(view_area_x, view_area_y + view_area_height - (view_area_height * split) - ani, view_area_width, (view_area_height * split) + 8, false, c_accent, glow_alpha)
		
		if (view_glow_left_bottom)
			draw_box(view_area_x, view_area_y + view_area_height - view_second.height - ani, view_second.width + ani, view_second.height + 8, false, c_accent, glow_alpha)
		
		if (view_glow_left)
			draw_box(view_area_x, view_area_y, (view_area_width * split) + ani, view_area_height, false, c_accent, glow_alpha)
	}
	
	// Resizing split
	if (mouseonresizesplit && (mouse_cursor = cr_default || content_mouseon))
	{
		var mouselocation = "";
		
		if (view.location = "right" || view.location = "left")
		{
			mouse_cursor = cr_size_we
			mouselocation = "hor"
		}
		else
		{
			mouse_cursor = cr_size_ns
			mouselocation = "ver"
		}
		
		if (mouse_left_pressed)
			window_busy = "view/resize_split_" + mouselocation
	}
	
	// Resize guide
	if (view = view_second)
	{
		var linetop, linebottom, lineleft, lineright;
		linetop = false
		linebottom = false
		lineleft = false
		lineright = false
		
		if (location = "top" && (mouseonresizesplit || window_busy = "view/resize_split_ver"))
			linetop = true
		
		if (location = "bottom" && (mouseonresizesplit || window_busy = "view/resize_split_ver"))
			linebottom = true
		
		if (location = "left" && (mouseonresizesplit || window_busy = "view/resize_split_hor"))
			lineright = true
		
		if (location = "right" && (mouseonresizesplit || window_busy = "view/resize_split_hor"))
			lineleft = true
		
		if ((mouseonresizever || mouseonresizehor) || (window_busy = "view/resize_both" || window_busy = "view/resize_ver" || window_busy = "view/resize_hor"))
		{
			if (location = "left_top")
			{
				lineright = (mouseonresizehor || window_busy = "view/resize_hor" || window_busy = "view/resize_both")
				linetop = (mouseonresizever || window_busy = "view/resize_ver" || window_busy = "view/resize_both")
			}
			
			if (location = "right_top")
			{
				lineleft = (mouseonresizehor || window_busy = "view/resize_hor" || window_busy = "view/resize_both")
				linetop = (mouseonresizever || window_busy = "view/resize_ver" || window_busy = "view/resize_both")
			}
			
			if (location = "left_bottom")
			{
				lineright = (mouseonresizehor || window_busy = "view/resize_hor" || window_busy = "view/resize_both")
				linebottom = (mouseonresizever || window_busy = "view/resize_ver" || window_busy = "view/resize_both")
			}
			
			if (location = "right_bottom")
			{
				lineleft = (mouseonresizehor || window_busy = "view/resize_hor" || window_busy = "view/resize_both")
				linebottom = (mouseonresizever || window_busy = "view/resize_ver" || window_busy = "view/resize_both")
			}
		}
		
		if (linetop)
			draw_box(boxx, boxy + boxh - 2, boxw, 4, false, c_hover, a_hover)
		
		if (linebottom)
			draw_box(boxx, boxy - 2, boxw, 4, false, c_hover, a_hover)
		
		if (lineright)
			draw_box(boxx + boxw - 2, boxy, 4, boxh, false, c_hover, a_hover)
		
		if (lineleft)
			draw_box(boxx - 2, boxy, 4, boxh, false, c_hover, a_hover)
	}
	
	// Realistic render info
	if (view.renderer = e_renderer.REALISTIC)
	{
		var barx, bary, barwid, barhei;
		barx = content_x + 16
		bary = content_y + content_height - 36
		barwid = min(200, content_width - 32)
		barhei = 18
		
		if (view = view_main && place_build && view.hotbar_x != null)
			barwid = min(barwid, view.hotbar_x - barx - 16)

		draw_set_font(font_caption)

		if (barwid > 0)
		{
			var fillwid, infotext, showtext;
			fillwid = floor(barwid * clamp(max(1, render_samples) / max(1, project_render_samples), 0, 1))
			infotext = text_get("view/render_progress", max(1, render_samples), project_render_samples);
			showtext = (string_width(infotext) + 8 <= barwid)
			
			draw_box(barx, bary, barwid, barhei, false, c_level_bottom, 1)
			draw_box(barx, bary, fillwid, barhei, false, c_accent, 1)
			
			if (showtext && fillwid > 0)
			{
				clip_begin(barx, bary, fillwid, barhei)
				draw_label(infotext, barx + barwid / 2, bary + barhei / 2, fa_center, fa_middle, setting_theme.dark ? c_level_bottom : c_white, 1, font_caption)
				clip_end()
			}
			
			if (showtext && fillwid < barwid)
			{
				clip_begin(barx + fillwid, bary, barwid - fillwid, barhei)
				draw_label(infotext, barx + barwid / 2, bary + barhei / 2, fa_center, fa_middle, c_text_main, 1, font_caption)
				clip_end()
			}
		}
		
		if (project_render_pass != e_render_pass.COMBINED)
		{
			infotext = text_get("view/render_pass", text_get("view/renderer/pass/" + render_pass_list[|project_render_pass]))
			
			if (string_width(infotext) <= barwid)
			{
				draw_label(infotext, barx + 1, bary - 3, fa_left, fa_bottom, c_black, .75, font_caption)
				draw_label(infotext, barx, bary - 4, fa_left, fa_bottom, c_white, 1, font_caption)
			}
		}
	}
	
	// Background overlay when moving second view
	if (window_busy = "view/move" && view = view_second)
		draw_box(content_x, content_y, content_width, content_height, false, c_level_middle, .25)
	
	// Mouse on
	var viewbusy = (window_busy = "pick_depth") ? window_busy : place_busy;
	if ((place_tl != null || place_build) && window_focus = string(view))
		viewbusy = window_busy
	view.mouseon = app_mouse_box(boxx, boxy, boxw, boxh, viewbusy)
	if (view.mouseon && view = view_second)
		view_main.mouseon = false
	
	draw_set_alpha(1)
}

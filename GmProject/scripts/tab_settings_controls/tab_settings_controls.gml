function tab_settings_controls()
{
	tab_control(16)
	draw_label(text_get("settings/controls/keybinds"), dx, dy + 8, fa_left, fa_middle, c_text_tertiary, a_text_tertiary, font_subheading)
	tab_next()
	
	// File
	tab_control_switch()
	draw_button_collapse("file", collapse_map[?"file"], null, true, "settings/controls/file")
	tab_next()
	
	if (collapse_map[?"file"])
	{
		tab_collapse_start()
	
		draw_keybind(e_keybind.PROJECT_NEW, dx, dy)
		draw_keybind(e_keybind.PROJECT_OPEN, dx, dy)
		draw_keybind(e_keybind.PROJECT_SAVE, dx, dy)
		draw_keybind(e_keybind.PROJECT_SAVE_AS, dx, dy)
		draw_keybind(e_keybind.IMPORT_ASSET, dx, dy)
		dy += 8
		
		tab_collapse_end()
	}
	
	// Edit
	tab_control_switch()
	draw_button_collapse("edit", collapse_map[?"edit"], null, true, "settings/controls/edit")
	tab_next()
	
	if (collapse_map[?"edit"])
	{
		tab_collapse_start()
		
		draw_keybind(e_keybind.UNDO, dx, dy)
		draw_keybind(e_keybind.REDO, dx, dy)
		draw_keybind(e_keybind.TIMELINE_DELETE, dx, dy)
		draw_keybind(e_keybind.TIMELINE_DUPLICATE, dx, dy)
		draw_keybind(e_keybind.TIMELINE_SELECT, dx, dy)
		draw_keybind(e_keybind.TIMELINE_HIDE, dx, dy)
		draw_keybind(e_keybind.TIMELINE_SHOW_HIDDEN, dx, dy)
		draw_keybind(e_keybind.CREATE_FOLDER, dx, dy)
		draw_keybind(e_keybind.KEYFRAMES_CREATE, dx, dy)
		draw_keybind(e_keybind.KEYFRAMES_COPY, dx, dy)
		draw_keybind(e_keybind.KEYFRAMES_CUT, dx, dy)
		draw_keybind(e_keybind.KEYFRAMES_PASTE, dx, dy)
		draw_keybind(e_keybind.KEYFRAMES_DELETE, dx, dy)
		draw_keybind(e_keybind.KEYFRAMES_STRETCH, dx, dy)
		draw_keybind(e_keybind.KEYFRAMES_SCALE, dx, dy)
		dy += 8
		
		tab_collapse_end()
	}
	
	// Tools
	tab_control_switch()
	draw_button_collapse("tools", collapse_map[?"tools"], null, true, "settings/controls/tools")
	tab_next()
	
	if (collapse_map[?"tools"])
	{
		tab_collapse_start()
		
		draw_keybind(e_keybind.WORKBENCH, dx, dy)
		draw_keybind(e_keybind.BUILD_TOOL, dx, dy)
		draw_keybind(e_keybind.BUILD_FIRST_PERSON, dx, dy)

		draw_keybind(e_keybind.TOOL_SELECT, dx, dy)
		draw_keybind(e_keybind.TOOL_MOVE, dx, dy)
		draw_keybind(e_keybind.TOOL_ROTATE, dx, dy)
		draw_keybind(e_keybind.TOOL_BEND, dx, dy)
		draw_keybind(e_keybind.TOOL_SCALE, dx, dy)
		draw_keybind(e_keybind.TOOL_TRANSFORM, dx, dy)
		draw_keybind(e_keybind.TOOL_PLACE, dx, dy)
		draw_keybind(e_keybind.SNAP, dx, dy)
		dy += 8
		
		tab_collapse_end()
	}
	
	// Viewport
	tab_control_switch()
	draw_button_collapse("viewport", collapse_map[?"viewport"], null, true, "settings/controls/viewport")
	tab_next()
	
	if (collapse_map[?"viewport"])
	{
		tab_collapse_start()
		
		draw_keybind(e_keybind.RENDER_MODE, dx, dy)
		draw_keybind(e_keybind.SECONDARY_VIEW, dx, dy)
		draw_keybind(e_keybind.PARTICLES_SPAWN, dx, dy)
		draw_keybind(e_keybind.PARTICLES_CLEAR, dx, dy)
		draw_keybind(e_keybind.TRANSFORM_SPACE, dx, dy)
		dy += 8
		
		tab_collapse_end()
	}
	
	// Timeline
	tab_control_switch()
	draw_button_collapse("timeline", collapse_map[?"timeline"], null, true, "settings/controls/timeline")
	tab_next()
	
	if (collapse_map[?"timeline"])
	{
		tab_collapse_start()
		
		draw_keybind(e_keybind.PLAY, dx, dy)
		draw_keybind(e_keybind.PLAY_STOP, dx, dy)
		draw_keybind(e_keybind.PLAY_BEGINNING, dx, dy)
		draw_keybind(e_keybind.MARKER_LEFT, dx, dy)
		draw_keybind(e_keybind.MARKER_RIGHT, dx, dy)
		draw_keybind(e_keybind.FRAME_PREVIOUS, dx, dy)
		draw_keybind(e_keybind.FRAME_NEXT, dx, dy)
		dy += 8
		
		tab_collapse_end()
	}
	
	// Camera
	tab_control_switch()
	draw_button_collapse("camera", collapse_map[?"camera"], null, true, "settings/controls/camera")
	tab_next()
	
	if (collapse_map[?"camera"])
	{
		tab_collapse_start()
		
		draw_keybind(e_keybind.CAM_FORWARD, dx, dy)
		draw_keybind(e_keybind.CAM_BACK, dx, dy)
		draw_keybind(e_keybind.CAM_LEFT, dx, dy)
		draw_keybind(e_keybind.CAM_RIGHT, dx, dy)
		draw_keybind(e_keybind.CAM_ASCEND, dx, dy)
		draw_keybind(e_keybind.CAM_DESCEND, dx, dy)
		draw_keybind(e_keybind.CAM_ROLL_FORWARD, dx, dy)
		draw_keybind(e_keybind.CAM_ROLL_BACK, dx, dy)
		draw_keybind(e_keybind.CAM_RESET, dx, dy)
		draw_keybind(e_keybind.CAM_ROLL_RESET, dx, dy)
		draw_keybind(e_keybind.CAM_FAST, dx, dy)
		draw_keybind(e_keybind.CAM_SLOW, dx, dy)
		draw_keybind(e_keybind.CAM_VIEW_OBJECT, dx, dy)
		dy += 8
		
		tab_collapse_end()
	}
	
	tab_control_dragger()
	draw_dragger("settings/move_speed", dx, dy, dragger_width, setting_move_speed, 0.01, 0, no_limit, 1, 0, tab.controls.tbx_move_speed, action_setting_move_speed)
	tab_next()

	tab_control_dragger()
	draw_dragger("settings/first_person_move_speed", dx, dy, dragger_width, setting_first_person_move_speed, 0.01, 0, no_limit, 0.8, 0, tab.controls.tbx_first_person_move_speed, action_setting_first_person_move_speed)
	tab_next()

	tab_control_dragger()
	draw_dragger("settings/look_sensitivity", dx, dy, dragger_width, setting_look_sensitivity, 0.01, 0, no_limit, 1, 0, tab.controls.tbx_look_sensitivity, action_setting_look_sensitivity)
	tab_next()
	
	tab_control_dragger()
	draw_dragger("settings/fast_modifier", dx, dy, dragger_width, setting_fast_modifier, 0.01, 0, no_limit, 3, 0, tab.controls.tbx_fast_modifier, action_setting_fast_modifier)
	tab_next()
	
	tab_control_dragger()
	draw_dragger("settings/slow_modifier", dx, dy, dragger_width, setting_slow_modifier, 0.01, 0, no_limit, 0.25, 0, tab.controls.tbx_slow_modifier, action_setting_slow_modifier)
	tab_next()

	tab_control_switch()
	draw_switch("settings/first_person_minecraft_keybinds", dx, dy, setting_first_person_minecraft_keybinds, action_setting_first_person_minecraft_keybinds, "settings/first_person_minecraft_keybinds_tip")
	tab_next()

	// Restore controls
	dy += 4
	tab_control_button_label()
	draw_button_label("settings/controls/restore_defaults", dx + dw/2, dy, null, icons.RESET, e_button.FILLED, action_restore_controls, fa_middle)
	tab_next()
}

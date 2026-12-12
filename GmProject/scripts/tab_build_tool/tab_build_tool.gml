function tab_build_tool()
{
	if (!place_build)
	{
		tab_close(tab)
		return 0
	}

	// First-person mode help
	var optiony = dy;
	if (build_first_person)
	{
		dy += 10
		var fpkey = keybinds[e_keybind.BUILD_FIRST_PERSON].keybind;
		if (fpkey[e_keybind_key.CHAR] != vk_nokey)
			draw_tooltip_label("build_tool/first_person_tip", icons.INFO, e_toast.INFO, fa_left, text_get("build_tool/first_person_tip", text_control_name(fpkey)))
		else
			draw_tooltip_label("build_tool/first_person_tip_escape", icons.INFO, e_toast.INFO)

		dy = optiony + 44
	}

	// Structure
	var structurevalue, structuretext, structurecapwidth;
	structurevalue = build_structure
	if (structurevalue != null && !instance_exists(structurevalue))
		structurevalue = null

	structuretext = text_get("build_tool/create_new")
	if (structurevalue != null)
		structuretext = structurevalue.display_name

	draw_set_font(font_label)
	structurecapwidth = string_width(text_get("build_tool/structure")) + 8

	draw_button_menu("build_tool/structure", e_menu.LIST, dx, dy, dw, 24, structurevalue, structuretext, action_build_structure_select, false, null, null, "", null, null, structurecapwidth)
	dy += 32

	// Block/special block picker
	var picker, pickerh, settingsy, settingsh, listy, listall, showstates;
	var signtext, selectors, res, states, asset, script, selected;
	res = project_pack_res
	if (structurevalue != null)
		res = structurevalue.render_res_diffuse

	picker = tab.build_picker
	selected = tab.build_selected
	if (build_settings.type = e_temp_type.SPECIAL_BLOCK)
	{
		states = build_settings.model_state
		asset = mc_assets.model_name_map[?build_settings.model_name]
		script = action_bench_model_state
	}
	else
	{
		states = build_settings.block_state
		asset = mc_assets.block_name_map[?build_settings.block_name]
		script = action_bench_block_state
	}
	
	listall = (picker.build_list_active = "all")
	showstates = (selected != null && (listall || ds_list_find_index(picker.display_list, selected) >= 0))
	signtext = (showstates && asset.object_index = obj_block && asset.tl_has_text)
	if (showstates)
	{
		selectors = []
		if (!listall)
			selectors = selected[1]

		state_settings_load(asset, true, false, states, dw, listall && picker.grid_view, 3, selectors)
	}
	else
		state_settings_height = 0
	
	settingsh = state_settings_height + (ui_small_height + 8) * signtext
	listy = optiony + dh - 20 - ui_large_height * 2
	settingsy = max(dy + 8, listy - max(8, settingsh))
	
	pickerh = settingsy - dy - (settingsh > 0 ? 8 : 0)
	draw_asset_picker(picker, res, selected, states, dx, dy, dw, pickerh, text_get("bench/block"))
	
	dy = settingsy
	
	if (content_mouseon)
		window_scroll_focus = string(picker.scroll)

	// State settings
	content_capwid = 0
	if (showstates && listall = (picker.build_list_active = "all"))
	{
		if (state_settings_height > 0)
			dy += draw_state_settings(picker.search_tbx.text, script, dx, dy, dw, res, tab.state_picker)

		if (signtext)
		{
			tab_set_columns(true, 2)

			tab_control(ui_small_height)
			if (draw_checkbox("block/state/front_text", dx, dy, build_settings.sign_front_text, null))
			{
				build_settings.sign_front_text = !build_settings.sign_front_text
				build_update_timeline()
			}
			tab_next()

			tab_control(ui_small_height)
			if (draw_checkbox("block/state/back_text", dx, dy, build_settings.sign_back_text, null))
			{
				build_settings.sign_back_text = !build_settings.sign_back_text
				build_update_timeline()
			}
			tab_next()

			tab_set_columns(false)
		}
	}

	// Creative inventory lists
	dy = max(dy, listy)
	tab_control_togglebutton(2, 3)
	for (var i = 0; i < array_length(block_build_lists); i++)
	{
		var name = block_build_lists[i];
		togglebutton_add("build_tool/list/" + name, null, name, picker.build_list_active = name, action_build_list)
	}
	togglebutton_add("build_tool/list/all", null, "all", picker.build_list_active = "all", action_build_list)
	draw_togglebutton("build_tool/list", dx, dy, true, false)
	dy += ui_large_height * 2
}

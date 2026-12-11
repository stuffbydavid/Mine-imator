function app_place_start(build, source = null, spawn = false)
{
	if (build && mc_assets.format < e_minecraft_assets.FORMAT_210)
	{
		toast_new(e_toast.WARNING, text_get("alert/build_tool_unsupported"))
		return 0
	}

	// Store second view visibility
	if (build && !place_build)
	{
		build_second_show = view_second.show && !window_exists(e_window.VIEW_SECOND)
		if (build_second_show)
			view_second.show = false
	}

	window_place = true
	place_build = build
	place_pos = null
	place_rot = vec3(0)
	place_sca = vec3(1)
	
	place_block = false
	place_block_source = null
	place_block_data = null
	place_block_structure = null
	place_block_pos = null
		
	place_view_pos = null
	place_view_hit_pos = vec3(0)
	place_view_block_pos = null
	place_view_block_bounds = null
	place_view_air = false
	place_view_tl = 0
	place_view_normal = vec3(0, 1, 0)
	place_view_world_normal = vec3(0, 0, 1)
	place_view_direction = vec3(0, 1, 0)
	
	place_target_tl = null
	place_target_tl_root = null
	
	place_content_mouseon = null
	
	view_changed()
	
	if (build)
	{
		place_busy = ""
		window_busy = place_busy
		place_tl = null
		place_hobj = null
		place_spawn = true

		// Find the nearest structure containing the current timeline selection
		var structure, selected;
		structure = null
		selected = tl_edit
		while (selected != null && selected != app && instance_exists(selected))
		{
			if (type_is_structure(selected.type))
			{
				structure = selected
				break
			}

			selected = selected.parent
		}

		action_build_structure(structure, false)

		// Copy workbench settings into builder
		var settings = source;
		if (settings = null)
			settings = bench_settings

		with (build_settings)
		{
			type = (app.build_type = e_tl_type.SPECIAL_BLOCK) ? e_temp_type.SPECIAL_BLOCK : e_temp_type.BLOCK
			if (type = e_temp_type.BLOCK)
			{
				block_name = settings.block_name
				block_state = minecraft_asset_get_state(mc_assets.block_name_map[?block_name], settings.block_state, true)
				block_tex = project_pack_res
				block_tex_material = project_pack_res
				block_tex_normal = project_pack_res
				
				temp_update_rot_point()
			}
			else
			{
				model_name = settings.model_name
				model_state = minecraft_asset_get_state(mc_assets.model_name_map[?model_name], settings.model_state, true)
				model_tex = project_pack_res
				model_tex_material = project_pack_res
				model_tex_normal = project_pack_res
				
				temp_update_model()
				temp_update_model_shape()
			}
		}
		
		// Use the workbench selection or restore the current hotbar slot
		var picker = build_tool.build_picker;
		if (source != null)
			view_build_hotbar_update(true)

		action_build_hotbar_select(build_hotbar_slot)
		build_update_timeline(true)
		
		if (build_tool.build_selected != null && ds_list_find_index(picker.display_list, build_tool.build_selected) < 0)
		{
			picker.search_tbx.text = ""
			picker.search = false
			sortlist_update(picker)
		}
		
		picker.center_on_draw = (build_tool.build_selected != null)
		
		build_hotbar_hide = true
		view_main.hotbar_name_time = 0
		view_main.hotbar_name_height = 0

		place_tl_parent = app
		place_tl_parent_index = -1
		
		tab_close(object_editor)
		tab_show(build_tool, true)
	}
	else
	{
		place_busy = "place"
		window_busy = place_busy
		place_tl = source
		place_hobj = history[0]
		place_spawn = spawn
		place_block = (spawn && place_hobj.script = action_bench_create &&
			(source.type = e_tl_type.BLOCK || source.type = e_tl_type.SPECIAL_BLOCK))

		place_tl_render = true
		place_tl_parent = source.parent
		place_tl_parent_index = ds_list_find_index(source.parent.tree_list, source)
		
		with (source)
		{
			if (app.place_block)
			{
				app.place_block_source = tl_get_block_build()
				app.place_block_rot_point = point3D_copy(rot_point_render)
			}

			app.place_sca = tl_value_get_vec3(e_value.SCA_X, true)
			tl_mark_placed(true)
		}
	}
}

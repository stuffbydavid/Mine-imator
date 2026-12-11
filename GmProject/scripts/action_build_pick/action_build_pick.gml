function action_build_pick()
{
	if (!app.place_build || app.place_target_tl = null || !instance_exists(app.place_target_tl))
		return false

	var target, asset, pickstate;
	target = app.place_target_tl
	asset = null
	pickstate = []

	// Pick the special block owning the rendered part
	if (target.type = e_tl_type.MODEL_PART && target.part_of != null)
		target = target.part_of
	
	if (type_is_structure(target.type))
	{
		if (app.place_block_pos = null)
			return false

		// Block data is needed from source file
		with (target)
			if (!tl_scenery_load_blocks())
				return false

		var data, block, stateid;
		with (target)
			data = block_meshes_get_block(app.place_block_pos[X], app.place_block_pos[Y], app.place_block_pos[Z])
		
		block = block_objs[data[0]]
		stateid = data[1]
		
		if (block = null)
			return false

		if (block.tl_mesh)
			stateid = block_set_state_id_value(block, stateid, "visible", "true")

		// Imported chests store their size as a half instead of the picker state
		if (block.type = "chest" && block.has_connect)
		{
			if (block_get_state_id_value(block, stateid, "type") = "legacy")
				with (target)
					stateid = block_meshes_get_block(app.place_block_pos[X], app.place_block_pos[Y], app.place_block_pos[Z], false, true)[1]
			
			if (block_get_connect(block, stateid) != null)
				stateid = block_set_state_id_value(block, stateid, "double", "true")
		}

		asset = block
		pickstate = block_get_state_id_state_vars(block, stateid)
	}
	else if (target.type = e_tl_type.BLOCK || target.type = e_tl_type.SPECIAL_BLOCK)
	{
		// Resolve the current timeline state, retaining source placement data when valid
		var data;
		with (target)
			data = tl_get_block_build()
		
		if (data != null)
		{
			asset = block_objs[data[0]]
			pickstate = block_get_state_id_state_vars(asset, data[1])
		}
		else if (target.type = e_tl_type.SPECIAL_BLOCK)
		{
			asset = mc_assets.model_name_map[?target.temp.model_name]
			pickstate = array_copy_1d(target.temp.model_state)
		}
	}
	else
		return false

	// Find entry in build list and scroll to it
	var picker = app.build_tool.build_picker;
	for (var i = 0; i < ds_list_size(picker.list); i++)
	{
		var value = picker.list[|i];
		if (value[0] != asset)
		{
			if (asset = null || asset.object_index != obj_block || !asset.timeline ||
				value[0].object_index != obj_model || value[0].name != asset.tl_model_name)
				continue

			if (target.type = e_tl_type.SPECIAL_BLOCK && target.temp.model_name = value[0].name)
				pickstate = array_copy_1d(target.temp.model_state)
			else
				pickstate = block_get_timeline_model_state(asset, block_get_state_id(asset, pickstate))
			asset = value[0]
		}

		if (picker.search_tbx.text != "")
		{
			picker.search_tbx.text = ""
			picker.search = false
			sortlist_update(picker)
		}

		// Reuse a matching slot, including implicit default state values
		var states, blocks, pickslot;
		states = minecraft_asset_get_state(asset, pickstate, true)
		blocks = app.build_hotbar_current.blocks
		pickslot = -1
		
		for (var slot = 0; slot < array_length(blocks); slot++)
		{
			var entry = blocks[slot];
			if (entry[0] != asset)
				continue

			if (array_equals(states, minecraft_asset_get_state(asset, entry[1], true)))
			{
				pickslot = slot
				break
			}
		}

		if (pickslot >= 0)
			action_build_hotbar_select(pickslot)
		else
			action_build_select(value, pickstate)

		tab_show(app.build_tool, true)
		asset_picker_view(app.build_tool.build_picker, app.build_tool.build_selected, false)

		// Focus on the picked block in world space
		var focuspos = matrix_position(target.matrix);
		if (type_is_structure(target.type))
			focuspos = point3D_mul_matrix(vec3_mul(vec3_add(app.place_block_pos, 0.5), block_size), target.matrix_render)

		with (app)
			camera_work_set_focus(focuspos)
		
		return true
	}

	return false
}

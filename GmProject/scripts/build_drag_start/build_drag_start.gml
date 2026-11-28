/// @desc Prepares a block for dragging from the build picker or hotbar.

function build_drag_start(value, state = null, source = null, slot = -1)
{
	if (!place_build || build_first_person || build_drag_block != null || value[0] = null)
		return 0

	if (state = null)
	{
		var asset, search;
		asset = value[0]
		search = string_lower(build_tool.build_picker.search_tbx.text)
		state = build_tool.build_picker.build_list_active != "all" ? minecraft_asset_get_state(asset, value[1], true) : asset_picker_get_state(asset, true, search)

		if (value = build_tool.build_selected && search = "" && build_tool.build_picker.build_list_active = "all")
		{
			if (asset.object_index = obj_model)
				state = minecraft_asset_get_state(asset, build_settings.model_state, true)
			else
				state = minecraft_asset_get_state(asset, build_settings.block_state, true)
		}
	}

	build_drag_block = [ value[0], state_vars_remove_build(state) ]
	build_drag_source = source
	build_drag_source_slot = slot
	build_drag_target = null
	build_drag_target_slot = -1
	build_drag_insert = false
	build_drag_active = false

	var res = project_pack_res;
	if (build_structure != null && instance_exists(build_structure))
		res = build_structure.render_res_diffuse
	
	build_drag_res = res_eval(res)
}

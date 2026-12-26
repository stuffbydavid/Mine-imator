/// @desc Updates timeline placement options for the selected build block.

function build_update_timeline(reset = false)
{
	var block = null;
	if (build_settings.type = e_temp_type.BLOCK)
		block = mc_assets.block_name_map[?build_settings.block_name]
	else
	{
		var data = block_get_from_timeline(build_settings.model_name, build_settings.model_state);
		if (data != null)
			block = block_objs[data[0]]
	}

	var required, enabled;
	required = (block = null || (block.timeline && ds_map_exists(mc_assets.block_tl_required_map, block.tl_type)))
	enabled = required
	if (!required && block.timeline && ds_list_find_index(mc_assets.block_timeline_enabled_list, block.tl_type) >= 0)
		enabled = (!block.tl_has_text || build_settings.sign_front_text || build_settings.sign_back_text)

	// Keep the manual toggle while the timeline requirements and defaults match
	if (reset || required != build_timeline_required || enabled != build_timeline_default)
		build_timeline = enabled

	build_timeline_required = required
	build_timeline_default = enabled
}

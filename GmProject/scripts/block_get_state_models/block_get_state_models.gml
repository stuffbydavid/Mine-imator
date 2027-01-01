/// @desc Returns the block's state models from the project resource pack.

function block_get_state_models(block)
{
	if (block = null)
		return null

	var res = res_eval(project_pack_res);

	if (res != mc_res && res.block_state_id_model_map != null)
	{
		var models = res.block_state_id_model_map[?block.block_id];
		if (!is_undefined(models))
			return models
	}

	// Fall back to Minecraft pack
	if (mc_res.block_state_id_model_map != null)
	{
		var models = mc_res.block_state_id_model_map[?block.block_id];
		if (!is_undefined(models))
			return models
	}

	return null
}

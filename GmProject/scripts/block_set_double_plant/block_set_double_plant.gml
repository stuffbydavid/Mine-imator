/// @desc Returns an array with the upper and lower plant models.

function block_set_double_plant()
{
	if (builder_mode = e_builder_mode.GET_CONNECT)
		return block_set_tall_block()

	if (builder_mode = e_builder_mode.RESOLVE_STATE)
		return 0

	if (block_get_state_id_value(block_current, block_state_id_current, "half") = "upper")
		return null
	
	// Pick models
	var statemodels, bottommodel, topmodel;
	statemodels = block_get_state_models(block_current)
	bottommodel = statemodels[block_state_id_current].model[0]
	topmodel = statemodels[block_set_state_id_value(block_current, block_state_id_current, "half", "upper")].model[0]
	
	topmodel.offset[Z] = block_size
	
	return [ bottommodel.rendermodel_id, topmodel.rendermodel_id ]
}

function tl_get_place_parent_action(target)
{
	if (app.place_build && target.type = e_tl_type.MODEL_PART &&
		(target.model_part_name = "left_arm" || target.model_part_name = "right_arm"))
		return null

	var action = tl_get_parent_action(target);
	if (is_array(action) && (array_length(action) > e_parent_action.SCA || action[e_parent_action.TARGET] = app))
		return action

	if (!app.place_build && !app.place_snap)
		return [ app ]

	if (!type_is_block(type))
		return action

	var block = target;
	if (block.type = e_tl_type.MODEL_PART && block.part_of != null && type_is_block(block.part_of.type))
		block = block.part_of
	
	if (!type_is_block(block.type))
	{
		if (app.place_build)
			return null

		return action
	}

	// A directly hit structure is itself a valid parent
	if (type_is_structure(block.type))
		return [ block ]

	// Use the nearest structure above the hit block
	var parent = block.parent;
	while (parent != null && parent != app)
	{
		if (type_is_structure(parent.type))
			return [ parent ]
		
		parent = parent.parent
	}

	return [ app ]
}

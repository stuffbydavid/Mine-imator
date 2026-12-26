/// @desc Returns an optional array containing target, bend, transform and lock info when a timeline is parented.

function tl_get_parent_action(newparent)
{
	var targetmap = null;
	
	if (newparent = app || newparent = app.timeline_move_obj)
		return null

	var arm = ((type = e_tl_type.ITEM || type_is_block(type)) &&
		newparent.type = e_tl_type.MODEL_PART && newparent.part_of != null && newparent.model_part != null &&
		(newparent.part_of.type = e_tl_type.CHARACTER || newparent.part_of.type = e_tl_type.MODEL) &&
		(newparent.model_part_name = "left_arm" || newparent.model_part_name = "right_arm"));

	// Block categories are place targets to block and scenery objects
	if (type_is_block(type))
	{
		if ((newparent.type = e_tl_type.BLOCK || newparent.type = e_tl_type.SCENERY) &&
			!(type = e_tl_type.SCENERY && newparent.type = e_tl_type.SCENERY)) // Don't parent scenery to each other
			return [ newparent ]
	}

	// Model placement targets
	if ((type = e_tl_type.CHARACTER || type = e_tl_type.EQUIPMENT || type = e_tl_type.SPECIAL_BLOCK || type = e_tl_type.MODEL) && temp != null)
	{
		var model = mc_assets.model_name_map[?temp.model_name];
		if (!is_undefined(model))
			targetmap = model.place_target_map
	}

	// Item placement targets
	if (type = e_tl_type.ITEM && !item_custom_slot && item_slot >= 0)
	{
		var decodedslot = minecraft_assets_texture_picker_slot_decode(item_slot, mc_assets.item_texture_list);
		if (decodedslot[0] >= 0)
		{
			var itemname = mc_assets.item_texture_list[decodedslot[0]][|decodedslot[1]];
			targetmap = minecraft_item_place_target_map[?itemname]
		}
	}

	// Apply an exact body part target
	if (newparent.type = e_tl_type.MODEL_PART && newparent.model_part != null && ds_map_valid(targetmap))
	{
		var action = targetmap[?newparent.model_part_name];
		if (is_array(action))
		{
			action = array_copy_1d(action)
			action[e_parent_action.TARGET] = newparent
			if (arm)
				action[e_parent_action.ROT_POINT] = false
			
			return action
		}
	}

	// Equipment uses the target model root
	if (type = e_tl_type.EQUIPMENT && temp != null)
	{
		var root = newparent;
		if (root.type = e_tl_type.MODEL_PART)
			root = root.part_of
		
		if (root != null && root.type = e_tl_type.MODEL)
			return [ root, true, vec3(0), vec3(0), vec3(1), true ]
		
		if (root != null && (root.type = e_tl_type.CHARACTER || root.type = e_tl_type.SPECIAL_BLOCK) && root.temp != null)
		{
			var parentmodel = mc_assets.model_name_map[?root.temp.model_name];
			if (!is_undefined(parentmodel) && parentmodel.equipment_list != null &&
				ds_list_find_index(parentmodel.equipment_list, temp.model_name) >= 0)
				return [ root, true, vec3(0), vec3(0), vec3(1), true ]
		}
	}
	
	// Equipment model parts attach to matching model parts
	if (type = e_tl_type.MODEL_PART && model_part_name != "" &&
		newparent.type = e_tl_type.MODEL_PART && newparent.model_part != null)
	{
		// Helmets attach to the head beneath the hat layer
		if (model_part_name = "head" && newparent.model_part_name = "hat" &&
			newparent.parent != null && newparent.parent != app &&
			newparent.parent.type = e_tl_type.MODEL_PART && newparent.parent.model_part_name = "head")
			newparent = newparent.parent

		if (newparent.model_part_name = model_part_name)
			return [ newparent, true, vec3(0), vec3(0), vec3(1), true ]
	}

	// Attach objects to item frames, minecarts and boats
	if (newparent.type = e_tl_type.MODEL_PART && newparent.part_of != null &&
		newparent.part_of.type = e_tl_type.SPECIAL_BLOCK && newparent.part_of.temp != null &&
		newparent.model_part_name = newparent.part_of.temp.model_name)
	{
		var modelname = newparent.part_of.temp.model_name;

		// Groups keep their relative transforms instead of attaching to a fixed target
		if (app.place_selection && app.tl_edit_amount > 1 &&
			(modelname = "item_frame" || modelname = "minecart" || modelname = "boat"))
			return [ app ]

		if ((type = e_tl_type.ITEM || type_is_block(type)) && modelname = "item_frame")
		{
			var scale, rotpoint;
			if (type = e_tl_type.ITEM)
			{
				scale = 0.5
				rotpoint = vec3(8, 0.5, 8)
			}
			else
			{
				scale = 0.25
				rotpoint = vec3(8)
			}

			return [ newparent, false, vec3(0, 1, -4), vec3(0), vec3(scale), null, rotpoint ]
		}

		if (type_is_block(type) && modelname = "minecart")
			return [ newparent, false, vec3(0), vec3(0), vec3(0.75) ]

		if (type = e_tl_type.CHARACTER || type = e_tl_type.MODEL)
		{
			if (modelname = "boat")
				return [ newparent, false, vec3(0, 0, 3), vec3(0), vec3(1) ]

			if (modelname = "minecart")
				return [ newparent, false, vec3(0, 0, 2), vec3(0), vec3(1) ]
		}
	}

	// Unmapped objects attach to lower arm halves of characters/models
	if (arm)
	{
		if (type = e_tl_type.ITEM)
		{
			var action = array_copy_1d(item_parent_action);
			action[e_parent_action.TARGET] = newparent
			action[e_parent_action.LOCK] = null
			action[e_parent_action.ROT_POINT] = false
			return action
		}
		
		// Block
		var action, targetscale, targetsize;
		if (newparent.model_part_name = "right_arm")
			action = array_copy_1d(block_parent_action_right)
		else
			action = array_copy_1d(block_parent_action_left)
		
		targetscale = action[e_parent_action.SCA][X]
		targetsize = vec3(1)
		
		// Scale down by number of blocks in longest direction
		if (type = e_tl_type.STRUCTURE)
			targetsize = vec3_sub(block_meshes_max_pos, block_meshes_min_pos)
		else if (type = e_tl_type.SCENERY && temp != null && temp.scenery != null)
		{
			var targetrepeat = vec3(1);
			if (temp.block_repeat_enable)
				targetrepeat = temp.block_repeat
			targetsize = vec3_mul(temp.scenery.scenery_size, targetrepeat)
		}
		else if (type = e_tl_type.BLOCK && temp != null)
		{
			if (temp.block_repeat_enable)
				targetsize = temp.block_repeat
		}

		targetscale /= max(1, targetsize[X], targetsize[Y])
		action[e_parent_action.TARGET] = newparent
		action[e_parent_action.SCA] = vec3(targetscale)
		action[e_parent_action.LOCK] = null
		action[e_parent_action.ROT_POINT] = false
		
		return action
	}

	return null
}

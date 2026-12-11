/// @desc Updates a block timeline's state and preserves its placement transform.

function tl_set_block_build(block, stateid, offset = null)
{
	if (block.type = "door")
		stateid = block_get_door_state(block, stateid)

	// Update the shared template, or the timeline's own model settings
	var source, prevstate;
	source = temp
	prevstate = block_get_state_id(block, block_build_state)
	
	with (source)
	{
		// Block template or timeline
		if (type = e_temp_type.BLOCK)
		{
			block_name = block.name
			block_state = block_get_state_id_state_vars(block, stateid)

			if (block.timeline)
			{
				block_state = block_get_timeline_render_state(block, stateid)
				block_transform = block.tl_build_transform
			}

			if (object_index = obj_timeline)
				tl_update_scenery_part()
			else
				temp_update_block()
		}
		
		// Special block template or timeline
		else if (block.timeline)
		{
			var newstate = block_get_timeline_model_state(block, stateid);
			if (!array_equals(model_state, newstate))
			{
				model_state = newstate
				
				temp_update_model()
				temp_update_model_timeline_tree()
				temp_update_model_shape()
			}
		}

		temp_update_display_name()
	}

	// Keep each rendered copy's placement when applying the shared state
	with (obj_timeline)
	{
		if (temp != source || (type != e_tl_type.BLOCK && type != e_tl_type.SPECIAL_BLOCK))
			continue

		if (block.timeline)
		{
			rot_point_custom = true
			rot_point = block_get_timeline_rot_point(block, stateid)
			
			tl_update_rot_point()

			if (offset = null)
			{
				// Apply the state transform relative to this copy's current placement
				var oldstate = prevstate;
				if (block_build_name != "")
					oldstate = block_get_state_id(block, block_build_state)

				var oldtransform, transform;
				oldtransform = block_get_timeline_matrix(block, oldstate)
				transform = block_get_timeline_matrix(block, stateid)
				tl_value_set_matrix(id, matrix_multiply(matrix_multiply(transform, matrix_inverse_ext(oldtransform)), matrix))
			}
			else if (!vec3_equals(offset, vec3(0)))
			{
				// Move a merged chest to its right half without changing its rotation or scale
				tl_value_set_vec3(e_value.POS_X, vec3_add(tl_value_get_vec3(e_value.POS_X), offset))
				tl_value_set_vec3(e_value.POS_X, vec3_add(tl_value_get_vec3(e_value.POS_X, true), offset), true)
				
				for (var k = 0; k < ds_list_size(keyframe_list); k++)
					with (keyframe_list[|k])
						for (var axis = X; axis <= Z; axis++)
							value[e_value.POS_X + axis] += offset[axis]
				
				keyframe_value_cache_valid = false
			}

			if (type = e_tl_type.SPECIAL_BLOCK)
				tl_scenery_apply_block_parts(block, stateid)
		}

		block_build_name = block.name
		block_build_state = block_get_state_id_state_vars(block, stateid)
		
		tl_update_block_build()
		tl_update_display_name()
		
		update_matrix = true
	}
}

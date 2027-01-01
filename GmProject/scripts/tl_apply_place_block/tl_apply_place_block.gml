/// @desc Updates the block being placed using workbench settings and the resolved state.
/// @arg data
/// @arg historyobject
/// @arg resolved

function tl_apply_place_block(data, hobj, resolved)
{
	var source, block, stateid, usetransform;
	source = hobj.bench_save_obj
	block = block_objs[data[0]]
	stateid = data[1]
	usetransform = (resolved && block.timeline && (type = e_tl_type.SPECIAL_BLOCK ||
		(block.tl_model_name = "" && !block_repeat_enable)))

	if (type = e_tl_type.BLOCK)
	{
		var newname, newstate, transform;
		newname = source.block_name
		newstate = array_copy_1d(source.block_state)
		transform = source.block_transform
		
		if (resolved)
		{
			newname = block.name
			if (block.type = "bed")
				stateid = block_set_state_id_value(block, stateid, "part", "head")

			if (usetransform)
			{
				newstate = block_get_timeline_render_state(block, stateid)
				transform = block.tl_build_transform
			}
			else
				newstate = block_get_state_id_state_vars(block, stateid)
		}

		if (newname != block_name || !array_equals(newstate, block_state) || transform != block_transform)
		{
			block_name = newname
			block_state = newstate
			block_transform = transform
			tl_update_scenery_part()
		}
	}
	else
	{
		var newname, newstate;
		newname = source.model_name
		newstate = array_copy_1d(source.model_state)
		if (usetransform)
		{
			newname = block.tl_model_name
			state_vars_add(newstate, block_get_timeline_model_state(block, stateid))
			newstate = minecraft_asset_get_state(mc_assets.model_name_map[?newname], newstate)
		}

		if (newname != model_name || !array_equals(newstate, model_state))
		{
			// Keep sign text timelines while rebuilding the model parts
			var texts = [];
			for (var p = 0; p < ds_list_size(part_list); p++)
			{
				var part = part_list[|p];
				if (part.type != e_tl_type.TEXT)
					continue

				array_add(texts, part)
				ds_list_delete(part_list, p--)
				
				with (part)
					tl_set_parent(other.id)
			}

			model_name = newname
			model_state = newstate
			
			temp_update_model()
			temp_update_model_timeline_tree()
			temp_update_model_shape()

			if (array_length(texts) > 0)
			{
				var textparent = tl_part_find("sign");
				if (textparent = null)
					textparent = id

				for (var p = 0; p < array_length(texts); p++)
				{
					var back, pos, rotation, scale;
					back = (p > 0 || !hobj.sign_front_text)
					if (app.place_selection)
						back = (dcos(texts[p].value_default[e_value.ROT_Z] - block.tl_text_front_rotation[Z]) < 0)

					if (back)
					{
						pos = block.tl_text_back_position
						rotation = block.tl_text_back_rotation
						scale = block.tl_text_back_scale
					}
					else
					{
						pos = block.tl_text_front_position
						rotation = block.tl_text_front_rotation
						scale = block.tl_text_front_scale
					}

					if (textparent.type = e_tl_type.MODEL_PART)
						pos = point3D_sub(pos, textparent.model_part.position)

					with (texts[p])
					{
						tl_set_parent(textparent)

						// Move existing text and its animation with the changed sign layout
						if (app.place_selection)
						{
							for (var axis = X; axis <= Z; axis++)
							{
								var poschange, rotchange, scaleratio;
								poschange = pos[axis] - value_default[e_value.POS_X + axis]
								rotchange = rotation[axis] - value_default[e_value.ROT_X + axis]
								
								scaleratio = 1
								if (value_default[e_value.SCA_X + axis] != 0)
									scaleratio = scale / value_default[e_value.SCA_X + axis]

								value[e_value.POS_X + axis] += poschange
								value[e_value.ROT_X + axis] += rotchange
								value[e_value.SCA_X + axis] *= scaleratio
								
								for (var k = 0; k < ds_list_size(keyframe_list); k++)
								{
									var kf = keyframe_list[|k];
									kf.value[e_value.POS_X + axis] += poschange
									kf.value[e_value.ROT_X + axis] += rotchange
									kf.value[e_value.SCA_X + axis] *= scaleratio
								}
							}
						}
						else
						{
							tl_value_set_vec3(e_value.POS_X, pos)
							tl_value_set_vec3(e_value.ROT_X, rotation)
							tl_value_set_vec3(e_value.SCA_X, vec3(scale))
						}

						tl_value_set_vec3(e_value.POS_X, pos, true)
						tl_value_set_vec3(e_value.ROT_X, rotation, true)
						tl_value_set_vec3(e_value.SCA_X, vec3(scale), true)
						
						update_matrix = true
					}
					
					ds_list_add(part_list, texts[p])
				}
			}
		}

		if (!app.place_selection)
			tl_scenery_apply_block_parts(block, stateid)
	}

	// Retain the resolved state for block queries without claiming an existing mesh cell
	block_build_name = ""
	block_build_state = []
	if (resolved && !block.tl_mesh && (type = e_tl_type.SPECIAL_BLOCK || !block_repeat_enable))
	{
		block_build_name = block.name
		block_build_state = block_get_state_id_state_vars(block, data[1])
	}

	rot_point_custom = usetransform
	if (rot_point_custom)
	{
		rot_point = block_get_timeline_rot_point(block, stateid)
		tl_update_rot_point()
	}
	else
		temp_update_rot_point()

	tl_update_display_name()

	// Refresh the timeline list before parenting can update matrices
	with (app)
		tl_update_list()
}

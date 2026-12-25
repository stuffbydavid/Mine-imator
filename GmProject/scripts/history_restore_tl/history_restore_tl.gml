/// @desc Restores a saved timeline from memory.
/// @arg save
/// @arg [timeline]
/// @arg [buildblock]

function history_restore_tl(save, tl = null, buildblock = true)
{
	if (tl = null)
		tl = new_obj(obj_timeline)
	
	with (save)
		tl_copy(tl)
	
	with (tl)
	{
		save_id = save.save_id
		tl_find_save_ids()
		
		// Restore default values
		for (var v = 0; v < e_value.amount; v++)
		{
			value_default[v] = tl_value_find_save_id(v, null, save.value_default[v])
			if (!animated)
				value[v] = tl_value_find_save_id(v, null, save.value[v])
		}
		
		// Restore keyframes
		for (var k = 0; k < save.kf_amount; k++)
		{
			with (new_obj(obj_keyframe))
			{
				position = save.kf_pos[k]
				timeline = tl
				selected = false
				sound_play_index = null
				
				for (var v = 0; v < e_value.amount; v++)
					value[v] = tl_value_find_save_id(v, null, save.kf_value[k, v])
				
				ds_list_add(other.keyframe_list, id)
			}
		}
		
		ds_list_insert(parent.tree_list, parent_tree_index, id)
		
		// Restore pattern data
		if (save.pattern_type != "")
		{
			pattern_type = save.pattern_type
			pattern_base_color = save.pattern_base_color
			pattern_pattern_list = array_copy_1d(save.pattern_pattern_list)
			pattern_color_list = array_copy_1d(save.pattern_color_list)
			
			array_add(pattern_update, id)
		}
		
		// Update
		tl_update_scenery_part()
		tl_update()
		tl_update_values()
		if (buildblock)
			tl_update_block_build(false, save.block_build_waterlogged)
		
		// Restore tree recursively
		for (var t = 0; t < save.tree_amount; t++)
			history_restore_tl(save.tree_save_obj[t], null, false)
		
		// Restore parts
		if (save.part_amount > 0)
		{
			if (part_list = null)
				part_list = ds_list_create()
			else
				ds_list_clear(part_list)
		}
		
		for (var p = 0; p < save.part_amount; p++)
			ds_list_add(part_list, save_id_find(save.part_save_id[p]))

		// Restore individually deleted scenery blocks to their part list
		if (block_timeline)
		{
			if (part_of.part_list = null)
				part_of.part_list = ds_list_create()
			
			if (ds_list_find_index(part_of.part_list, id) < 0)
				ds_list_add(part_of.part_list, id)
		}
		
		// Restore references
		for (var s = 0; s < save.usage_temp_shape_tex_amount; s++)
			with (save_id_find(save.usage_temp_shape_tex_save_id[s]))
				shape_tex = tl
		
		for (var s = 0; s < save.usage_temp_path_amount; s++)
			with (save_id_find(save.usage_temp_path_save_id[s]))
				pc_spawn_region_path = tl
		
		for (var s = 0; s < save.usage_tl_texture_amount; s++)
		{
			with (save_id_find(save.usage_tl_texture_save_id[s]))
			{
				value[e_value.TEXTURE_OBJ] = tl
				update_matrix = true
			}
		}
		
		for (var s = 0; s < save.usage_tl_path_amount; s++)
		{
			with (save_id_find(save.usage_tl_path_save_id[s]))
			{
				value[e_value.PATH_OBJ] = tl
				update_matrix = true
			}
		}
		
		for (var s = 0; s < save.usage_tl_attractor_amount; s++)
		{
			with (save_id_find(save.usage_tl_attractor_save_id[s]))
			{
				value[e_value.ATTRACTOR] = tl
				update_matrix = true
			}
		}
		
		for (var s = 0; s < save.usage_tl_ik_target_amount; s++)
		{
			with (save_id_find(save.usage_tl_ik_target_save_id[s]))
			{
				value[e_value.IK_TARGET] = tl
				update_matrix = true
			}
		}
		
		for (var s = 0; s < save.usage_tl_ik_target_angle_amount; s++)
		{
			with (save_id_find(save.usage_tl_ik_target_angle_save_id[s]))
			{
				value[e_value.IK_TARGET_ANGLE] = tl
				update_matrix = true
			}
		}

		for (var s = 0; s < save.usage_tl_constraint_amount; s++)
		{
			with (save_id_find(save.usage_tl_constraint_save_id[s]))
			{
				value[save.usage_tl_constraint_value[s]] = tl
				update_matrix = true
				keyframe_value_cache_valid = false
			}
		}
		
		for (var s = 0; s < save.usage_kf_texture_amount; s++)
			with (save_id_find(save.usage_kf_texture_tl_save_id[s]))
				keyframe_list[|save.usage_kf_texture_index[s]].value[e_value.TEXTURE_OBJ] = tl
		
		for (var s = 0; s < save.usage_kf_path_amount; s++)
			with (save_id_find(save.usage_kf_path_tl_save_id[s]))
				keyframe_list[|save.usage_kf_path_index[s]].value[e_value.PATH_OBJ] = tl
		
		for (var s = 0; s < save.usage_kf_attractor_amount; s++)
			with (save_id_find(save.usage_kf_attractor_tl_save_id[s]))
				keyframe_list[|save.usage_kf_attractor_index[s]].value[e_value.ATTRACTOR] = tl
		
		for (var s = 0; s < save.usage_kf_ik_target_amount; s++)
			with (save_id_find(save.usage_kf_ik_target_tl_save_id[s]))
				keyframe_list[|save.usage_kf_ik_target_index[s]].value[e_value.IK_TARGET] = tl
		
		for (var s = 0; s < save.usage_kf_ik_target_angle_amount; s++)
			with (save_id_find(save.usage_kf_ik_target_angle_tl_save_id[s]))
				keyframe_list[|save.usage_kf_ik_target_angle_index[s]].value[e_value.IK_TARGET_ANGLE] = tl

		for (var s = 0; s < save.usage_kf_constraint_amount; s++)
		{
			with (save_id_find(save.usage_kf_constraint_tl_save_id[s]))
			{
				keyframe_list[|save.usage_kf_constraint_index[s]].value[save.usage_kf_constraint_value[s]] = tl
				update_matrix = true
				keyframe_value_cache_valid = false
			}
		}
	}
	
	return tl
}

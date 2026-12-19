/// @desc Adds the given value to all selected timelines.
/// @arg [valueid]
/// @arg [value]
/// @arg [add]
/// @arg [multiply]
/// @arg [targets]

function tl_value_set(vid = undefined, val = undefined, add = false, mul = false, targets = null)
{
	if (history_undo)
	{
		// Remove keyframes
		for (var k = 0; k < history_data.kf_add_amount; k++)
			with (save_id_find(history_data.kf_add_tl_save_id[k]))
				with (keyframe_list[|history_data.kf_add_index[k]])
					instance_destroy()
		
		// Restore keyframes
		for (var k = 0; k < history_data.kf_set_amount; k++)
		{
			if (history_data.kf_set_created[k])
				continue
				
			var kflist, kfindex;
			kflist = save_id_find(history_data.kf_set_tl_save_id[k]).keyframe_list
			kfindex = history_data.kf_set_index[k]
			
			if (kfindex < ds_list_size(kflist))
			{
				with (kflist[|kfindex])
					for (var v = 0; v < history_data.par_set_amount; v++)
						value[history_data.value[v]] = tl_value_find_save_id(history_data.value[v], history_data.kf_set_new_value[k, v], history_data.kf_set_old_value[k, v])
			}
		}

		// Restore values
		for (var t = 0; t < history_data.tl_set_amount; t++)
		{
			if (history_data.tl_set_animated[t])
				continue
			
			with (save_id_find(history_data.tl_set_save_id[t]))
			{
				for (var v = 0; v < history_data.par_set_amount; v++)
				{
					vid = history_data.value[v]
					value[vid] = tl_value_find_save_id(vid, null, history_data.tl_set_old_value[t, v])
					if (vid = e_value.TEXT && type = e_tl_type.TEXT)
						value_default[vid] = value[vid]
				}
				update_matrix = true
			}
		}
	}
	else if (history_redo)
	{
		// Add keyframes
		for (var k = 0; k < history_data.kf_add_amount; k++)
			with (save_id_find(history_data.kf_add_tl_save_id[k]))
				tl_keyframe_add(history_data.kf_add_pos[k])
		
		// Restore keyframes
		for (var k = 0; k < history_data.kf_set_amount; k++)
			with (save_id_find(history_data.kf_set_tl_save_id[k]).keyframe_list[|history_data.kf_set_index[k]])
				for (var v = 0; v < history_data.par_set_amount; v++) 
					value[history_data.value[v]] = tl_value_find_save_id(history_data.value[v], history_data.kf_set_old_value[k, v], history_data.kf_set_new_value[k, v])

		// Restore values
		for (var t = 0; t < history_data.tl_set_amount; t++)
		{
			if (history_data.tl_set_animated[t])
				continue
			
			with (save_id_find(history_data.tl_set_save_id[t]))
			{
				for (var v = 0; v < history_data.par_set_amount; v++)
				{
					vid = history_data.value[v]
					value[vid] = tl_value_find_save_id(vid, null, history_data.tl_set_new_value[t, v])
					if (vid = e_value.TEXT && type = e_tl_type.TEXT)
						value_default[vid] = value[vid]
				}
				update_matrix = true
			}
		}
	}
	else
	{
		// Modify timelines
		for (var tlcount = 0; tlcount < history_data.tl_set_amount; tlcount++)
		{
			with (save_id_find(history_data.tl_set_save_id[tlcount]))
			{
				if (history_data.par_set_n = history_data.par_set_amount)
					history_data.tl_set_old_value[tlcount, history_data.par_set_n] = tl_value_get_save_id(vid, value[vid])
				
				if (history_data.scale_link_drag)
					value[vid] = history_data.tl_set_old_value[tlcount, history_data.par_set_n]

				var nval, targetval;
				targetval = val
				if (targets != null)
					targetval = targets[?id]
				
				if (tl_value_is_string(vid) || tl_value_is_texture(vid) || tl_value_is_obj(vid))
					nval = targetval
				else if (mul)
					nval = value[vid] * targetval
				else
					nval = value[vid] * add + targetval

				if (value[vid] != nval)
					update_matrix = true

				value[vid] = tl_value_clamp(vid, nval)

				if (type = e_tl_type.TEXT && vid = e_value.TEXT && !animated)
					value_default[vid] = value[vid]

				history_data.tl_set_new_value[tlcount, history_data.par_set_n] = tl_value_get_save_id(vid, value[vid])
			}
		}
		
		// Save and modify keyframes
		for (var k = 0; k < history_data.kf_set_amount; k++)
		{
			with (save_id_find(history_data.kf_set_tl_save_id[k]))
				keyframe_value_cache_valid = false

			with (save_id_find(history_data.kf_set_tl_save_id[k]).keyframe_list[|history_data.kf_set_index[k]])
			{
				if (history_data.par_set_n = history_data.par_set_amount)
					history_data.kf_set_old_value[k, history_data.par_set_n] = tl_value_get_save_id(vid, value[vid])
				
				if (history_data.scale_link_drag)
					value[vid] = history_data.kf_set_old_value[k, history_data.par_set_n]
				
				var nval, targetval;
				targetval = val
				if (targets != null)
					targetval = targets[?id]
				
				if (tl_value_is_string(vid) || tl_value_is_texture(vid) || tl_value_is_obj(vid))
					nval = targetval
				else if (mul)
					nval = value[vid] * targetval
				else
					nval = value[vid] * add + targetval
				
				value[vid] = tl_value_clamp(vid, nval)
				
				history_data.kf_set_new_value[k, history_data.par_set_n] = tl_value_get_save_id(vid, value[vid])
			}
		}
		
		history_data.value[history_data.par_set_n] = vid
		history_data.par_set_n++
		history_data.par_set_amount = max(history_data.par_set_amount, history_data.par_set_n)
		
		if (tl_value_is_texture(vid) || vid = e_value.SOUND_OBJ || vid = e_value.TEXT_FONT)
			project_update_counts()
		
		return 0
	}
	
	// For undo/redo
	with (obj_timeline)
	{
		cam_goalzoom = null
		keyframe_value_cache_valid = false
		tl_update_values()
	}
		
	with (app)
	{
		tl_update_length()
		tl_update_matrix()
		
		app_update_tl_edit()
	}
}

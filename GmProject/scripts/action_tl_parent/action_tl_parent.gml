/// @arg parent
/// @arg index
/// @arg [historyobject]

function action_tl_parent(par, index, hobj = null)
{
	if (history_undo)
	{
		with (history_data)
		{
			for (var t = 0; t < tl_amount; t++)
			{
				with (save_id_find(tl_save_id[t]))
				{
					tl_set_parent(save_id_find(other.tl_old_parent_save_id[t]), other.tl_old_parent_tree_index[t])
					
					tl_value_set_vec3(e_value.POS_X, other.tl_old_pos[t])
					tl_value_set_vec3(e_value.ROT_X, other.tl_old_rot[t])
					tl_value_set_vec3(e_value.SCA_X, other.tl_old_sca[t])
					tl_value_set_vec3(e_value.POS_X, other.tl_old_default_pos[t], true)
					tl_value_set_vec3(e_value.ROT_X, other.tl_old_default_rot[t], true)
					tl_value_set_vec3(e_value.SCA_X, other.tl_old_default_sca[t], true)
					
					lock_bend = other.tl_old_lock_bend[t]
					
					rot_point_custom = other.tl_old_rot_point_custom[t]
					rot_point = point3D_copy(other.tl_old_rot_point[t])
					tl_update_rot_point()
				}
			}
			
			for (var t = 0; t < save_var_amount; t++)
				with (save_id_find(save_var_save_id[t]))
					lock = other.save_var_old_value[t]
		}
	}
	else
	{
		if (history_redo)
		{
			par = save_id_find(history_data.new_parent)
			index = history_data.new_index
		}
		else
		{
			if (par = null)
				par = app
			
			if (hobj = null)
				hobj = history_set(action_tl_parent)
			
			with (hobj)
			{
				new_parent = save_id_get(par)
				new_index = index
				tl_amount = 0
				save_var_amount = 0
				first = true
			}
		}
		
		with (obj_timeline)
			moved = false
		
		action_tl_parent_tree(hobj, par, index)
		with (timeline_move_obj)
			action_tl_parent_tree(hobj, par, index)
	}
	
	tl_update_list()
	tl_update_matrix()
}

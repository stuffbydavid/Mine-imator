/// @desc Confirms or restores the selected objects after placing them together.

function app_place_stop_selection(keep, clearmouse = true)
{
	var hobj = place_hobj;
	if (place_target_tl_root != null)
		with (place_target_tl_root)
			tl_mark_place_target(false)

	for (var t = 0; t < array_length(hobj.place_save_id); t++)
		with (save_id_find(hobj.place_save_id[t]))
			tl_mark_placed(false)

	if (keep)
	{
		// Commit the current pose without changing child timelines or other keyframes
		for (var t = 0; t < array_length(hobj.place_save_id); t++)
		{
			var tl = save_id_find(hobj.place_save_id[t]);
			with (tl)
			{
				if (animated)
				{
					var kf = null;
					for (var k = 0; k < ds_list_size(keyframe_list); k++)
						if (keyframe_list[|k].position = app.timeline_marker)
							kf = keyframe_list[|k]
					
					if (kf = null)
						kf = tl_keyframe_add(app.timeline_marker)
					
					tl_value_copy_vec3(e_value.POS_X, kf.value, value)
					tl_value_copy_vec3(e_value.ROT_X, kf.value, value)
					tl_value_copy_vec3(e_value.SCA_X, kf.value, value)
					
					keyframe_value_cache_valid = false
				}
			}
			with (hobj)
				place_new_tl[t] = history_save_tl(tl)
		}

		history_pop()
		history_push()
		
		history[0] = hobj
	}
	else
	{
		action_tl_place(true)
		
		with (obj_history_save)
			if (self.hobj = hobj)
				instance_destroy()
		
		with (hobj)
			instance_destroy()
	}

	place_selection = false
	place_tl = null
	place_hobj = null
	place_block = false
	place_content_mouseon = null
	place_target_tl = null
	place_target_tl_root = null
	place_view_pos = null
	
	window_place = false
	window_busy = ""

	tl_update_list()
	tl_update_length()
	tl_update_matrix()
	
	app_update_tl_edit()
	project_update_counts()
	view_changed()
	
	if (clearmouse)
		mouse_clear(mb_left)
}

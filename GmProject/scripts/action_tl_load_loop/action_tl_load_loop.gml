/// @arg filename

function action_tl_load_loop(fn)
{
	if (history_undo)
	{
		tl_keyframes_remove()
		
		with (history_data)
		{
			history_destroy_loaded()
			history_restore_tl_select()

			for (var t = 0; t < load_static_amount; t++)
				with (save_id_find(load_static_save_id[t]))
					animated = false
		}
		
		tl_update_list()
		
		with (obj_timeline)
			tl_update_values()
		
		tl_update_matrix()
	}
	else
	{
		var hobj = null;
		
		if (!history_redo)
		{
			if (!file_exists_lib(fn))
				return 0
			
			hobj = history_set(action_tl_load_loop)
			with (hobj)
			{
				load_static_amount = 0
				
				with (obj_timeline)
				{
					if (!animated)
					{
						other.load_static_save_id[other.load_static_amount] = save_id
						other.load_static_amount++
					}
				}
				
				filename = fn
				history_save_tl_select()
			}
		}
		else
		{
			fn = history_data.filename
			if (!file_exists_lib(fn))
				return 0
		}
		
		var tladd = timeline_settings_import_loop_tl;
		if (tladd.part_of != null)
			tladd = tladd.part_of
		
		var insertpos, goalpos;
		insertpos = tladd.keyframe_select.position
		goalpos = tladd.keyframe_list[|ds_list_find_index(tladd.keyframe_list, tladd.keyframe_select) + 1].position
		
		tl_deselect_all()
		
		// Add start/end frames
		for (var p = 0; p < ds_list_size(tladd.part_list); p++)
		{
			with (tladd.part_list[|p])
			{
				var transition, startkf, endkf;
				transition = (ds_list_size(keyframe_list) > 0 ? value[e_value.TRANSITION] : value_default[e_value.TRANSITION])
				startkf = tl_keyframe_add(insertpos)
				endkf = tl_keyframe_add(goalpos)
				
				// Keep the loop's transition instead of the default for new keyframes
				startkf.value[e_value.TRANSITION] = transition
				endkf.value[e_value.TRANSITION] = transition
				tl_keyframe_select(startkf)
				tl_keyframe_select(endkf)
				animated = true
			}
		}
		
		// Insert frames until next keyframe is reached
		while (insertpos < goalpos)
			insertpos = action_tl_keyframes_load_file(fn, tladd, insertpos, goalpos - insertpos)
		
		// Remove selected keyframes of root
		with (obj_keyframe)
			if (timeline = tladd && selected)
				instance_destroy()
		
		with (tladd)
		{
			tl_deselect()
			update_matrix = true
		}
		
		// Update
		project_load_update()
		
		with (hobj)
			history_save_loaded()
	}
	
	app_update_tl_edit()
	project_update_counts()
}

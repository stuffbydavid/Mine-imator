/// @arg timeline

function action_tl_select_keyframes(tl)
{
	if (history_undo)
	{
		with (history_data)
			history_restore_tl_select()
	}
	else if (history_redo)
	{
		with (history_data)
			history_restore_tl_select_new()
	}
	else
	{
		var hobj, shift;
		hobj = history_set(action_tl_select_keyframes)
		shift = keyboard_check(vk_shift)
		
		with (hobj)
			history_save_tl_select()
		
		// Apply to selected objects
		if (tl.selected)
		{
			with (obj_timeline)
			{
				if (!selected)
				{
					if (!shift)
						tl_deselect()
					
					continue
				}
				
				for (var k = 0; k < ds_list_size(keyframe_list); k++)
					tl_keyframe_select(keyframe_list[|k])
			}
		}
		else // Only apply to right-clicked object
		{
			if (!shift)
				tl_deselect_all()
			
			for (var k = 0; k < ds_list_size(tl.keyframe_list); k++)
				tl_keyframe_select(tl.keyframe_list[|k])
		}
		
		with (hobj)
			history_save_tl_select_new()
	}
	
	app_update_tl_edit()
}

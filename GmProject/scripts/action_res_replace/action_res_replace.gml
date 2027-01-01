/// @arg [filename]

function action_res_replace(fn = "")
{
	var hobj = null;

	if (!history_undo && !history_redo)
	{
		with (res_edit)
		{
			if (fn = "")
				fn = res_load_browse()
			
			if (fn = "")
				return 0
			
			// Reset scenery
			if (type = e_res_type.SCHEMATIC || type = e_res_type.FROM_WORLD)
			{
				scenery_tl_set = false
				scenery_tl_all_types = false
				scenery_tl_types = []
				
				ds_map_clear(scenery_block_map)
				ds_map_clear(scenery_tl_types_count_map)
				
				scenery_tl_types_count_ready = false
			}
			
			filename = filename_name(fn)
			
			load_folder = filename_dir(fn)
			save_folder = app.project_folder
			
			if (type = e_res_type.DOWNLOADED_SKIN)
				type = e_res_type.SKIN
			
			res_load()
		}
		
		hobj = history_set(action_res_replace)
		with (hobj)
		{
			part_amount = 0
			part_child_amount = 0
			
			history_save_tl_select()
		}
	}
	
	if (!history_undo)
		tl_deselect_all()
	
	res_update_reload(hobj)
}

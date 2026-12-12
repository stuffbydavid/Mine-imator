/// @desc Copies the current hotbar to an index in the unsorted list.

function action_build_hotbar_save(index = -1)
{
	var hobj, list, hotbar, blocks;
	list = build_hotbars.list
	
	if (history_undo || history_redo)
		hobj = history_data
	else
	{
		if (index < 0 || index > 8)
			return 0

		if (index = build_hotbars.selected)
		{
			toast_new(e_toast.POSITIVE, text_get("alert/hotbar_saved"))
			return 0
		}

		hobj = history_set(action_build_hotbar_save)
		hobj.hotbar_index = index
		hobj.hotbar_count = ds_list_size(list.list)
		hobj.hotbar_selected = build_hotbars.selected
		hobj.hotbar_slot = build_hotbar_slot
		hobj.hotbar_new_blocks = array_copy_1d(build_hotbar_current.blocks)
		hobj.hotbar_old_blocks = []
		
		if (index < hobj.hotbar_count)
		{
			hotbar = list.list[|index]
			hobj.hotbar_old_blocks = array_copy_1d(hotbar.blocks)
		}
	}

	if (history_undo)
	{
		// Remove the hotbars added to reach the requested index
		while (ds_list_size(list.list) > hobj.hotbar_count)
		{
			var last = ds_list_size(list.list) - 1;
			hotbar = list.list[|last]
			ds_list_delete(list.list, last)
			with (hotbar)
				instance_destroy()
		}
		
		blocks = hobj.hotbar_old_blocks
	}
	else
	{
		// Fill missing indices with empty hotbars
		while (ds_list_size(list.list) <= hobj.hotbar_index)
		{
			hotbar = new_obj(obj_build_hotbar)
			hotbar.name = ""
			hotbar.blocks = []
			
			for (var i = 0; i < 10; i++)
				array_add(hotbar.blocks, [ null, [] ], false)
			
			sortlist_add(list, hotbar)
		}
		
		blocks = hobj.hotbar_new_blocks
	}

	// Copy slot states independently of the source and history
	if (hobj.hotbar_index < ds_list_size(list.list))
	{
		hotbar = list.list[|hobj.hotbar_index]
		hotbar.blocks = []
		
		for (var i = 0; i < array_length(blocks); i++)
		{
			var block = blocks[i];
			array_add(hotbar.blocks, [ block[0], array_copy_1d(block[1]) ], false)
		}
	}

	sortlist_update(list)
	
	build_hotbar_slot = hobj.hotbar_slot
	
	if (history_undo)
		action_build_hotbars_list(list.list[|hobj.hotbar_selected])
	else
	{
		action_build_hotbars_list(list.list[|hobj.hotbar_index])
		
		if (!history_redo)
			toast_new(e_toast.POSITIVE, text_get("alert/hotbar_saved"))
	}

	sortlist_view(list, build_hotbar_current, false)
	
	window_focus = string(view_main)
}

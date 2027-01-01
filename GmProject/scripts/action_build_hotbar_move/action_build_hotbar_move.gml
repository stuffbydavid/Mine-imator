/// @desc Moves the selected hotbar up or down in the list.
/// @arg [direction]

function action_build_hotbar_move(dir = 0)
{
	var hobj, list, index, newindex, hotbar;
	list = build_hotbars.list

	if (history_undo || history_redo)
		hobj = history_data
	else
	{
		index = build_hotbars.selected
		newindex = index + dir
		if (list.column_sort != null || index < 0 || newindex < 0 || newindex >= ds_list_size(list.list) || newindex = index)
			return 0

		hobj = history_set(action_build_hotbar_move)
		hobj.hotbar_index = index
		hobj.hotbar_new_index = newindex
		hobj.hotbar_slot = build_hotbar_slot
	}

	if (history_undo)
	{
		index = hobj.hotbar_new_index
		newindex = hobj.hotbar_index
	}
	else
	{
		index = hobj.hotbar_index
		newindex = hobj.hotbar_new_index
	}

	// Swap the hotbars and keep the moved hotbar selected
	hotbar = list.list[|index]
	list.list[|index] = list.list[|newindex]
	list.list[|newindex] = hotbar
	sortlist_update(list)

	build_hotbar_slot = hobj.hotbar_slot
	action_build_hotbars_list(hotbar)
	sortlist_view(list, hotbar, false)
}

/// @desc Selects a build hotbar slot.

function action_build_hotbar_select(slot)
{
	var blocks, block, picker;
	blocks = build_hotbar_current.blocks
	if (slot < 0 || slot >= array_length(blocks))
		return 0

	block = blocks[slot]
	picker = build_tool.build_picker
	build_hotbar_slot = slot
	view_main.hotbar_slot = -1

	if (block[0] = null)
	{
		build_tool.build_selected = null
		place_pos = null
		place_view_pos = null
		window_focus = string(view_main)
		app_mouse_clear()
		return 0
	}

	for (var b = 0; b < ds_list_size(picker.list); b++)
	{
		var value = picker.list[|b];
		if (value[0] != block[0])
			continue

		action_build_select(value, block[1])
		
		if (ds_list_find_index(picker.display_list, build_tool.build_selected) < 0)
		{
			picker.search_tbx.text = ""
			picker.search = false
			
			sortlist_update(picker)
		}
		
		asset_picker_view(picker, build_tool.build_selected)
		
		build_tool.state_picker.center_on_draw = true
		
		window_focus = string(view_main)
		
		app_mouse_clear()
		
		break
	}
}

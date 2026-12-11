/// @desc Opens world settings with a copy of the applied settings.

function popup_world_settings_show()
{
	with (popup_world_settings)
	{
		unload_regions = app.setting_world_unload_regions
		filter_enabled = app.setting_world_filter_enabled
		filter_mode = app.setting_world_filter_mode
		filter_array = ds_list_create_array(app.setting_world_filter_list)
		offset_y = filter_enabled ? 0 : -app.window_height * 0.3

		// Rebuild the lists without retaining discarded filter edits
		block_select = null
		filter_select = null
		sortlist_clear(block_list)
		sortlist_clear(filter_list)
		block_list.search = (block_list.search_tbx.text != "")
		filter_list.search = (filter_list.search_tbx.text != "")

		for (var b = 0; b < ds_list_size(mc_assets.block_list); b++)
			if (!array_contains(filter_array, b))
				sortlist_add(block_list, b)

		for (var i = 0; i < array_length(filter_array); i++)
			sortlist_add(filter_list, filter_array[i])
	}

	sortlist_update(popup_world_settings.block_list)
	sortlist_update(popup_world_settings.filter_list)
	popup_show(popup_world_settings)
}

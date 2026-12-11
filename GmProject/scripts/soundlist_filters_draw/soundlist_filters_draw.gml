function soundlist_filters_draw()
{
	var slist, list, prefix, scroll;
	slist = settings_menu_soundlist
	if (slist.source = "music")
	{
		list = minecraft_music_filter_list
		prefix = "music_filter/"
	}
	else
	{
		list = minecraft_sound_filter_list
		prefix = "sound_filter/"
	}
	
	scroll = settings_menu_scroll.needed ? -settings_menu_scroll.value : 0
	slist.filter_scroll = settings_menu_scroll.value
	
	content_capwid = 0

	clip_begin(content_x, content_y, settings_menu_w, settings_menu_h)
	
	draw_set_font(font_label)
	for (var i = 0; i < ds_list_size(list); i++)
	{
		var filter, active, label;
		filter = list[|i]
		
		if (text_exists(prefix + filter))
			label = text_get(prefix + filter)
		else
			label = minecraft_parse_asset_key(filter)[1]

		content_capwid = max(content_capwid, string_width(label))
		active = ds_list_find_index(slist.filter_list, i) >= 0

		tab_control_checkbox()
		if (draw_checkbox(prefix + filter, dx, dy + floor(scroll), active, null, "", label))
		{
			var scrollvalue = slist.scroll.value;
			if (active)
				ds_list_delete_value(slist.filter_list, i)
			else
				ds_list_add(slist.filter_list, i)
			
			soundlist_update(slist)
			
			if (ds_list_empty(slist.filter_list))
				if (sortlist_view(slist, slist.select))
					slist.scroll.value = clamp(scrollvalue, slist.scroll.value_goal - list_center_max, slist.scroll.value_goal + list_center_max)
		}
		
		tab_next()
	}
	
	clip_end()
	settings_menu_w = 88 + content_capwid
}

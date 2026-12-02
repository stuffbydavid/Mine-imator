function popup_recent_draw()
{
	var listheight, sortwid;
	listheight = 72 * 7
	
	// Search
	draw_textfield("recent/search", dx, dy, 240, 24, tbx_recent_search, action_recent_search, text_get("recent/search_caption"), "none")
	
	// Sort
	draw_set_font(font_button)
	sortwid = string_width(text_get("startup/sort_by")) + button_icon_padding
	
	if (draw_button_label("startup/sort_by", dx + dw - sortwid, dy - 4, null, icons.SORT_DOWN, e_button.TERTIARY))
	{
		menu_settings_set(dx + dw - sortwid, dy - 4, "startup/sort_by", 32)
		settings_menu_script = null
	}
	
	if (settings_menu_name = "startup/sort_by" && settings_menu_ani_type != "hide")
		current_microani.active.value = true
	
	dy += 24 + 12
	
	// List
	draw_box(dx, dy, dw, listheight, false, c_level_middle, 1)
	draw_recent_list(dx, dy, dw, listheight, popup_recent.recent_scrollbar)
	draw_outline(dx, dy, dw, listheight, 1, c_border, a_border, true)
	dy += listheight + 8
}

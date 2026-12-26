function popup_close()
{
	if (popup_current = popup_block_settings)
	{
		action_block_settings_cancel()
		return 0
	}

	if (popup_current = popup_modelbench)
		popup_modelbench.not_now = true
	
	if (popup_current = popup_upgrade)
		popup_upgrade.open_advanced = false
	
	if (popup_current = popup_import_image)
		ds_list_clear(popup_import_image.filenames)
	
	window_busy = ""
	window_focus = ""
	
	popup_ani_type = "hide"
	
	app_mouse_clear()
}

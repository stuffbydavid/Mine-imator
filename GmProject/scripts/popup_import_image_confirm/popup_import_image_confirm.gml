/// @desc Imports the selected images.

function popup_import_image_confirm()
{
	if (popup_current.type = e_res_type.ITEM_SHEET)
	{
		if (popup_current.do_all)
		{
			for (var i = 0; i < ds_list_size(popup_current.filenames); i++)
			{
				if (popup_current.value_script != null)
					script_execute(popup_current.value_script, e_option.IMPORT_ITEM_SHEET_DONE)
				else
					action_res_image_load(popup_current.filenames[|i], e_res_type.ITEM_SHEET)
			}
			
			ds_list_clear(popup_current.filenames)
		}
		else
		{
			if (popup_current.value_script != null)
				script_execute(popup_current.value_script, e_option.IMPORT_ITEM_SHEET_DONE)
			else
				action_res_image_load(popup_current.filename, e_res_type.ITEM_SHEET)
		}
	}
	else
	{
		if (popup_current.do_all)
		{
			for (var i = 0; i < ds_list_size(popup_current.filenames); i++)
				action_res_image_load(popup_current.filenames[|i], popup_current.type)
			
			ds_list_clear(popup_current.filenames)
		}
		else
			action_res_image_load(popup_current.filename, popup_current.type)
	}

	if (ds_list_size(popup_current.filenames) > 1)
	{
		ds_list_delete(popup_current.filenames, 0)
		popup_import_image_show(popup_current.filenames[|0])
		show_debug_message("New popup")
	}
	else
	{
		ds_list_clear(popup_current.filenames)
		popup_close()
	}
}

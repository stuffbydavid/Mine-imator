/// @arg filename
/// @arg type

function action_res_image_load(fn, type)
{
	if (history_undo)
	{
		with (history_data)
			history_destroy_loaded()
	}
	else
	{
		var itemsheetsize, idseed, res;
		idseed = save_id_seed
		
		if (history_redo)
		{
			fn = history_data.filename
			type = history_data.type
			
			if (type = e_res_type.ITEM_SHEET)
				itemsheetsize = history_data.item_sheet_size
		}
		else
		{
			if (type = e_res_type.ITEM_SHEET)
			{
				if (popup_import_image.is_sheet)
					itemsheetsize = popup_import_image.sheet_size
				else
					type = e_res_type.TEXTURE
			}
		}
		
		res = new_res(fn, type)
		with (res)
		{
			loaded = true
			if (type = e_res_type.ITEM_SHEET)
				item_sheet_size = itemsheetsize
	
			res_load()
		}
		
		if (!history_redo)
		{
			if (res.replaced)
				history_pop()
			else
			{
				with (history_set(action_res_image_load, idseed))
				{
					filename = fn
					self.type = type
					self.item_sheet_size = res.item_sheet_size
					
					history_save_loaded()
				}
			}
		}
	}
	
	project_reset_loaded()
}

/// @arg filename
/// @arg [script]
/// @arg [itemsheet]

function popup_import_image_show(fn, script = null, itemsheet = false)
{
	var popup = popup_import_image;
	if (itemsheet)
		popup = popup_import_item_sheet

	with (popup)
	{
		if (texture != null)
			texture_free(texture)
		
		filename = fn
		value_script = script
		
		texture = texture_create(filename)
		is_sheet = true
		sheet_size = vec2(minecraft_item_sheet_size[e_item_sheet.SIZE16][X], minecraft_item_sheet_size[e_item_sheet.SIZE16][Y])
		
		if (texture_width(texture) < item_size * 8 || texture_height(texture) < item_size * 8) // Probably too small to be a sheet
			is_sheet = false
		else if (texture_width(texture) = texture_height(texture)) // Square, probably old sheet
			sheet_size = vec2(16, 16)
		
		sheet_size_def = array_copy_1d(sheet_size)
	}
	
	if (itemsheet)
		popup_switch(popup)
	else
		popup_show(popup)
}
